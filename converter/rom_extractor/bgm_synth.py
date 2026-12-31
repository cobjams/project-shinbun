"""Optional PS1 SPU wavetable BGM synthesizer (.seq + .vh/.vb -> .ogg).

Requires optional dependencies `numpy` and `ffmpeg`. When unavailable, callers
can check `can_synthesize_bgm()` and gracefully fall back to Standard MIDI.
"""

from __future__ import annotations

import math
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from converter.binary_structs import write_bytes_if_changed

try:
    import numpy as np  # type: ignore

    HAS_NUMPY = True
except ImportError:
    np = None  # type: ignore
    HAS_NUMPY = False


def can_synthesize_bgm() -> Tuple[bool, str]:
    """Return `(True, "")` if `numpy` and `ffmpeg` are available for BGM Ogg synthesis."""
    missing: List[str] = []
    if not HAS_NUMPY:
        missing.append("numpy")
    if shutil.which("ffmpeg") is None:
        missing.append("ffmpeg")
    if missing:
        return False, "missing optional dependencies: " + ", ".join(missing)
    return True, ""


def _spu_rate_step_cycles(rate: int, decreasing: bool) -> Tuple[int, int]:
    """PS1 SPU ADSR counter step & cycle period per PSX-SPX spec (44100 Hz ticks)."""
    shift = (rate >> 2) & 0x1F
    base_step = 7 - (rate & 3)
    if decreasing:
        base_step = ~base_step
    if shift < 11:
        step = base_step << max(0, 11 - shift)
        cycles = 1
    else:
        step = base_step
        cycles = 1 << min(20, shift - 11)
    return step, cycles


def _compute_adsr_envelope(adsr1: int, adsr2: int, note_on_samps: int, max_total_samps: int) -> Any:
    """Compute PS1 SPU hardware ADSR envelope at 44100 Hz (block-stepped every 16 samples)."""
    if adsr1 == 0 and adsr2 == 0:
        n = min(max_total_samps, note_on_samps + int(0.14 * 44100))
        env = np.ones(n, dtype=np.float32)
        atk = min(176, n)
        if atk > 1:
            env[:atk] = np.linspace(0.0, 1.0, atk, dtype=np.float32)
        if note_on_samps < n:
            env[note_on_samps:] = np.linspace(1.0, 0.0, n - note_on_samps, dtype=np.float32) ** 1.4
        return env

    atk_exp = bool(adsr1 & 0x8000)
    atk_rate = (adsr1 >> 8) & 0x7F
    dec_rate = ((adsr1 >> 4) & 0x0F) << 2
    sustain_lvl = min(0x7FFF, ((adsr1 & 0x0F) + 1) * 0x0800)

    sus_exp = bool(adsr2 & 0x8000)
    sus_dec = bool(adsr2 & 0x4000)
    sus_rate = (adsr2 >> 6) & 0x7F
    rel_exp = bool(adsr2 & 0x0020)
    rel_rate = (adsr2 & 0x001F) << 2

    blk = 16
    env_vals: List[float] = []
    vol = 0.0
    phase = 0
    sample_idx = 0

    a_step, a_cyc = _spu_rate_step_cycles(atk_rate, False)
    d_step, d_cyc = _spu_rate_step_cycles(dec_rate, True)
    s_step, s_cyc = _spu_rate_step_cycles(sus_rate, sus_dec)
    r_step, r_cyc = _spu_rate_step_cycles(rel_rate, True)

    while sample_idx < max_total_samps:
        if sample_idx >= note_on_samps and phase != 3:
            phase = 3
        env_vals.append(min(1.0, max(0.0, vol / 32767.0)))
        if phase == 3 and vol <= 16.0:
            break

        dt = min(blk, max_total_samps - sample_idx)
        if phase == 0:
            cyc = a_cyc * (4 if (atk_exp and vol > 0x6000) else 1)
            vol += (a_step / cyc) * dt
            if vol >= 32767.0:
                vol = 32767.0
                phase = 1
        elif phase == 1:
            if dec_rate >= 0x3C and vol <= sustain_lvl:
                vol = float(sustain_lvl)
                phase = 2
            else:
                dv = (d_step * (vol / 32768.0)) / d_cyc
                vol += dv * dt
                if vol <= sustain_lvl:
                    vol = float(sustain_lvl)
                    phase = 2
        elif phase == 2:
            if sus_rate < 0x7C:
                if sus_exp:
                    if sus_dec:
                        dv = (s_step * (vol / 32768.0)) / s_cyc
                    else:
                        cyc = s_cyc * (4 if vol > 0x6000 else 1)
                        dv = s_step / cyc
                else:
                    dv = s_step / s_cyc
                vol = max(0.0, min(32767.0, vol + dv * dt))
        else:
            if rel_exp:
                dv = (r_step * (vol / 32768.0)) / r_cyc
            else:
                dv = r_step / r_cyc
            vol = max(0.0, vol + dv * dt)

        sample_idx += dt

    if not env_vals:
        return np.zeros(1, dtype=np.float32)
    coarse = np.array(env_vals, dtype=np.float32)
    out = np.repeat(coarse, blk)[:max_total_samps]
    if len(out) > 16 and phase == 3:
        tail = min(32, len(out))
        out[-tail:] *= np.linspace(1.0, 0.0, tail, dtype=np.float32)
    return out


