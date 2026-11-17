#!/usr/bin/env python3
"""
Extract authentic PS1 audio from RPG Maker (USA) RPG3/SOUND0.BIN (4,202,496 B)
using the exact lookup tables in RPG3.EXE:
  - SOUND0.BIN directory table: RPG3.EXE 0x2538 (110 x <II offset, size>)
  - Master SFX Bank: SND[0] (pBAV: 9 progs, 82 tones, 82 VAGs) + SND[1] (189,456 B ADPCM)
  - 78-SFX Lookup Table: RPG3.EXE 0x84804 (78 x 6B [prog, tone, base_note, unk, vol, max_pitch])
  - 24-entry SFX Pitch Semitone Table: RPG3.EXE 0x8468C
  - 35-BGM Lookup Table: RPG3.EXE 0x846A4 (35 x <5H vh, vb, seq, ...>)

Outputs:
  - output/audio/sfx/sfx_001.wav .. sfx_078.wav (decoded at exact PS1 SPU sample rates)
  - output/audio/bgm/bgm_01.ogg .. bgm_35.ogg (synthesized using each track's real pBAV/VB SPU ADPCM samples)
  - output/audio/midi/bgm_01.mid .. bgm_35.mid
  - output/audio/bgm_notes.json
  - output/audio/manifest.json
"""

import json
import math
import subprocess
import struct
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
EXE_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "RPG3.EXE"
SND_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "SOUND0.BIN"
OUT_AUDIO = ROOT / "output" / "audio"

# PS1 SPU ADPCM filter coefficients (K0, K1 in 1/64 fixed point)
SPU_FILTERS = [
    (0, 0),
    (60, 0),
    (115, -52),
    (98, -55),
    (122, -60),
]


def get_snd_entry(exe: bytes, snd: bytes, idx: int) -> bytes:
    off, sz = struct.unpack_from("<II", exe, 0x2538 + idx * 8)
    return snd[off : off + sz]


def parse_vab_header(vh: bytes) -> dict:
    magic, ver, vid, vsize, r0, ps, ts, vs, mvol, pan, attr1, attr2, r1 = struct.unpack_from(
        "<4sIIIHHHHBBBBI", vh, 0
    )
    assert magic == b"pBAV", f"Invalid VAB magic: {magic!r}"

    # 128 program headers (16B each at offset 32)
    programs = {}
    for p in range(128):
        poff = 32 + p * 16
        ntones, pvol, prior, mode, ppan = vh[poff : poff + 5]
        if ntones > 0:
            programs[p] = {"tones_count": ntones, "vol": pvol, "pan": ppan}

    # Tone tables: ps blocks of 16 * 32B = 512B starting at offset 2080
    tone_off = 2080
    tones_by_prog = {}
    for pid in range(ps):
        ptones = []
        for ti in range(16):
            toff = tone_off + (pid * 16 + ti) * 32
            if toff + 32 > len(vh):
                break
            t = vh[toff : toff + 32]
            tvol, tpan, tcenter = t[2], t[3], t[4]
            tshift = struct.unpack_from("<b", t, 5)[0]
            tmin, tmax = t[6], t[7]
            adsr1, adsr2 = struct.unpack_from("<HH", t, 16)
            tvag = struct.unpack_from("<H", t, 22)[0]
            if tvag == 0 and tvol == 0 and tmax == 0:
                continue
            ptones.append({
                "tone_idx": ti,
                "vol": tvol,
                "pan": tpan,
                "center": tcenter,
                "shift": tshift,
                "min": tmin,
                "max": tmax,
                "adsr1": adsr1,
                "adsr2": adsr2,
                "vag": tvag,
            })
        tones_by_prog[pid] = ptones

    vag_table_off = tone_off + ps * 512
    vag_sizes = []
    if vag_table_off + 512 <= len(vh):
        raw_sizes = struct.unpack_from("<256H", vh, vag_table_off)
        vag_sizes = [raw_sizes[i] * 8 for i in range(1, min(256, vs + 1))]

    return {
        "version": ver,
        "vab_id": vid,
        "vsize": vsize,
        "programs_count": ps,
        "tones_count": ts,
        "vags": vs,
        "master_vol": mvol,
        "programs": programs,
        "tones_by_prog": tones_by_prog,
        "vag_sizes": vag_sizes,
    }


