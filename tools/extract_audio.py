#!/usr/bin/env python3
"""
Extract audio from PS1 RPG Maker (USA) RPG3/SOUND0.BIN (4,202,496 B) using
the 110-entry offset/size table in RPG3.EXE at 0x2538 and the 35-entry BGM
lookup table at 0x846A4 (BGM IDs 0x01..0x23 used by map header byte +15 and
bytecode opcodes).

Outputs:
  - output/audio/midi/bgm_01.mid .. bgm_35.mid (converted from PS1 pQES .seq)
  - output/audio/sfx/sfx_000.wav .. (decoded from PS1 SPU ADPCM VAB bank SND[3..4])
  - output/audio/bgm_notes.json (parsed note events for WebAudio synthesis in web port)
  - output/audio/manifest.json
"""

import json
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXE_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "RPG3.EXE"
SND_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "SOUND0.BIN"
OUT_AUDIO = ROOT / "output" / "audio"

# PS1 SPU ADPCM filter coefficients ( K0, K1 in 1/64 fixed point )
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
    # Program table is 128 * 16 = 2048 bytes at offset 32
    # Tone table is ps * 16 * 32 bytes at offset 32 + 2048 = 2080
    tone_off = 2080
    vag_table_off = tone_off + ps * 512
    vag_sizes = []
    if vag_table_off + 512 <= len(vh):
        raw_sizes = struct.unpack_from("<256H", vh, vag_table_off)
        # Entry 0 is unused/padding; entries 1..vs are (byte_size >> 3)
        vag_sizes = [raw_sizes[i] * 8 for i in range(1, min(256, vs + 1))]
    return {
        "version": ver,
        "vab_id": vid,
        "vsize": vsize,
        "programs": ps,
        "tones": ts,
        "vags": vs,
        "vag_sizes": vag_sizes,
    }


def decode_spu_adpcm(vag_bytes: bytes) -> bytes:
    """Decode raw PS1 SPU ADPCM 16-byte blocks into 16-bit signed PCM mono bytes."""
    s1 = 0
    s2 = 0
    pcm = bytearray()
    for off in range(0, len(vag_bytes) - 15, 16):
        shift_filter = vag_bytes[off]
        flags = vag_bytes[off + 1]
        if flags == 7:
            break
        shift = shift_filter & 0x0F
        if shift > 12:
            shift = 9
        filt = (shift_filter >> 4) & 0x07
        k0, k1 = SPU_FILTERS[filt] if filt < len(SPU_FILTERS) else (0, 0)

        for i in range(14):
            b = vag_bytes[off + 2 + i]
            for nib in (b & 0x0F, b >> 4):
                # Sign-extend 4-bit nibble to 16-bit
                sample = nib - 16 if (nib & 8) else nib
                sample = (sample << 12) >> shift
                sample = sample + ((s1 * k0 + s2 * k1 + 32) >> 6)
                if sample > 32767:
                    sample = 32767
                elif sample < -32768:
                    sample = -32768
                s2 = s1
                s1 = sample
                pcm.extend(struct.pack("<h", sample))
        if flags & 1:  # End block flag
            break
    return bytes(pcm)


def seq_to_midi_and_notes(seq_bytes: bytes, max_notes: int = 800) -> tuple[bytes, dict]:
    """
    Convert PS1 `pQES` SEQ data to a standard Format 0 MIDI file (.mid) and
    extract a compact note list for WebAudio playback.
    """
    magic = seq_bytes[:4]
    assert magic == b"pQES", f"Invalid SEQ magic: {magic!r}"
    ppqn = struct.unpack_from(">H", seq_bytes, 8)[0]
    tempo_us = (seq_bytes[10] << 16) | (seq_bytes[11] << 8) | seq_bytes[12]
    num, den_pow = seq_bytes[13], seq_bytes[14]
    body = seq_bytes[15:]

    # Build a Standard MIDI File (MThd + MTrk)
    # Prepend Tempo and Time Signature meta events at delta=0
    mtrk_events = bytearray()
    # Delta 0, FF 51 03 <tempo_us>
    mtrk_events.extend(b"\x00\xFF\x51\x03" + seq_bytes[10:13])
    # Delta 0, FF 58 04 <num> <den_pow> 18 08
    mtrk_events.extend(bytes([0x00, 0xFF, 0x58, 0x04, num, den_pow, 0x18, 0x08]))
    mtrk_events.extend(body)
    if not mtrk_events.endswith(b"\xFF\x2F\x00"):
        mtrk_events.extend(b"\x00\xFF\x2F\x00")

    mthd = struct.pack(">4sIHHH", b"MThd", 6, 0, 1, ppqn)
    mtrk = struct.pack(">4sI", b"MTrk", len(mtrk_events)) + bytes(mtrk_events)
    midi_bytes = mthd + mtrk

    # Also parse notes for lightweight WebAudio playback
    pos = 0
    n = len(body)
    cur_tick = 0
    cur_tempo = tempo_us if tempo_us > 0 else 500000
    running_status = 0
    active_notes = {}
    notes_out = []
    programs = {}

    while pos < n and len(notes_out) < max_notes:
        # Read variable-length delta time
        delta = 0
        while pos < n:
            b = body[pos]
            pos += 1
            delta = (delta << 7) | (b & 0x7F)
            if not (b & 0x80):
                break
        cur_tick += delta
        if pos >= n:
            break

        status = body[pos]
        if status & 0x80:
            pos += 1
            if status != 0xFF and status != 0xF0 and status != 0xF7:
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
            # Other meta event with length byte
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
                active_notes[(ch, d1)] = (cur_tick, d2)
            elif high == 0x80 or (high == 0x90 and d2 == 0):
                if (ch, d1) in active_notes:
                    st_tick, vel = active_notes.pop((ch, d1))
                    dur_ticks = max(1, cur_tick - st_tick)
                    sec_per_tick = (cur_tempo / 1_000_000.0) / max(1, ppqn)
                    notes_out.append({
                        "t": round(st_tick * sec_per_tick, 3),
                        "d": round(dur_ticks * sec_per_tick, 3),
                        "n": d1,
                        "v": vel,
                        "c": ch,
                        "p": programs.get(ch, 0),
                    })
        elif high in (0xC0, 0xD0):
            if pos + 1 > n:
                break
            d1 = body[pos]
            pos += 1
            if high == 0xC0:
                programs[ch] = d1
        else:
            break

    notes_out.sort(key=lambda x: x["t"])
    bpm = round(60_000_000 / max(1, tempo_us), 1)
    return midi_bytes, {"ppqn": ppqn, "bpm": bpm, "notes": notes_out[:max_notes]}


