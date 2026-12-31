"""Pure-Python PS1 VAB/SEQ/SPU-ADPCM audio extractor for RPG3/SOUND0.BIN."""

from __future__ import annotations

import base64
import io
import json
import math
import struct
import wave
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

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


SFX_TARGET_SAMPLE_RATE = 44100
SFX_PEAK_CEILING = 0.88
SFX_WAV_TAIL_PAD_SAMPLES = 64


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


def _resample_cubic_bspline(samples: List[float], orig_sr: float, target_sr: float) -> List[float]:
    """Pure-Python 4-tap cubic B-spline resampler (Gaussian-like smoothing, zero ringing)."""
    n = len(samples)
    if n < 4 or abs(orig_sr - target_sr) < 1.0:
        return list(samples)
    padded = [0.0, 0.0] + [float(s) for s in samples] + [0.0, 0.0]
    ratio = orig_sr / float(target_sr)
    out_len = max(1, int(round(n / ratio)))
    max_i = n - 1
    out: List[float] = []
    for k in range(out_len):
        pos = k * ratio
        i = int(pos)
        if i > max_i:
            i = max_i
            t = 1.0
        else:
            t = pos - i
        t2 = t * t
        t3 = t2 * t
        inv = 1.0 - t
        w0 = (inv * inv * inv) / 6.0
        w1 = (3.0 * t3 - 6.0 * t2 + 4.0) / 6.0
        w2 = (-3.0 * t3 + 3.0 * t2 + 3.0 * t + 1.0) / 6.0
        w3 = t3 / 6.0
        out.append(
            w0 * padded[i + 1]
            + w1 * padded[i + 2]
            + w2 * padded[i + 3]
            + w3 * padded[i + 4]
        )
    return out


def _dc_block_highpass(samples: List[float], sr: float, cutoff_hz: float = 20.0) -> List[float]:
    """First-order AC-coupling DC blocker matching PS1 analog output coupling."""
    if len(samples) < 2 or sr <= 0.0 or cutoff_hz <= 0.0:
        return list(samples)
    r = math.exp(-2.0 * math.pi * cutoff_hz / float(sr))
    out: List[float] = []
    prev_x = 0.0
    prev_y = 0.0
    for s in samples:
        x = float(s)
        y = x - prev_x + r * prev_y
        out.append(y)
        prev_x = x
        prev_y = y
    return out