def decode_spu_adpcm_with_loop(vag_bytes: bytes) -> dict:
    """Decode raw PS1 SPU ADPCM 16-byte blocks into float32 numpy samples and loop bounds."""
    s1 = 0
    s2 = 0
    samples = []
    loop_start = None
    loop_end = None
    has_loop = False

    nblocks = len(vag_bytes) // 16
    for blk in range(nblocks):
        off = blk * 16
        shift_filter = vag_bytes[off]
        flags = vag_bytes[off + 1]
        if flags == 7:
            break
        if (flags & 4) and loop_start is None:
            loop_start = len(samples)

        shift = shift_filter & 0x0F
        if shift > 12:
            shift = 9
        filt = (shift_filter >> 4) & 0x07
        k0, k1 = SPU_FILTERS[filt] if filt < len(SPU_FILTERS) else (0, 0)

        for i in range(14):
            b = vag_bytes[off + 2 + i]
            for nib in (b & 0x0F, b >> 4):
                sample = nib - 16 if (nib & 8) else nib
                sample = (sample << 12) >> shift
                sample = sample + ((s1 * k0 + s2 * k1 + 32) >> 6)
                if sample > 32767:
                    sample = 32767
                elif sample < -32768:
                    sample = -32768
                s2 = s1
                s1 = sample
                samples.append(sample)

        if flags & 1:
            if flags & 2:
                has_loop = True
                loop_end = len(samples)
                if loop_start is None:
                    loop_start = 0
            break

    arr = np.array(samples, dtype=np.float32) / 32768.0
    return {
        "samples": arr,
        "has_loop": has_loop and loop_end is not None and loop_end > (loop_start or 0),
        "loop_start": loop_start or 0,
        "loop_end": loop_end or len(samples),
    }


def extract_vags(vb_bytes: bytes, vag_sizes: list[int]) -> dict[int, dict]:
    vags = {}
    vb_pos = 0
    for idx, sz in enumerate(vag_sizes):
        vag_id = idx + 1
        if sz == 0 or vb_pos + sz > len(vb_bytes):
            vb_pos += sz
            continue
        chunk = vb_bytes[vb_pos : vb_pos + sz]
        vb_pos += sz
        vags[vag_id] = decode_spu_adpcm_with_loop(chunk)
    return vags


