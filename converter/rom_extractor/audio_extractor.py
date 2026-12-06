"""Pure-Python PS1 VAB/SEQ/SPU-ADPCM audio extractor for RPG3/SOUND0.BIN."""

from __future__ import annotations

import io
import json
import math
import struct
import wave
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from converter.binary_structs import (
    RPG3_BGM_COUNT,
    RPG3_BGM_TABLE_OFFSET,
    RPG3_SFX_COUNT,
    RPG3_SFX_PITCH_COUNT,
    RPG3_SFX_PITCH_TABLE_OFFSET,
    RPG3_SFX_TABLE_OFFSET,
    RPG3_SOUND0_TABLE_OFFSET,
    VAB_HEADER,
    write_bytes_if_changed,
    write_text_if_changed,
)
from converter.rom_extractor.bgm_synth import (
    HAS_NUMPY,
    can_synthesize_bgm,
    resample_bandlimited,
    synthesize_bgm_ogg,
)

SPU_FILTERS: List[Tuple[int, int]] = [
    (0, 0),
    (60, 0),
    (115, -52),
    (98, -55),
    (122, -60),
]


def get_snd_entry(exe: bytes, snd: bytes, idx: int) -> bytes:
    off, sz = struct.unpack_from("<II", exe, RPG3_SOUND0_TABLE_OFFSET + idx * 8)
    return snd[off : off + sz]


def parse_vab_header(vh: bytes) -> Dict[str, Any]:
    hdr = VAB_HEADER.parse(vh, 0)
    if hdr["magic"] != b"pBAV":
        raise ValueError(f"Invalid VAB magic: {hdr['magic']!r}")
    ps = hdr["programs_count"]
    vs = hdr["vags_count"]

    programs: Dict[int, Dict[str, int]] = {}
    for p in range(128):
        poff = 32 + p * 16
        ntones, pvol, _, _, ppan = vh[poff : poff + 5]
        if ntones > 0:
            programs[p] = {"tones_count": ntones, "vol": pvol, "pan": ppan}

    active_progs = sorted(programs.keys())
    tone_off = 2080
    tones_by_prog: Dict[int, List[Dict[str, int]]] = {}
    for blk in range(ps):
        default_prog = active_progs[blk] if blk < len(active_progs) else blk
        tones_by_prog.setdefault(default_prog, [])
        for ti in range(16):
            toff = tone_off + (blk * 16 + ti) * 32
            if toff + 32 > len(vh):
                break
            t = vh[toff : toff + 32]
            tmode, tvol, tpan, tcenter = t[1], t[2], t[3], t[4]
            tshift = t[5]  # Unsigned u8 (0..127); added to (note - center) per RPG3.EXE 0x8008E168
            tmin, tmax = t[6], t[7]
            pbmin, pbmax = t[12], t[13]
            adsr1, adsr2 = struct.unpack_from("<HH", t, 16)
            tprog, tvag = struct.unpack_from("<HH", t, 20)
            if tvag == 0 and tvol == 0 and tmax == 0:
                continue
            prog_key = tprog if tprog in programs else default_prog
            tones_by_prog.setdefault(prog_key, []).append({
                "tone_idx": ti,
                "mode": tmode,
                "vol": tvol,
                "pan": tpan,
                "center": tcenter,
                "shift": tshift,
                "min": tmin,
                "max": tmax,
                "pbmin": pbmin,
                "pbmax": pbmax,
                "adsr1": adsr1,
                "adsr2": adsr2,
                "prog": prog_key,
                "vag": tvag,
            })

    vag_table_off = tone_off + ps * 512
    vag_sizes: List[int] = []
    if vag_table_off + 512 <= len(vh):
        raw_sizes = struct.unpack_from("<256H", vh, vag_table_off)
        vag_sizes = [raw_sizes[i] * 8 for i in range(1, min(256, vs + 1))]

    return {
        "version": hdr["version"],
        "vab_id": hdr["vab_id"],
        "vsize": hdr["waveform_size"],
        "programs_count": ps,
        "tones_count": hdr["tones_count"],
        "vags": vs,
        "master_vol": hdr["master_vol"],
        "programs": programs,
        "tones_by_prog": tones_by_prog,
        "vag_sizes": vag_sizes,
    }