def export_sfx_wavs(
    exe_data: bytes,
    snd_data: bytes,
    out_audio_dir: Path,
    update_manifest: bool = True,
    target_sfx_sr: int = SFX_TARGET_SAMPLE_RATE,
    sfx_vab: Optional[Dict[str, Any]] = None,
    sfx_vags: Optional[Dict[int, Dict[str, Any]]] = None,
    progress_callback: Optional[Callable[[int, int, str], None]] = None,
) -> List[Dict[str, Any]]:
    """Export deterministic 44.1 kHz bandlimited Gaussian-smoothed SFX WAVs."""
    sfx_dir = out_audio_dir / "sfx"
    sfx_dir.mkdir(parents=True, exist_ok=True)
    if sfx_vab is None or sfx_vags is None:
        sfx_vh = get_snd_entry(exe_data, snd_data, 0)
        sfx_vb = get_snd_entry(exe_data, snd_data, 1)
        sfx_vab = parse_vab_header(sfx_vh)
        sfx_vags = extract_vags(sfx_vb, sfx_vab["vag_sizes"])

    resampler_name = "bandlimited_fft_gaussian" if HAS_NUMPY else "cubic_bspline"
    sfx_samples_out: List[Dict[str, Any]] = []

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

        is_loop = bool(vag["has_loop"] and vag["loop_end"] > vag["loop_start"])
        if is_loop:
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
            arr = _resample_cubic_bspline(arr, orig_sr, target_sfx_sr)

        arr = _dc_block_highpass(arr, float(target_sfx_sr), cutoff_hz=20.0)

        if not is_loop and len(arr) > 4:
            fade_n = min(32, len(arr) // 4)
            if fade_n > 1:
                tail_start = len(arr) - fade_n
                for k in range(fade_n):
                    arr[tail_start + k] *= 1.0 - (k / float(fade_n - 1))

        gain = max(0.35, min(1.0, (vol / 127.0) * (tone["vol"] / 127.0) * 1.15))
        peak = max((abs(s) for s in arr), default=0.0)
        norm = min(SFX_PEAK_CEILING / peak, gain / max(0.35, peak)) if peak > 1e-4 else 1.0
        pcm_vals = [max(-32768, min(32767, int(round(s * norm * 32767.0)))) for s in arr]
        # Pad trailing silence to prevent Godot 4 AudioStreamWAV resampler overread at buffer end.
        pcm_vals.extend([0] * SFX_WAV_TAIL_PAD_SAMPLES)
        pcm_bytes = struct.pack(f"<{len(pcm_vals)}h", *pcm_vals)

        wav_fname = f"sfx_{sfx_id:03d}.wav"
        if progress_callback is not None:
            progress_callback(sfx_id, RPG3_SFX_COUNT, f"Exporting SFX ({sfx_id}/{RPG3_SFX_COUNT}): {wav_fname}")
        wav_buf = io.BytesIO()
        with wave.open(wav_buf, "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(target_sfx_sr)
            wf.writeframes(pcm_bytes)
        write_bytes_if_changed(sfx_dir / wav_fname, wav_buf.getvalue())

        sfx_samples_out.append({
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

    manifest_path = out_audio_dir / "manifest.json"
    if update_manifest and manifest_path.is_file():
        existing = json.loads(manifest_path.read_text(encoding="utf-8"))
        existing["sfx_resampler"] = resampler_name
        existing["sfx_samples"] = sfx_samples_out
        write_text_if_changed(manifest_path, json.dumps(existing, indent=2))

    return sfx_samples_out


def build_spu_bgm_bank_tres(
    bgm_id: int,
    vab_info: Dict[str, Any],
    vags: Dict[int, Dict[str, Any]],
    seq_info: Dict[str, Any],
) -> str:
    """Serialize a PS1 BGM bank as a deterministic Godot 4 SpuBgmBank `.tres` resource."""
    used_vags: List[int] = sorted({
        int(t["vag"])
        for tones in vab_info.get("tones_by_prog", {}).values()
        for t in tones
        if int(t["vag"]) in vags and len(vags[int(t["vag"])].get("samples", [])) > 0
    })
    pcm_chunks: List[bytes] = []
    vag_meta: Dict[str, Dict[str, Any]] = {}
    sample_cursor = 0
    for vid in used_vags:
        v = vags[vid]
        samples = v["samples"]
        n_samps = len(samples)
        has_loop = bool(v.get("has_loop", False))
        ls = max(0, min(n_samps - 1, int(v.get("loop_start", 0))))
        le = max(ls + 1, min(n_samps, int(v.get("loop_end", n_samps))))
        pcm_ints: List[int] = []
        fade_len = 0 if has_loop or n_samps <= 16 else 16
        fade_start = n_samps - fade_len
        for idx, s in enumerate(samples):
            val = float(s)
            if fade_len > 0 and idx >= fade_start:
                val *= float(n_samps - 1 - idx) / float(max(1, fade_len - 1))
            pcm_ints.append(max(-32768, min(32767, int(round(val * 32767.0)))))
        raw = struct.pack(f"<{n_samps}h", *pcm_ints)
        pcm_chunks.append(raw)
        vag_meta[str(vid)] = {
            "off": sample_cursor,
            "len": n_samps,
            "loop": has_loop,
            "ls": ls if has_loop else 0,
            "le": le if has_loop else n_samps,
        }
        sample_cursor += n_samps

    pcm_b64 = base64.b64encode(b"".join(pcm_chunks)).decode("ascii")

    programs_out: Dict[str, Dict[str, Any]] = {}
    tones_by_prog = vab_info.get("tones_by_prog", {})
    for prog_id in sorted(tones_by_prog.keys()):
        pvol = int(vab_info.get("programs", {}).get(prog_id, {}).get("vol", 127))
        tone_list: List[Dict[str, int]] = []
        for t in tones_by_prog[prog_id]:
            vid = int(t["vag"])
            if str(vid) not in vag_meta:
                continue
            tone_list.append({
                "min": int(t["min"]),
                "max": int(t["max"]),
                "vag": vid,
                "vol": int(t["vol"]),
                "pan": int(t["pan"]),
                "center": int(t["center"]),
                "shift": int(t["shift"]),
                "pbmin": int(t.get("pbmin", 0)),
                "pbmax": int(t.get("pbmax", 0)),
                "adsr1": int(t["adsr1"]),
                "adsr2": int(t["adsr2"]),
            })
        if tone_list:
            programs_out[str(int(prog_id))] = {"vol": pvol, "tones": tone_list}

    voices = seq_info.get("voices", [])
    events_out: List[List[Any]] = []
    # Estimate peak layered gain in 50ms buckets for deterministic headroom normalization.
    bucket_amp: Dict[int, float] = {}
    for ev in voices:
        prog_entry = programs_out.get(str(int(ev["p"])))
        if not prog_entry:
            continue
        pvol = float(prog_entry["vol"])
        note = int(ev["n"])
        matched = [t for t in prog_entry["tones"] if t["min"] <= note <= t["max"]]
        if not matched:
            continue
        ev_t = round(float(ev["t"]), 4)
        ev_dur = round(max(0.02, float(ev["dur"])), 4)
        row: List[Any] = [
            ev_t,
            ev_dur,
            note,
            int(ev["v"]),
            int(ev["p"]),
            int(ev["vol"]),
            int(ev["expr"]),
            int(ev["pan"]),
            round(float(ev.get("bend", 0.0)), 4),
        ]
        bends = ev.get("bend_events") or []
        if bends:
            row.append([[round(float(dt_s), 4), round(float(bv), 4)] for dt_s, bv in bends])
        events_out.append(row)
        b_start = int(ev_t / 0.05)
        b_end = min(b_start + 20, int((ev_t + ev_dur) / 0.05) + 1)
        ev_amp = (ev["v"] / 127.0) * (pvol / 127.0) * (ev["vol"] / 127.0) * (ev["expr"] / 127.0) * 0.42 * 0.70710678
        for t in matched:
            ta = ev_amp * (t["vol"] / 127.0)
            for bi in range(b_start, b_end):
                bucket_amp[bi] = bucket_amp.get(bi, 0.0) + ta * 0.55

    peak_est = max(bucket_amp.values()) if bucket_amp else 0.5
    norm_gain = round(max(0.65, min(1.4, 0.82 / max(0.15, peak_est))), 4)

    loop_start_raw = seq_info.get("loop_start_sec")
    loop_end_raw = seq_info.get("loop_end_sec")
    loop_start_val = round(float(loop_start_raw), 4) if loop_start_raw is not None else -1.0
    loop_end_val = round(float(loop_end_raw), 4) if loop_end_raw is not None else -1.0
    dur_val = round(max(0.5, float(seq_info.get("duration_sec", 0.5))), 4)
    bpm_val = round(float(seq_info.get("bpm", 120.0)), 2)
    ppqn_val = int(seq_info.get("ppqn", 480))

    vags_json = json.dumps(vag_meta, sort_keys=True, separators=(",", ":"))
    progs_json = json.dumps(programs_out, sort_keys=True, separators=(",", ":"))
    events_json = json.dumps(events_out, separators=(",", ":"))

    lines = [
        '[gd_resource type="Resource" script_class="SpuBgmBank" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/SpuBgmBank.gd" id="1_spubank"]',
        "",
        "[resource]",
        'script = ExtResource("1_spubank")',
        f"bgm_id = {int(bgm_id)}",
        f"bpm = {bpm_val}",
        f"ppqn = {ppqn_val}",
        f"duration_sec = {dur_val}",
        f"loop_start_sec = {loop_start_val}",
        f"loop_end_sec = {loop_end_val}",
        f"norm_gain = {norm_gain}",
        f"vags = {vags_json}",
        f"programs = {progs_json}",
        f"events = {events_json}",
        f'pcm_b64 = "{pcm_b64}"',
        "",
    ]
    return "\n".join(lines)


def export_spu_bgm_banks(
    exe_data: bytes,
    snd_data: bytes,
    out_audio_dir: Path,
) -> List[str]:
    """Emit deterministic `audio/spu/bgm_01.tres .. bgm_35.tres` banks without touching OGG/manifest."""
    spu_dir = out_audio_dir / "spu"
    spu_dir.mkdir(parents=True, exist_ok=True)
    emitted: List[str] = []
    for bgm_id in range(1, RPG3_BGM_COUNT + 1):
        off = RPG3_BGM_TABLE_OFFSET + (bgm_id - 1) * 10
        vh_idx, vb_idx, seq_idx, _, _ = struct.unpack_from("<5H", exe_data, off)
        vh_bytes = get_snd_entry(exe_data, snd_data, vh_idx)
        vb_bytes = get_snd_entry(exe_data, snd_data, vb_idx)
        seq_bytes = get_snd_entry(exe_data, snd_data, seq_idx)
        vab_info = parse_vab_header(vh_bytes)
        vags = extract_vags(vb_bytes, vab_info["vag_sizes"])
        _, seq_info = parse_seq(seq_bytes)
        spu_fname = f"bgm_{bgm_id:02d}.tres"
        tres_text = build_spu_bgm_bank_tres(bgm_id, vab_info, vags, seq_info)
        write_text_if_changed(spu_dir / spu_fname, tres_text)
        emitted.append(f"spu/{spu_fname}")
    return emitted


def extract_all_audio(
    exe_data: bytes,
    snd_data: bytes,
    out_audio_dir: Path,
    synthesize_bgm: bool = True,
    progress_callback: Optional[Callable[[int, int, str], None]] = None,
) -> Dict[str, Any]:
    midi_dir = out_audio_dir / "midi"
    sfx_dir = out_audio_dir / "sfx"
    bgm_dir = out_audio_dir / "bgm"
    spu_dir = out_audio_dir / "spu"
    for d in (midi_dir, sfx_dir, bgm_dir, spu_dir):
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
        "sfx_resampler": "bandlimited_fft_gaussian" if HAS_NUMPY else "cubic_bspline",
        "bgm_tracks": [],
        "jingles": [],
        "sfx_samples": [],
    }
    bgm_notes: Dict[str, Any] = {}

    jingle_sep = get_snd_entry(exe_data, snd_data, 2)
    sep_entries = parse_sep(jingle_sep) if jingle_sep.startswith(b"pQES") else []
    sfx_buckets = 10
    total_units = RPG3_BGM_COUNT + len(sep_entries) + sfx_buckets

    for bgm_id in range(1, RPG3_BGM_COUNT + 1):
        if progress_callback is not None:
            action = "Synthesizing" if can_synth else "Extracting"
            target_name = f"bgm_{bgm_id:02d}.ogg" if can_synth else f"bgm_{bgm_id:02d}.mid"
            progress_callback(
                bgm_id - 1,
                total_units,
                f"{action} {target_name} ({bgm_id}/{RPG3_BGM_COUNT})...",
            )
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
        vb_bytes = get_snd_entry(exe_data, snd_data, vb_idx)
        vags = extract_vags(vb_bytes, vab_info["vag_sizes"])
        spu_fname = f"bgm_{bgm_id:02d}.tres"
        write_text_if_changed(spu_dir / spu_fname, build_spu_bgm_bank_tres(bgm_id, vab_info, vags, seq_info))
        ogg_synthesized = False
        if can_synth:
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
            "spu_file": f"spu/{spu_fname}",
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
        if progress_callback is not None:
            action = "Synthesized" if can_synth else "Extracted"
            target_name = f"bgm_{bgm_id:02d}.ogg" if can_synth else f"bgm_{bgm_id:02d}.mid"
            progress_callback(
                bgm_id,
                total_units,
                f"{action} {target_name} ({bgm_id}/{RPG3_BGM_COUNT})",
            )

    sfx_vh = get_snd_entry(exe_data, snd_data, 0)
    sfx_vb = get_snd_entry(exe_data, snd_data, 1)
    sfx_vab = parse_vab_header(sfx_vh)
    sfx_vags = extract_vags(sfx_vb, sfx_vab["vag_sizes"])

    # Extract & synthesize SEP jingles (SND[2] opened against resident VAB 0 = SND[0]/SND[1],
    # programs 11..14, per RPG3.EXE 0x80019584..0x8001962C):
    # 1=Defeat, 2=Victory, 3=Battle Intro, 4=Event Battle Intro, 5=Inn Rest.
    for idx, (seq_num, midi_bytes, seq_info) in enumerate(sep_entries):
        jingle_id = idx + 1
        if progress_callback is not None:
            action = "Synthesizing" if can_synth else "Extracting"
            target_name = f"jingle_{jingle_id:02d}.ogg" if can_synth else f"jingle_{jingle_id:02d}.mid"
            progress_callback(
                RPG3_BGM_COUNT + idx,
                total_units,
                f"{action} {target_name} ({jingle_id}/{len(sep_entries)})...",
            )
        j_midi_fname = f"jingle_{jingle_id:02d}.mid"
        j_ogg_fname = f"jingle_{jingle_id:02d}.ogg"
        write_bytes_if_changed(midi_dir / j_midi_fname, midi_bytes)
        j_dur = seq_info["duration_sec"]
        j_ogg_synthesized = False
        if can_synth:
            j_dur = synthesize_bgm_ogg(
                sfx_vab,
                sfx_vags,
                seq_info,
                bgm_dir / j_ogg_fname,
                tail_pad_sec=0.5 if jingle_id == 5 else 0.15,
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

    def _sfx_progress(sfx_id: int, sfx_total: int, msg: str) -> None:
        if progress_callback is not None:
            bucket = int((float(sfx_id) / float(max(1, sfx_total))) * sfx_buckets)
            progress_callback(RPG3_BGM_COUNT + len(sep_entries) + bucket, total_units, msg)

    manifest["sfx_samples"] = export_sfx_wavs(
        exe_data,
        snd_data,
        out_audio_dir,
        update_manifest=False,
        sfx_vab=sfx_vab,
        sfx_vags=sfx_vags,
        progress_callback=_sfx_progress if progress_callback is not None else None,
    )

    write_text_if_changed(out_audio_dir / "bgm_notes.json", json.dumps(bgm_notes, separators=(",", ":")))
    write_text_if_changed(out_audio_dir / "manifest.json", json.dumps(manifest, indent=2))
    return manifest