def parse_seq(seq_bytes: bytes, max_notes_export: int = 4000) -> tuple[bytes, dict]:
    """Parse PS1 `pQES` SEQ into Format 0 MIDI + full timeline events for PS1 wavetable synthesis."""
    magic = seq_bytes[:4]
    assert magic == b"pQES", f"Invalid SEQ magic: {magic!r}"
    ppqn = struct.unpack_from(">H", seq_bytes, 8)[0]
    tempo_us = (seq_bytes[10] << 16) | (seq_bytes[11] << 8) | seq_bytes[12]
    num, den_pow = seq_bytes[13], seq_bytes[14]
    body = seq_bytes[15:]

    mtrk_events = bytearray()
    mtrk_events.extend(b"\x00\xFF\x51\x03" + seq_bytes[10:13])
    mtrk_events.extend(bytes([0x00, 0xFF, 0x58, 0x04, num, den_pow, 0x18, 0x08]))
    mtrk_events.extend(body)
    if not mtrk_events.endswith(b"\xFF\x2F\x00"):
        mtrk_events.extend(b"\x00\xFF\x2F\x00")
    mthd = struct.pack(">4sIHHH", b"MThd", 6, 0, 1, ppqn)
    mtrk = struct.pack(">4sI", b"MTrk", len(mtrk_events)) + bytes(mtrk_events)
    midi_bytes = mthd + mtrk

    pos = 0
    n = len(body)
    cur_sec = 0.0
    cur_tempo = tempo_us if tempo_us > 0 else 500000
    running_status = 0

    ch_prog = {c: 0 for c in range(16)}
    ch_vol = {c: 100 for c in range(16)}
    ch_expr = {c: 127 for c in range(16)}
    ch_pan = {c: 64 for c in range(16)}
    ch_bend = {c: 0.0 for c in range(16)}  # semitones

    active_notes = {}
    voices = []

    while pos < n:
        delta = 0
        while pos < n:
            b = body[pos]
            pos += 1
            delta = (delta << 7) | (b & 0x7F)
            if not (b & 0x80):
                break
        if delta > 0:
            cur_sec += delta * ((cur_tempo / 1_000_000.0) / max(1, ppqn))
        if pos >= n:
            break

        status = body[pos]
        if status & 0x80:
            pos += 1
            if status not in (0xFF, 0xF0, 0xF7):
                running_status = status
        else:
            status = running_status

        if status == 0xFF:
            if pos >= n:
                break
            meta_type = body[pos]
            pos += 1
            if meta_type == 0x2F:
                break
            if meta_type == 0x51 and pos + 4 <= n and body[pos] == 3:
                cur_tempo = (body[pos + 1] << 16) | (body[pos + 2] << 8) | body[pos + 3]
                pos += 4
                continue
            if pos < n:
                mlen = body[pos]
                pos += 1 + mlen
            continue

        high = status & 0xF0
        ch = status & 0x0F
        if high in (0x80, 0x90, 0xA0, 0xB0, 0xE0):
            if pos + 2 > n:
                break
            d1, d2 = body[pos], body[pos + 1]
            pos += 2
            if high == 0x90 and d2 > 0:
                if (ch, d1) in active_notes:
                    prev = active_notes.pop((ch, d1))
                    prev["dur"] = max(0.02, cur_sec - prev["t"])
                    voices.append(prev)
                active_notes[(ch, d1)] = {
                    "t": cur_sec,
                    "n": d1,
                    "v": d2,
                    "c": ch,
                    "p": ch_prog[ch],
                    "vol": ch_vol[ch],
                    "expr": ch_expr[ch],
                    "pan": ch_pan[ch],
                    "bend": ch_bend[ch],
                }
            elif high == 0x80 or (high == 0x90 and d2 == 0):
                if (ch, d1) in active_notes:
                    ev = active_notes.pop((ch, d1))
                    ev["dur"] = max(0.02, cur_sec - ev["t"])
                    voices.append(ev)
            elif high == 0xB0:
                if d1 == 7:
                    ch_vol[ch] = d2
                elif d1 == 10:
                    ch_pan[ch] = d2
                elif d1 == 11:
                    ch_expr[ch] = d2
                elif d1 == 121:
                    ch_vol[ch] = 100
                    ch_expr[ch] = 127
                    ch_pan[ch] = 64
                    ch_bend[ch] = 0.0
                elif d1 == 123:
                    for k in [kk for kk in active_notes if kk[0] == ch]:
                        ev = active_notes.pop(k)
                        ev["dur"] = max(0.02, cur_sec - ev["t"])
                        voices.append(ev)
            elif high == 0xE0:
                val14 = d1 | (d2 << 7)
                ch_bend[ch] = ((val14 - 8192) / 8192.0) * 2.0
        elif high in (0xC0, 0xD0):
            if pos + 1 > n:
                break
            d1 = body[pos]
            pos += 1
            if high == 0xC0:
                ch_prog[ch] = d1
        else:
            break

    total_sec = max(cur_sec, 0.5)
    for ev in active_notes.values():
        ev["dur"] = max(0.05, total_sec - ev["t"])
        voices.append(ev)

    voices.sort(key=lambda x: x["t"])
    bpm = round(60_000_000 / max(1, tempo_us), 1)
    compact_notes = [
        {
            "t": round(v["t"], 3),
            "d": round(v["dur"], 3),
            "n": v["n"],
            "v": v["v"],
            "c": v["c"],
            "p": v["p"],
        }
        for v in voices[:max_notes_export]
    ]
    return midi_bytes, {
        "ppqn": ppqn,
        "bpm": bpm,
        "duration_sec": round(total_sec, 3),
        "voices": voices,
        "notes": compact_notes,
    }