def decode_spu_adpcm_with_loop(vag_bytes: bytes) -> Dict[str, Any]:
    s1 = 0
    s2 = 0
    samples: List[float] = []
    loop_start: Optional[int] = None
    loop_end: Optional[int] = None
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
                sample = max(-32768, min(32767, sample))
                s2 = s1
                s1 = sample
                samples.append(sample / 32768.0)

        if flags & 1:
            if flags & 2:
                has_loop = True
                loop_end = len(samples)
                if loop_start is None:
                    loop_start = 0
            break

    return {
        "samples": samples,
        "has_loop": has_loop and loop_end is not None and loop_end > (loop_start or 0),
        "loop_start": loop_start or 0,
        "loop_end": loop_end or len(samples),
    }


def extract_vags(vb_bytes: bytes, vag_sizes: List[int]) -> Dict[int, Dict[str, Any]]:
    vags: Dict[int, Dict[str, Any]] = {}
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


def _pqes_body_to_smf(body: bytes) -> bytes:
    out = bytearray()
    pos = 0
    n = len(body)
    running_status = 0
    while pos < n:
        v_start = pos
        while pos < n:
            b = body[pos]
            pos += 1
            if not (b & 0x80):
                break
        out.extend(body[v_start:pos])
        if pos >= n:
            break
        status = body[pos]
        if status & 0x80:
            out.append(status)
            pos += 1
            if status not in (0xFF, 0xF0, 0xF7):
                running_status = status
        else:
            status = running_status

        if status == 0xFF:
            if pos >= n:
                break
            meta_type = body[pos]
            out.append(meta_type)
            pos += 1
            if meta_type == 0x2F:
                out.append(0x00)
                if pos < n and body[pos] == 0x00:
                    pos += 1
                break
            if meta_type == 0x51:
                # Sony pQES stores raw 3-byte BE tempo with no SMF length byte.
                if pos + 3 <= n:
                    out.append(0x03)
                    out.extend(body[pos : pos + 3])
                    pos += 3
                continue
            if pos < n:
                mlen = body[pos]
                out.append(mlen)
                pos += 1
                out.extend(body[pos : pos + mlen])
                pos += mlen
            continue

        high = status & 0xF0
        if high in (0x80, 0x90, 0xA0, 0xB0, 0xE0):
            take = min(2, n - pos)
            out.extend(body[pos : pos + take])
            pos += take
        elif high in (0xC0, 0xD0):
            take = min(1, n - pos)
            out.extend(body[pos : pos + take])
            pos += take
        elif status in (0xF0, 0xF7):
            mlen = 0
            while pos < n:
                b = body[pos]
                out.append(b)
                pos += 1
                mlen = (mlen << 7) | (b & 0x7F)
                if not (b & 0x80):
                    break
            take = min(mlen, n - pos)
            out.extend(body[pos : pos + take])
            pos += take
        else:
            out.extend(body[pos:])
            break
    return bytes(out)


def parse_seq(seq_bytes: bytes, max_notes_export: int = 4000) -> Tuple[bytes, Dict[str, Any]]:
    if not seq_bytes.startswith(b"pQES"):
        raise ValueError(f"Invalid SEQ magic: {seq_bytes[:4]!r}")
    ppqn = struct.unpack_from(">H", seq_bytes, 8)[0]
    tempo_us = (seq_bytes[10] << 16) | (seq_bytes[11] << 8) | seq_bytes[12]
    num, den_pow = seq_bytes[13], seq_bytes[14]
    body = seq_bytes[15:]

    mtrk_events = bytearray()
    mtrk_events.extend(b"\x00\xFF\x51\x03" + seq_bytes[10:13])
    mtrk_events.extend(bytes([0x00, 0xFF, 0x58, 0x04, num, den_pow, 0x18, 0x08]))
    mtrk_events.extend(_pqes_body_to_smf(body))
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
    ch_bend = {c: 0.0 for c in range(16)}
    active_notes: Dict[Tuple[int, int], Dict[str, Any]] = {}
    voices: List[Dict[str, Any]] = []
    loop_start_sec: Optional[float] = None
    loop_end_sec: Optional[float] = None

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
            if meta_type == 0x51:
                # Sony pQES stores raw 3-byte BE tempo with no SMF length byte.
                if pos + 3 <= n:
                    cur_tempo = (body[pos] << 16) | (body[pos + 1] << 8) | body[pos + 2]
                    pos += 3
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
                    "bend_events": [],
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
                elif d1 == 99:
                    if d2 == 20 and loop_start_sec is None:
                        loop_start_sec = cur_sec
                    elif d2 == 30:
                        loop_end_sec = cur_sec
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
                ch_bend[ch] = (val14 - 8192) / 8192.0
                for (ac, _an), ev in active_notes.items():
                    if ac == ch:
                        ev["bend_events"].append((max(0.0, cur_sec - ev["t"]), ch_bend[ch]))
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
        {"t": round(v["t"], 3), "d": round(v["dur"], 3), "n": v["n"], "v": v["v"], "c": v["c"], "p": v["p"]}
        for v in voices[:max_notes_export]
    ]
    return midi_bytes, {
        "ppqn": ppqn,
        "bpm": bpm,
        "duration_sec": round(total_sec, 3),
        "loop_start_sec": round(loop_start_sec, 3) if loop_start_sec is not None else None,
        "loop_end_sec": round(loop_end_sec, 3) if loop_end_sec is not None else None,
        "voices": voices,
        "notes": compact_notes,
    }