def _fft_lowpass(sig: Any, cutoff_norm: float) -> Any:
    """Zero-phase brickwall low-pass filter with raised-cosine transition."""
    if cutoff_norm >= 0.48 or len(sig) < 8:
        return sig
    n = len(sig)
    spec = np.fft.rfft(sig)
    freqs = np.fft.rfftfreq(n, d=1.0)
    trans_lo = cutoff_norm * 0.78
    trans_hi = cutoff_norm
    mask = np.ones_like(freqs, dtype=np.float32)
    in_trans = (freqs > trans_lo) & (freqs < trans_hi)
    if np.any(in_trans):
        t = (freqs[in_trans] - trans_lo) / max(1e-6, (trans_hi - trans_lo))
        mask[in_trans] = 0.5 * (1.0 + np.cos(math.pi * t))
    mask[freqs >= trans_hi] = 0.0
    return np.fft.irfft(spec * mask, n=n).astype(np.float32)


def _build_vag_mips(vag: Dict[str, Any]) -> Dict[str, Any]:
    """Precompute octave-bandlimited mip levels (0..8 in 0.5-octave steps)."""
    arr = np.asarray(vag["samples"], dtype=np.float32)
    n = len(arr)
    has_loop = bool(vag["has_loop"])
    ls = int(vag["loop_start"])
    le = int(vag["loop_end"])

    if has_loop and le > ls and n >= le:
        loop_len = le - ls
        tiles = max(2, int(math.ceil(512.0 / loop_len)))
        loop_tiled = np.tile(arr[ls:le], tiles)
        pad_pre = arr[:ls]
        mips = [arr]
        for k in range(1, 9):
            max_step = 2.0 ** (k * 0.5)
            cutoff = 0.45 / max_step
            full_pre = np.concatenate([pad_pre, loop_tiled[: min(len(loop_tiled), 256)]])
            filt_pre = _fft_lowpass(full_pre, cutoff)[:ls]
            filt_loop_tiled = _fft_lowpass(loop_tiled, cutoff)
            mid_start = (tiles // 2) * loop_len
            filt_loop = filt_loop_tiled[mid_start : mid_start + loop_len]
            mips.append(np.concatenate([filt_pre, filt_loop]))
    else:
        mips = [arr]
        for k in range(1, 9):
            max_step = 2.0 ** (k * 0.5)
            cutoff = 0.45 / max_step
            mips.append(_fft_lowpass(arr, cutoff))

    return {"mips": mips, "has_loop": has_loop, "loop_start": ls, "loop_end": le}


def _resample_bandlimited(
    sig: Any,
    orig_sr: float,
    target_sr: int = 44100,
    gaussian_rolloff_db: float = 6.8,
) -> Any:
    """Zero-padded FFT resampling with anti-aliasing (down) and PS1 Gaussian rolloff (up)."""
    if len(sig) < 4 or abs(orig_sr - target_sr) < 1.0:
        return sig
    arr = np.asarray(sig, dtype=np.float64)
    ratio = orig_sr / float(target_sr)
    out_len = max(1, int(round(len(arr) / ratio)))
    pad = min(256, max(64, len(arr) // 4))
    padded = np.pad(arr, (pad, pad))
    n_in = len(padded)
    n_out = max(2, int(round(n_in / ratio)))
    spec = np.fft.rfft(padded)
    freqs_in = np.fft.rfftfreq(n_in, d=1.0)
    if ratio > 1.0:
        cutoff = 0.46 / ratio
        lo = cutoff * 0.78
        taper = np.ones_like(freqs_in, dtype=np.float64)
        in_trans = (freqs_in > lo) & (freqs_in < cutoff)
        if np.any(in_trans):
            t = (freqs_in[in_trans] - lo) / max(1e-6, cutoff - lo)
            taper[in_trans] = 0.5 * (1.0 + np.cos(math.pi * t))
        taper[freqs_in >= cutoff] = 0.0
        spec = spec * taper
    else:
        if gaussian_rolloff_db > 0.0:
            alpha = math.log(10.0 ** (gaussian_rolloff_db / 20.0))
            gauss_w = np.exp(-alpha * ((freqs_in / 0.5) ** 2))
        else:
            gauss_w = np.ones_like(freqs_in, dtype=np.float64)
        taper = np.ones_like(freqs_in, dtype=np.float64)
        in_trans = freqs_in > 0.42
        if np.any(in_trans):
            t = np.clip((freqs_in[in_trans] - 0.42) / 0.08, 0.0, 1.0)
            taper[in_trans] = 0.5 * (1.0 + np.cos(math.pi * t))
        spec = spec * gauss_w * taper

    out_spec = np.zeros(n_out // 2 + 1, dtype=np.complex128)
    n_copy = min(len(spec), len(out_spec))
    out_spec[:n_copy] = spec[:n_copy]
    out_padded = np.fft.irfft(out_spec, n=n_out) * (n_out / float(n_in))
    start = int(round(pad / ratio))
    return out_padded[start : start + out_len].astype(np.float32)


def resample_bandlimited(
    samples: List[float],
    orig_sr: float,
    target_sr: int = 44100,
    gaussian_rolloff_db: float = 6.8,
) -> List[float]:
    """Bandlimited FFT resampling wrapper for Python float sample lists (requires numpy)."""
    if not HAS_NUMPY:
        raise RuntimeError("resample_bandlimited requires numpy")
    if len(samples) < 4 or abs(orig_sr - target_sr) < 1.0:
        return list(samples)
    arr = np.asarray(samples, dtype=np.float64)
    return [float(x) for x in _resample_bandlimited(arr, orig_sr, target_sr, gaussian_rolloff_db)]


SPU_MAX_PITCH_STEP = 0x3FFF / 4096.0  # PS1 SPU hardware pitch ceiling (~4.0x / +24 semitones)


def psx_pitch_semitones(note: float, center: int, shift: int, bend_semitones: float = 0.0) -> float:
    """Compute PS1 libsnd note2pitch semitone offset (RPG3.EXE 0x8008E168).

    Hardware adds unsigned VagAtr.shift (+shift/128) to (note - center).
    """
    return (float(note) - float(center & 0xFF)) + ((shift & 0xFF) / 128.0) + float(bend_semitones)


def psx_pitch_step(
    note: float,
    center: int,
    shift: int,
    bend_semitones: float = 0.0,
    out_sr: int = 44100,
) -> float:
    """Compute sample-index step per output sample matching RPG3.EXE 0x8008E168."""
    semis = max(-60.0, min(24.0, psx_pitch_semitones(note, center, shift, bend_semitones)))
    hw_rate = min(SPU_MAX_PITCH_STEP, 2.0 ** (semis / 12.0))
    return (44100.0 / float(out_sr)) * hw_rate


def _find_tones(vab: Dict[str, Any], prog: int, note: int) -> Tuple[List[Dict[str, int]], int]:
    ptones = vab["tones_by_prog"].get(prog, [])
    pvol = vab["programs"].get(prog, {}).get("vol", 127)
    return [t for t in ptones if t["min"] <= note <= t["max"]], pvol


def synthesize_bgm_ogg(
    vab: Dict[str, Any],
    vags: Dict[int, Dict[str, Any]],
    seq_info: Dict[str, Any],
    out_ogg: Path,
    out_sr: int = 44100,
    ogg_quality: int = 5,
    tail_pad_sec: float = 0.5,
) -> float:
    """Synthesize a PS1 BGM track from pBAV tone tables, SPU ADPCM VAGs, ADSR, and pQES notes."""
    ok, reason = can_synthesize_bgm()
    if not ok:
        raise RuntimeError(f"Cannot synthesize BGM Ogg ({reason})")

    voices = seq_info["voices"]
    loop_start_sec = seq_info.get("loop_start_sec")
    loop_end_sec = seq_info.get("loop_end_sec")
    if loop_end_sec is not None and float(loop_end_sec) > 0.25:
        total_samples = max(1, int(round(float(loop_end_sec) * out_sr)))
        loop_start_samp = min(max(0, int(round(float(loop_start_sec or 0.0) * out_sr))), max(0, total_samples - 1))
        loop_len = total_samples - loop_start_samp
        loop_wrap = loop_len > 0
    else:
        dur_sec = max(float(seq_info["duration_sec"]) + max(0.0, float(tail_pad_sec)), 0.5)
        total_samples = int(math.ceil(dur_sec * out_sr))
        loop_start_samp = 0
        loop_len = 0
        loop_wrap = False

    mix_l = np.zeros(total_samples, dtype=np.float32)
    mix_r = np.zeros(total_samples, dtype=np.float32)

    vag_mips = {vid: _build_vag_mips(v) for vid, v in vags.items() if len(v["samples"]) > 0}
    adsr_cache: Dict[Tuple[int, int, int], Any] = {}

    for ev in voices:
        matched_tones, pvol = _find_tones(vab, ev["p"], ev["n"])
        if not matched_tones:
            continue
        start_idx = int(round(ev["t"] * out_sr))
        if start_idx >= total_samples:
            continue
        note_on_samps = max(8, int(round(ev["dur"] * out_sr)))
        max_avail = (total_samples - start_idx) + loop_len if loop_wrap else (total_samples - start_idx)
        max_env_samps = min(max_avail, note_on_samps + int(1.5 * out_sr))
        bend_events = ev.get("bend_events") or []

        for tone in matched_tones:
            vm = vag_mips.get(tone["vag"])
            if vm is None:
                continue

            arr0 = vm["mips"][0]
            arr_len = len(arr0)
            pbmin = int(tone.get("pbmin", 0))
            pbmax = int(tone.get("pbmax", 0))

            def _bend_semi(b_norm: float) -> float:
                return b_norm * pbmax if b_norm >= 0.0 else b_norm * pbmin

            step0 = psx_pitch_step(
                ev["n"], tone["center"], tone["shift"], _bend_semi(float(ev.get("bend", 0.0))), out_sr
            )

            ckey = (tone["adsr1"], tone["adsr2"], min(note_on_samps, max_env_samps))
            if ckey not in adsr_cache:
                adsr_cache[ckey] = _compute_adsr_envelope(tone["adsr1"], tone["adsr2"], note_on_samps, max_env_samps)
            env = adsr_cache[ckey]
            play_len = min(max_avail, len(env))
            if play_len <= 1:
                continue

            use_bend_curve = bool((pbmin > 0 or pbmax > 0) and bend_events)
            if use_bend_curve:
                step_arr = np.full(play_len, step0, dtype=np.float64)
                for dt_sec, b_norm in bend_events:
                    b_idx = max(0, int(round(float(dt_sec) * out_sr)))
                    if b_idx < play_len:
                        step_arr[b_idx:] = psx_pitch_step(
                            ev["n"], tone["center"], tone["shift"], _bend_semi(float(b_norm)), out_sr
                        )
                min_step = float(np.min(step_arr))
                mip_step = float(np.max(step_arr))
            else:
                step_arr = None
                min_step = step0
                mip_step = step0

            if not vm["has_loop"]:
                max_one_shot = int(math.floor((arr_len - 1) / max(1e-4, min_step))) + 1
                play_len = min(play_len, max_one_shot)
            if play_len <= 1:
                continue

            mip_idx = 0 if mip_step <= 1.0 else min(8, int(math.ceil(math.log2(mip_step) * 2.0)))
            arr = vm["mips"][mip_idx]
            arr_len_m = len(arr)

            if step_arr is not None:
                step_slice = step_arr[:play_len]
                src_pos = np.cumsum(step_slice) - step_slice[0]
            else:
                src_pos = np.arange(play_len, dtype=np.float64) * step0

            if vm["has_loop"]:
                ls = float(vm["loop_start"])
                le = float(min(vm["loop_end"], arr_len_m))
                span = max(1.0, le - ls)
                over = src_pos >= ls
                src_pos[over] = ls + np.mod(src_pos[over] - ls, span)
                i0 = np.floor(src_pos).astype(np.int32)
                i1 = i0 + 1
                wrap_mask = (i0 >= int(ls)) & (i1 >= int(le))
                i1[wrap_mask] = int(ls)
                i1 = np.minimum(i1, arr_len_m - 1)
            else:
                valid_mask = src_pos < (arr_len_m - 1)
                valid_len = int(np.count_nonzero(valid_mask))
                if valid_len <= 1:
                    continue
                src_pos = src_pos[:valid_len]
                play_len = valid_len
                i0 = np.floor(src_pos).astype(np.int32)
                i1 = np.minimum(i0 + 1, arr_len_m - 1)

            frac = (src_pos - i0).astype(np.float32)
            wav = arr[i0] * (1.0 - frac) + arr[i1] * frac
            env_slice = env[:play_len]

            if not vm["has_loop"] and play_len > 16 and play_len < len(env):
                fade_n = min(64, play_len // 4)
                env_slice = env_slice.copy()
                env_slice[-fade_n:] *= np.linspace(1.0, 0.0, fade_n, dtype=np.float32)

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

            sig = wav * env_slice
            sig_l = sig * gl
            sig_r = sig * gr
            end_idx = start_idx + play_len
            if end_idx <= total_samples:
                mix_l[start_idx:end_idx] += sig_l
                mix_r[start_idx:end_idx] += sig_r
            elif loop_wrap:
                first_n = total_samples - start_idx
                mix_l[start_idx:total_samples] += sig_l[:first_n]
                mix_r[start_idx:total_samples] += sig_r[:first_n]
                rem_pos = first_n
                while rem_pos < play_len:
                    take = min(loop_len, play_len - rem_pos)
                    mix_l[loop_start_samp : loop_start_samp + take] += sig_l[rem_pos : rem_pos + take]
                    mix_r[loop_start_samp : loop_start_samp + take] += sig_r[rem_pos : rem_pos + take]
                    rem_pos += take
            else:
                avail_n = total_samples - start_idx
                mix_l[start_idx:total_samples] += sig_l[:avail_n]
                mix_r[start_idx:total_samples] += sig_r[:avail_n]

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

    run_kwargs: Dict[str, Any] = {
        "input": stereo.tobytes(),
        "stdout": subprocess.PIPE,
        "stderr": subprocess.PIPE,
        "check": True,
    }
    if sys.platform == "win32":
        flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
        if flags:
            run_kwargs["creationflags"] = flags

    proc = subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-v",
            "error",
            "-f",
            "s16le",
            "-ar",
            str(out_sr),
            "-ac",
            "2",
            "-i",
            "pipe:0",
            "-map_metadata",
            "-1",
            "-fflags",
            "+bitexact",
            "-flags:a",
            "+bitexact",
            "-c:a",
            "libvorbis",
            "-q:a",
            str(ogg_quality),
            "-f",
            "ogg",
            "pipe:1",
        ],
        **run_kwargs,
    )
    write_bytes_if_changed(out_ogg, proc.stdout)
    return round(total_samples / out_sr, 2)