def find_tone(vab: dict, prog: int, note: int) -> tuple[dict | None, int]:
    ptones = vab["tones_by_prog"].get(prog, [])
    if not ptones and vab["tones_by_prog"]:
        # fallback to prog 0 if out of range
        first_k = next(iter(vab["tones_by_prog"]))
        ptones = vab["tones_by_prog"][first_k]
    pvol = vab["programs"].get(prog, {}).get("vol", 127)
    for t in ptones:
        if t["min"] <= note <= t["max"]:
            return t, pvol
    if ptones:
        best = min(ptones, key=lambda t: min(abs(note - t["min"]), abs(note - t["max"])))
        return best, pvol
    return None, pvol


def synthesize_bgm_ogg(vab: dict, vags: dict[int, dict], seq_info: dict, out_ogg: Path, out_sr: int = 22050) -> float:
    """Synthesize a PS1 BGM track from its pBAV Tone tables, SPU ADPCM VAGs, and pQES notes into Ogg Vorbis."""
    voices = seq_info["voices"]
    dur_sec = max(seq_info["duration_sec"] + 0.35, 1.0)
    # Cap overly long silence tails but preserve full loop composition
    total_samples = int(math.ceil(dur_sec * out_sr))
    mix_l = np.zeros(total_samples, dtype=np.float32)
    mix_r = np.zeros(total_samples, dtype=np.float32)

    release_samples = int(0.14 * out_sr)
    attack_samples = max(1, int(0.004 * out_sr))

    for ev in voices:
        tone, pvol = find_tone(vab, ev["p"], ev["n"])
        if tone is None:
            continue
        vag = vags.get(tone["vag"])
        if vag is None or len(vag["samples"]) == 0:
            continue

        arr = vag["samples"]
        arr_len = len(arr)
        center_semi = tone["center"] + (tone["shift"] / 128.0)
        semitones = (ev["n"] - center_semi) + ev.get("bend", 0.0)
        # Clamp extreme pitch shifts to avoid aliasing explosions
        semitones = max(-48.0, min(48.0, semitones))
        step = (44100.0 / out_sr) * (2.0 ** (semitones / 12.0))

        start_idx = int(round(ev["t"] * out_sr))
        if start_idx >= total_samples:
            continue

        dur_samps = max(attack_samples + 4, int(round(ev["dur"] * out_sr)))
        if vag["has_loop"]:
            play_len = min(total_samples - start_idx, dur_samps + release_samples)
        else:
            max_one_shot = int(math.ceil(arr_len / max(1e-4, step)))
            play_len = min(total_samples - start_idx, dur_samps + release_samples, max_one_shot)

        if play_len <= 1:
            continue

        src_pos = np.arange(play_len, dtype=np.float32) * step
        if vag["has_loop"]:
            ls = float(vag["loop_start"])
            le = float(vag["loop_end"])
            span = max(1.0, le - ls)
            over = src_pos >= ls
            src_pos[over] = ls + np.mod(src_pos[over] - ls, span)
            valid_len = play_len
        else:
            valid_mask = src_pos < (arr_len - 1)
            valid_len = int(np.count_nonzero(valid_mask))
            if valid_len <= 1:
                continue
            src_pos = src_pos[:valid_len]
            play_len = valid_len

        i0 = np.floor(src_pos).astype(np.int32)
        i1 = np.minimum(i0 + 1, arr_len - 1)
        frac = src_pos - i0
        wav = arr[i0] * (1.0 - frac) + arr[i1] * frac

        # Envelope (fast linear attack + sustain + release after NoteOff)
        env = np.ones(play_len, dtype=np.float32)
        atk_n = min(attack_samples, play_len)
        if atk_n > 1:
            env[:atk_n] = np.linspace(0.0, 1.0, atk_n, dtype=np.float32)
        if dur_samps < play_len:
            rel_n = play_len - dur_samps
            env[dur_samps:] = np.linspace(1.0, 0.0, rel_n, dtype=np.float32) ** 1.4
        elif not vag["has_loop"] and play_len > 16:
            fade_n = min(64, play_len // 4)
            env[-fade_n:] *= np.linspace(1.0, 0.0, fade_n, dtype=np.float32)

        gain = (
            (ev["v"] / 127.0)
            * (pvol / 127.0)
            * (tone["vol"] / 127.0)
            * (ev["vol"] / 127.0)
            * (ev["expr"] / 127.0)
            * 0.42
        )
        pan_val = max(0.0, min(127.0, (ev["pan"] + tone["pan"]) * 0.5))
        pan_norm = pan_val / 127.0
        gl = gain * math.cos(pan_norm * (math.pi * 0.5))
        gr = gain * math.sin(pan_norm * (math.pi * 0.5))

        sig = wav * env
        mix_l[start_idx : start_idx + play_len] += sig * gl
        mix_r[start_idx : start_idx + play_len] += sig * gr

    # Soft peak normalization & DC removal
    if total_samples > 0:
        mix_l -= float(np.mean(mix_l))
        mix_r -= float(np.mean(mix_r))
        peak = max(float(np.max(np.abs(mix_l))), float(np.max(np.abs(mix_r))), 1e-6)
        if peak > 0.90:
            scale = 0.90 / peak
        elif peak < 0.45:
            scale = min(2.2, 0.78 / peak)
        else:
            scale = 1.0
        mix_l *= scale
        mix_r *= scale

    stereo = np.empty((total_samples, 2), dtype=np.int16)
    stereo[:, 0] = np.clip(mix_l * 32767.0, -32768, 32767).astype(np.int16)
    stereo[:, 1] = np.clip(mix_r * 32767.0, -32768, 32767).astype(np.int16)

    subprocess.run(
        [
            "ffmpeg", "-y", "-v", "error",
            "-f", "s16le", "-ar", str(out_sr), "-ac", "2", "-i", "pipe:0",
            "-c:a", "libvorbis", "-q:a", "3", str(out_ogg),
        ],
        input=stereo.tobytes(),
        check=True,
    )
    return round(total_samples / out_sr, 2)


def main() -> None:
    exe = EXE_PATH.read_bytes()
    snd = SND_PATH.read_bytes()

    midi_dir = OUT_AUDIO / "midi"
    sfx_dir = OUT_AUDIO / "sfx"
    bgm_dir = OUT_AUDIO / "bgm"
    midi_dir.mkdir(parents=True, exist_ok=True)
    sfx_dir.mkdir(parents=True, exist_ok=True)
    bgm_dir.mkdir(parents=True, exist_ok=True)

    # Remove old extra sfx_*.wav > 78 if present
    for old_wav in sfx_dir.glob("sfx_*.wav"):
        old_wav.unlink()

    pitch_table = list(struct.unpack_from("<24b", exe, 0x8468C))
    manifest = {
        "pitch_table_semitones": pitch_table,
        "bgm_tracks": [],
        "sfx_samples": [],
    }
    bgm_notes = {}

    # 1. Extract & synthesize all 35 BGM tracks (0x01..0x23 at 0x846A4 in RPG3.EXE)
    print("1. Synthesizing 35 PS1-sampled BGM tracks (.ogg) & MIDI from SOUND0.BIN...")
    for bgm_id in range(1, 36):
        off = 0x846A4 + (bgm_id - 1) * 10
        vh_idx, vb_idx, seq_idx, _, _ = struct.unpack_from("<5H", exe, off)
        vh_bytes = get_snd_entry(exe, snd, vh_idx)
        vb_bytes = get_snd_entry(exe, snd, vb_idx)
        seq_bytes = get_snd_entry(exe, snd, seq_idx)

        vab_info = parse_vab_header(vh_bytes)
        vags = extract_vags(vb_bytes, vab_info["vag_sizes"])
        midi_bytes, seq_info = parse_seq(seq_bytes)

        midi_fname = f"bgm_{bgm_id:02d}.mid"
        ogg_fname = f"bgm_{bgm_id:02d}.ogg"
        (midi_dir / midi_fname).write_bytes(midi_bytes)
        dur_rendered = synthesize_bgm_ogg(vab_info, vags, seq_info, bgm_dir / ogg_fname)

        bgm_notes[str(bgm_id)] = {
            "ppqn": seq_info["ppqn"],
            "bpm": seq_info["bpm"],
            "notes": seq_info["notes"],
        }

        manifest["bgm_tracks"].append({
            "bgm_id": bgm_id,
            "hex_id": f"0x{bgm_id:02X}",
            "sound0_indices": {"vh": vh_idx, "vb": vb_idx, "seq": seq_idx},
            "ogg_file": f"bgm/{ogg_fname}",
            "midi_file": f"midi/{midi_fname}",
            "bpm": seq_info["bpm"],
            "ppqn": seq_info["ppqn"],
            "duration_sec": dur_rendered,
            "note_count": len(seq_info["voices"]),
            "instruments": vab_info["vags"],
        })

    # 2. Extract ALL 78 Master SFX (SND[0] pBAV + SND[1] VAB body + RPG3.EXE 0x84804 table)
    print("2. Decoding all 78 PS1 SPU ADPCM Sound Effects (SND[0..1] + 0x84804)...")
    sfx_vh = get_snd_entry(exe, snd, 0)
    sfx_vb = get_snd_entry(exe, snd, 1)
    sfx_vab = parse_vab_header(sfx_vh)
    sfx_vags = extract_vags(sfx_vb, sfx_vab["vag_sizes"])

    for sfx_id in range(1, 79):
        prog, tone_hint, base_note, unk, vol, max_p = exe[0x84804 + (sfx_id - 1) * 6 : 0x84804 + sfx_id * 6]
        tone, pvol = find_tone(sfx_vab, prog, base_note)
        if tone is None or tone["vag"] not in sfx_vags:
            continue
        vag = sfx_vags[tone["vag"]]
        arr = vag["samples"]
        # If this SFX VAG has an internal loop, unroll up to ~0.45s so sustained buzz/alarm SFX sound complete
        if vag["has_loop"] and vag["loop_end"] > vag["loop_start"] and len(arr) < 12000:
            ls, le = vag["loop_start"], vag["loop_end"]
            loop_seg = arr[ls:le]
            parts = [arr[:le]]
            cur_n = le
            while cur_n < 10000 and len(loop_seg) > 0:
                parts.append(loop_seg)
                cur_n += len(loop_seg)
            arr = np.concatenate(parts)
            fade = min(400, len(arr) // 3)
            arr[-fade:] *= np.linspace(1.0, 0.0, fade, dtype=np.float32)

        sr = int(round(44100.0 * (2.0 ** ((base_note - (tone["center"] + tone["shift"] / 128.0)) / 12.0))))
        sr = max(4000, min(48000, sr))

        gain = max(0.35, min(1.0, (vol / 127.0) * (tone["vol"] / 127.0) * 1.15))
        peak = float(np.max(np.abs(arr))) if len(arr) else 0.0
        if peak > 1e-4:
            norm = min(0.95 / peak, gain / max(0.35, peak))
        else:
            norm = 1.0
        pcm = np.clip(arr * norm * 32767.0, -32768, 32767).astype(np.int16)

        wav_fname = f"sfx_{sfx_id:03d}.wav"
        with wave.open(str(sfx_dir / wav_fname), "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(sr)
            wf.writeframes(pcm.tobytes())

        manifest["sfx_samples"].append({
            "sfx_id": sfx_id,
            "prog": prog,
            "base_note": base_note,
            "vag_id": tone["vag"],
            "sample_rate": sr,
            "pcm_samples": len(pcm),
            "duration_sec": round(len(pcm) / sr, 3),
            "wav_file": f"sfx/{wav_fname}",
        })

    with open(OUT_AUDIO / "bgm_notes.json", "w") as f:
        json.dump(bgm_notes, f, separators=(",", ":"))

    with open(OUT_AUDIO / "manifest.json", "w") as f:
        json.dump(manifest, f, indent=2)

    print(
        f"   Synthesized {len(manifest['bgm_tracks'])} PS1 BGM tracks (.ogg) & "
        f"{len(manifest['sfx_samples'])} SFX (.wav)."
    )


if __name__ == "__main__":
    main()