def parse_sep(sep_bytes: bytes) -> List[Tuple[int, bytes, Dict[str, Any]]]:
    """Parse a Sony SEP multi-sequence archive (`SND[2]`) into `(seq_num, midi_bytes, seq_info)` tuples."""
    if not sep_bytes.startswith(b"pQES") or len(sep_bytes) < 6:
        raise ValueError(f"Invalid SEP magic: {sep_bytes[:4]!r}")
    out: List[Tuple[int, bytes, Dict[str, Any]]] = []
    pos = 6
    n = len(sep_bytes)
    while pos + 13 <= n:
        seq_num, ppqn = struct.unpack_from(">HH", sep_bytes, pos)
        tempo_bytes = sep_bytes[pos + 4 : pos + 7]
        rhythm = sep_bytes[pos + 7 : pos + 9]
        body_len = struct.unpack_from(">I", sep_bytes, pos + 9)[0]
        if body_len == 0 or pos + 13 + body_len > n:
            break
        body = sep_bytes[pos + 13 : pos + 13 + body_len]
        pos += 13 + body_len
        fake_seq = b"pQES\x00\x00\x00\x01" + struct.pack(">H", ppqn) + tempo_bytes + rhythm + body
        midi_bytes, seq_info = parse_seq(fake_seq)
        out.append((seq_num, midi_bytes, seq_info))
    return out


def find_tone(vab: Dict[str, Any], prog: int, note: int) -> Tuple[Optional[Dict[str, int]], int]:
    ptones = vab["tones_by_prog"].get(prog, [])
    if not ptones and vab["tones_by_prog"]:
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


def _resample_linear(samples: List[float], orig_sr: float, target_sr: float) -> List[float]:
    if len(samples) < 2 or abs(orig_sr - target_sr) < 1.0:
        return list(samples)
    ratio = orig_sr / float(target_sr)
    out_len = max(1, int(round(len(samples) / ratio)))
    out: List[float] = []
    max_idx = len(samples) - 1
    for i in range(out_len):
        pos = i * ratio
        i0 = int(pos)
        if i0 >= max_idx:
            out.append(samples[max_idx])
        else:
            frac = pos - i0
            out.append(samples[i0] * (1.0 - frac) + samples[i0 + 1] * frac)
    return out