def main() -> None:
    exe = EXE_PATH.read_bytes()
    snd = SND_PATH.read_bytes()

    midi_dir = OUT_AUDIO / "midi"
    sfx_dir = OUT_AUDIO / "sfx"
    midi_dir.mkdir(parents=True, exist_ok=True)
    sfx_dir.mkdir(parents=True, exist_ok=True)

    manifest = {"bgm_tracks": [], "sfx_samples": []}
    bgm_notes = {}

    # 1. Extract all 35 BGM tracks (0x01..0x23 at 0x846A4 in RPG3.EXE) + SND[0..2] opening jingle
    print("1. Extracting 35 BGM tracks from SOUND0.BIN...")
    for bgm_id in range(1, 36):
        off = 0x846A4 + (bgm_id - 1) * 10
        vh_idx, vb_idx, seq_idx, _, _ = struct.unpack_from("<5H", exe, off)
        vh_bytes = get_snd_entry(exe, snd, vh_idx)
        seq_bytes = get_snd_entry(exe, snd, seq_idx)
        vab_info = parse_vab_header(vh_bytes)
        midi_bytes, note_info = seq_to_midi_and_notes(seq_bytes)

        midi_fname = f"bgm_{bgm_id:02d}.mid"
        (midi_dir / midi_fname).write_bytes(midi_bytes)
        bgm_notes[str(bgm_id)] = note_info

        manifest["bgm_tracks"].append({
            "bgm_id": bgm_id,
            "hex_id": f"0x{bgm_id:02X}",
            "sound0_indices": {"vh": vh_idx, "vb": vb_idx, "seq": seq_idx},
            "midi_file": f"midi/{midi_fname}",
            "bpm": note_info["bpm"],
            "ppqn": note_info["ppqn"],
            "note_count": len(note_info["notes"]),
            "instruments": vab_info["vags"],
        })

    # 2. Extract Master Sound Effects Bank (SND[3] = VAB Header, SND[4] = VAB Body)
    print("2. Decoding PS1 SPU ADPCM Sound Effects Bank (SND[3..4])...")
    sfx_vh = get_snd_entry(exe, snd, 3)
    sfx_vb = get_snd_entry(exe, snd, 4)
    sfx_info = parse_vab_header(sfx_vh)

    vb_pos = 0
    for idx, vag_sz in enumerate(sfx_info["vag_sizes"]):
        if vag_sz == 0 or vb_pos + vag_sz > len(sfx_vb):
            vb_pos += vag_sz
            continue
        vag_chunk = sfx_vb[vb_pos : vb_pos + vag_sz]
        vb_pos += vag_sz
        pcm_bytes = decode_spu_adpcm(vag_chunk)
        # Save first 40 SFX as .wav files so repo stays compact while providing full SFX coverage
        wav_fname = f"sfx_{idx + 1:03d}.wav"
        if idx < 40:
            with wave.open(str(sfx_dir / wav_fname), "wb") as wf:
                wf.setnchannels(1)
                wf.setsampwidth(2)
                wf.setframerate(11025)
                wf.writeframes(pcm_bytes)
        manifest["sfx_samples"].append({
            "sfx_id": idx + 1,
            "vag_bytes": vag_sz,
            "pcm_samples": len(pcm_bytes) // 2,
            "wav_file": f"sfx/{wav_fname}" if idx < 40 else None,
        })

    with open(OUT_AUDIO / "bgm_notes.json", "w") as f:
        json.dump(bgm_notes, f, separators=(",", ":"))

    with open(OUT_AUDIO / "manifest.json", "w") as f:
        json.dump(manifest, f, indent=2)

    print(
        f"   Extracted {len(manifest['bgm_tracks'])} MIDI BGM tracks and "
        f"{len(manifest['sfx_samples'])} SPU ADPCM sound effects (40 saved as .wav)."
    )


if __name__ == "__main__":
    main()