def extract_all_audio(
    exe_data: bytes,
    snd_data: bytes,
    out_audio_dir: Path,
    synthesize_bgm: bool = True,
) -> Dict[str, Any]:
    midi_dir = out_audio_dir / "midi"
    sfx_dir = out_audio_dir / "sfx"
    bgm_dir = out_audio_dir / "bgm"
    for d in (midi_dir, sfx_dir, bgm_dir):
        d.mkdir(parents=True, exist_ok=True)

    can_synth, synth_reason = can_synthesize_bgm() if synthesize_bgm else (False, "disabled by option")
    if synthesize_bgm and not can_synth:
        print(
            f"Warning: Skipping BGM .ogg synthesis ({synth_reason}); emitting .mid files only. "
            "Install dependencies via ./scripts/install.sh (or install ffmpeg + `pip install -e .`)."
        )
    synth_status = "synthesized" if can_synth else ("disabled" if not synthesize_bgm else f"skipped: {synth_reason}")

    pitch_table = list(struct.unpack_from(f"<{RPG3_SFX_PITCH_COUNT}b", exe_data, RPG3_SFX_PITCH_TABLE_OFFSET))
    manifest: Dict[str, Any] = {
        "pitch_table_semitones": pitch_table,
        "bgm_synthesis_status": synth_status,
        "sfx_resampler": "bandlimited_fft" if HAS_NUMPY else "linear",
        "bgm_tracks": [],
        "jingles": [],
        "sfx_samples": [],
    }
    bgm_notes: Dict[str, Any] = {}

    for bgm_id in range(1, RPG3_BGM_COUNT + 1):
        off = RPG3_BGM_TABLE_OFFSET + (bgm_id - 1) * 10
        vh_idx, vb_idx, seq_idx, _, _ = struct.unpack_from("<5H", exe_data, off)
        vh_bytes = get_snd_entry(exe_data, snd_data, vh_idx)
        seq_bytes = get_snd_entry(exe_data, snd_data, seq_idx)
        vab_info = parse_vab_header(vh_bytes)
        midi_bytes, seq_info = parse_seq(seq_bytes)

        midi_fname = f"bgm_{bgm_id:02d}.mid"
        ogg_fname = f"bgm_{bgm_id:02d}.ogg"
        write_bytes_if_changed(midi_dir / midi_fname, midi_bytes)

        dur_rendered = seq_info["duration_sec"]
        ogg_synthesized = False
        if can_synth:
            vb_bytes = get_snd_entry(exe_data, snd_data, vb_idx)
            vags = extract_vags(vb_bytes, vab_info["vag_sizes"])
            dur_rendered = synthesize_bgm_ogg(vab_info, vags, seq_info, bgm_dir / ogg_fname)
            ogg_synthesized = True

        bgm_notes[str(bgm_id)] = {
            "ppqn": seq_info["ppqn"],
            "bpm": seq_info["bpm"],
            "notes": seq_info["notes"],
        }
        manifest["bgm_tracks"].append({
            "bgm_id": bgm_id,
            "hex_id": f"0x{bgm_id:02X}",
            "sound0_indices": {"vh": vh_idx, "vb": vb_idx, "seq": seq_idx},
            "ogg_file": f"bgm/{ogg_fname}" if ogg_synthesized else None,
            "ogg_synthesized": ogg_synthesized,
            "midi_file": f"midi/{midi_fname}",
            "bpm": seq_info["bpm"],
            "ppqn": seq_info["ppqn"],
            "duration_sec": dur_rendered,
            "loop_start_sec": seq_info.get("loop_start_sec"),
            "loop_end_sec": seq_info.get("loop_end_sec"),
            "note_count": len(seq_info["voices"]),
            "instruments": vab_info["vags"],
        })

    # Extract & synthesize SEP jingles (SND[2] with master VAB SND[3]/SND[4]):
    # 1=Defeat, 2=Victory, 3=Battle Intro, 4=Event Battle Intro, 5=Inn Rest.
    jingle_sep = get_snd_entry(exe_data, snd_data, 2)
    jingle_vh = get_snd_entry(exe_data, snd_data, 3)
    if jingle_sep.startswith(b"pQES") and jingle_vh.startswith(b"pBAV"):
        jingle_vab = parse_vab_header(jingle_vh)
        jingle_vags: Dict[int, Dict[str, Any]] = {}
        if can_synth:
            jingle_vb = get_snd_entry(exe_data, snd_data, 4)
            jingle_vags = extract_vags(jingle_vb, jingle_vab["vag_sizes"])
        for idx, (seq_num, midi_bytes, seq_info) in enumerate(parse_sep(jingle_sep)):
            jingle_id = idx + 1
            j_midi_fname = f"jingle_{jingle_id:02d}.mid"
            j_ogg_fname = f"jingle_{jingle_id:02d}.ogg"
            write_bytes_if_changed(midi_dir / j_midi_fname, midi_bytes)
            j_dur = seq_info["duration_sec"]
            j_ogg_synthesized = False
            if can_synth:
                j_dur = synthesize_bgm_ogg(
                    jingle_vab,
                    jingle_vags,
                    seq_info,
                    bgm_dir / j_ogg_fname,
                    tail_pad_sec=0.15,
                )
                j_ogg_synthesized = True
            manifest["jingles"].append({
                "jingle_id": jingle_id,
                "sep_index": seq_num,
                "ogg_file": f"bgm/{j_ogg_fname}" if j_ogg_synthesized else None,
                "ogg_synthesized": j_ogg_synthesized,
                "midi_file": f"midi/{j_midi_fname}",
                "bpm": seq_info["bpm"],
                "ppqn": seq_info["ppqn"],
                "duration_sec": j_dur,
                "note_count": len(seq_info["voices"]),
            })

    sfx_vh = get_snd_entry(exe_data, snd_data, 0)
    sfx_vb = get_snd_entry(exe_data, snd_data, 1)
    sfx_vab = parse_vab_header(sfx_vh)
    sfx_vags = extract_vags(sfx_vb, sfx_vab["vag_sizes"])

    target_sfx_sr = 22050
    for sfx_id in range(1, RPG3_SFX_COUNT + 1):
        prog, _, base_note, _, vol, min_p = exe_data[
            RPG3_SFX_TABLE_OFFSET + (sfx_id - 1) * 6 : RPG3_SFX_TABLE_OFFSET + sfx_id * 6
        ]
        tone, _ = find_tone(sfx_vab, prog, base_note)
        if tone is None or tone["vag"] not in sfx_vags:
            continue
        vag = sfx_vags[tone["vag"]]
        arr = list(vag["samples"])
        # MIPS RPG3.EXE 0x8008E168 (note2pitch): shift is unsigned u8 and ADDED (+shift/128)
        orig_sr = 44100.0 * (2.0 ** (((base_note - tone["center"]) + (tone["shift"] / 128.0)) / 12.0))
        orig_sr = max(500.0, min(96000.0, orig_sr))

        if vag["has_loop"] and vag["loop_end"] > vag["loop_start"]:
            target_orig_len = max(vag["loop_end"], min(24000, int(round(0.45 * orig_sr))))
            if len(arr) < target_orig_len or len(arr) < 12000:
                ls, le = vag["loop_start"], vag["loop_end"]
                loop_seg = arr[ls:le]
                unrolled = list(arr[:le])
                while len(unrolled) < target_orig_len and len(loop_seg) > 0:
                    unrolled.extend(loop_seg)
                arr = unrolled[: max(le, target_orig_len)]
                fade = min(max(32, int(0.05 * orig_sr)), len(arr) // 3)
                if fade > 1:
                    tail_start = len(arr) - fade
                    for k in range(fade):
                        arr[tail_start + k] *= 1.0 - (k / float(fade - 1))

        if HAS_NUMPY:
            arr = resample_bandlimited(arr, orig_sr, target_sfx_sr)
        else:
            arr = _resample_linear(arr, orig_sr, target_sfx_sr)
        gain = max(0.35, min(1.0, (vol / 127.0) * (tone["vol"] / 127.0) * 1.15))
        peak = max((abs(s) for s in arr), default=0.0)
        norm = min(0.95 / peak, gain / max(0.35, peak)) if peak > 1e-4 else 1.0
        pcm_vals = [max(-32768, min(32767, int(round(s * norm * 32767.0)))) for s in arr]
        pcm_bytes = struct.pack(f"<{len(pcm_vals)}h", *pcm_vals)

        wav_fname = f"sfx_{sfx_id:03d}.wav"
        wav_buf = io.BytesIO()
        with wave.open(wav_buf, "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(target_sfx_sr)
            wf.writeframes(pcm_bytes)
        write_bytes_if_changed(sfx_dir / wav_fname, wav_buf.getvalue())

        manifest["sfx_samples"].append({
            "sfx_id": sfx_id,
            "prog": prog,
            "base_note": base_note,
            "min_pitch": min_p,
            "vag_id": tone["vag"],
            "orig_sample_rate": round(orig_sr, 1),
            "sample_rate": target_sfx_sr,
            "pcm_samples": len(pcm_vals),
            "duration_sec": round(len(pcm_vals) / target_sfx_sr, 3),
            "wav_file": f"sfx/{wav_fname}",
        })

    write_text_if_changed(out_audio_dir / "bgm_notes.json", json.dumps(bgm_notes, separators=(",", ":")))
    write_text_if_changed(out_audio_dir / "manifest.json", json.dumps(manifest, indent=2))
    return manifest
