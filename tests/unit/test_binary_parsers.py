"""Synthetic-input unit tests for PS1 RPG Maker binary parsers, layouts, and validators."""

from __future__ import annotations

import struct
import tempfile
import unittest
from pathlib import Path
from typing import List, Tuple

from converter.binary_structs import (
    ITEM_BREAK_RATE_TABLE,
    MCR_BLOCK_SIZE,
    MCR_FRAME_SIZE,
    MCR_TOTAL_SIZE,
    RPG3_BYTECODE_LEN_COUNT,
    clean_ascii,
    parse_encounter_zones_section,
    parse_rmsce_header,
    parse_rmsys_layout,
)
from converter.mcr_transcoder.data_exporter import (
    decode_magic_stage,
    decode_page_conditions,
    disassemble_bytecode,
    is_treasure_event_flags,
)
from converter.mcr_transcoder.godot_emitter import (
    _emit_cmd_gdscript,
    _emit_cmd_range,
    _emit_map_scene,
    _emit_map_script,
    _emit_tileset_tres,
    _format_atlas_source,
    emit_godot_project,
)
from converter.mcr_transcoder.text_formatter import (
    format_banner_text,
    format_dialogue_windows,
    format_scrolling_text,
    is_speaker_header,
)
from converter.rom_extractor.audio_extractor import parse_sep
from converter.rom_extractor.comdata_extractor import (
    compose_psx_window_frame,
    decode_palette,
    extract_backgrounds_and_ui,
    extract_sprites,
    extract_tilesets,
    get_comdata_entry,
    render_4bpp_tile,
    rotate_clut_palette,
)
from converter.rom_extractor.exe_tables import (
    extract_exe_tables,
    extract_tile_animations,
    parse_clut_anim_record,
)
from converter.mcr_transcoder.mcr_reader import (
    catalog_mcr_cards,
    decompress_rmlz,
    lzss_decode,
    parse_mcr_directory,
    parse_mcr_header,
    reconstruct_save_chain,
    select_game_pair,
    xor_checksum,
)
from converter.rom_extractor.audio_extractor import (
    build_spu_bgm_bank_tres,
    decode_spu_adpcm_with_loop,
    parse_seq,
    parse_vab_header,
)
from converter.rom_extractor.bgm_synth import psx_pitch_semitones, psx_pitch_step
from converter.rom_extractor.comdata_extractor import parse_tim
from converter.rom_extractor.iso_reader import (
    DiscImageReader,
    UnsupportedRomError,
    validate_rom_disc,
)


def _compress_rmlz_literal(raw: bytes) -> bytes:
    """Emit a valid literal-only RMLZ stream terminated by `(0, 0)`."""
    padded = raw + (b"\x00" if len(raw) % 2 else b"")
    n_words = len(padded) // 2
    return struct.pack("<HH", n_words, 0) + padded + struct.pack("<HH", 0, 0)


def _make_rm_save_payload(
    title_sjis: bytes,
    magic: int,
    producer: bytes,
    game_title: bytes,
    sig16: bytes,
    dec_body: bytes,
) -> bytes:
    comp = _compress_rmlz_literal(dec_body)
    buf = bytearray(max(MCR_BLOCK_SIZE, ((0x200 + len(comp) + MCR_BLOCK_SIZE - 1) // MCR_BLOCK_SIZE) * MCR_BLOCK_SIZE))
    buf[0:2] = b"SC"
    buf[2] = 0x11
    buf[3] = 1
    buf[4 : 4 + len(title_sjis[:64])] = title_sjis[:64]
    meta20 = b"\x01\x00\x00\x00" + sig16.ljust(16, b"\x00")[:16]
    struct.pack_into("<III20s16s20s", buf, 0x180, magic, len(comp), len(dec_body), meta20, producer.ljust(16, b" ")[:16], game_title.ljust(20, b" ")[:20])
    buf[0x200 : 0x200 + len(comp)] = comp
    return bytes(buf)


def _build_synthetic_mcr(entries: List[Tuple[int, int, str, bytes]]) -> bytes:
    """Build a valid 131,072-byte `.mcr` image from `(start_blk, state, filename, payload)` tuples."""
    card = bytearray(MCR_TOTAL_SIZE)
    card[0:2] = b"MC"
    card[127] = xor_checksum(bytes(card[:128]))

    for start_blk, state, filename, payload in entries:
        n_blocks = max(1, (len(payload) + MCR_BLOCK_SIZE - 1) // MCR_BLOCK_SIZE)
        for bi in range(n_blocks):
            blk = start_blk + bi
            if bi == 0:
                bstate = state
            elif bi == n_blocks - 1:
                bstate = (state & 0xF0) + 3
            else:
                bstate = (state & 0xF0) + 2
            nxt = 0xFFFF if bi == n_blocks - 1 else (start_blk + bi + 1 - 1)
            fn_bytes = filename.encode("ascii")[:21].ljust(21, b"\x00") if bi == 0 else b"\x00" * 21
            frame = bytearray(MCR_FRAME_SIZE)
            struct.pack_into("<IIH21s", frame, 0, bstate, n_blocks * MCR_BLOCK_SIZE if bi == 0 else 0, nxt, fn_bytes)
            frame[127] = xor_checksum(bytes(frame))
            card[blk * MCR_FRAME_SIZE : (blk + 1) * MCR_FRAME_SIZE] = frame
            chunk = payload[bi * MCR_BLOCK_SIZE : (bi + 1) * MCR_BLOCK_SIZE].ljust(MCR_BLOCK_SIZE, b"\x00")
            card[blk * MCR_BLOCK_SIZE : (blk + 1) * MCR_BLOCK_SIZE] = chunk

    return bytes(card)


def _build_synthetic_iso(files: List[Tuple[str, bytes]]) -> bytes:
    """Build a minimal cooked 2048-byte ISO-9660 disc image containing `/SYSTEM.CNF` and optional `/RPG3/*`."""
    sector_sz = 2048
    # LBA 16: PVD, LBA 17: root dir, LBA 18: /RPG3 dir, LBA 19+: file payloads
    root_entries = [(b"\x00", 17, 2048, 2), (b"\x01", 17, 2048, 2)]
    rpg3_entries = [(b"\x00", 18, 2048, 2), (b"\x01", 17, 2048, 2)]

    next_lba = 19
    payload_chunks: List[bytes] = []
    for fpath, content in files:
        n_sec = max(1, (len(content) + sector_sz - 1) // sector_sz)
        padded = content.ljust(n_sec * sector_sz, b"\x00")
        payload_chunks.append(padded)
        upper = fpath.lstrip("/").upper()
        if "/" in upper:
            _, name = upper.split("/", 1)
            rpg3_entries.append(((name + ";1").encode("ascii"), next_lba, len(content), 0))
        else:
            root_entries.append(((upper + ";1").encode("ascii"), next_lba, len(content), 0))
        next_lba += n_sec

    if len(rpg3_entries) > 2:
        root_entries.append((b"RPG3", 18, 2048, 2))

    def pack_dir(recs: List[Tuple[bytes, int, int, int]]) -> bytes:
        sec = bytearray(sector_sz)
        off = 0
        for name_b, lba, sz, flg in recs:
            rec_len = 33 + len(name_b) + ((33 + len(name_b)) % 2)
            sec[off] = rec_len
            struct.pack_into("<II", sec, off + 2, lba, sz)
            sec[off + 25] = flg
            sec[off + 32] = len(name_b)
            sec[off + 33 : off + 33 + len(name_b)] = name_b
            off += rec_len
        return bytes(sec)

    pvd = bytearray(sector_sz)
    pvd[0:7] = b"\x01CD001\x01"
    pvd[40:72] = b"SYNTH_TEST".ljust(32, b" ")
    pvd[156] = 34
    struct.pack_into("<II", pvd, 158, 17, 2048)

    img = bytearray(16 * sector_sz)
    img.extend(pvd)
    img.extend(pack_dir(root_entries))
    img.extend(pack_dir(rpg3_entries))
    for ch in payload_chunks:
        img.extend(ch)
    return bytes(img)


class TestBinaryParsers(unittest.TestCase):
    def test_decompress_rmlz_literal_rle_and_odd_usize(self) -> None:
        # Literal 4 bytes "ABCD", then overlapping RLE copy of 4 bytes from dist=4, truncated to odd usize=7
        stream = (
            struct.pack("<HH", 2, 0)
            + b"ABCD"
            + struct.pack("<HH", 3, 1)  # ln=(3-1)*2=4, dist=1*4=4
            + struct.pack("<HH", 0, 0)
        )
        buf = b"\x00" * 0x200 + stream
        dec, consumed = decompress_rmlz(buf, start=0x200, usize=7)
        self.assertEqual(dec, b"ABCDABC")
        self.assertEqual(consumed, len(stream) - 4)  # stops once len(out) >= 7 before terminator

    def test_lzss_decode_literal_and_ring_match(self) -> None:
        # Flags 0x03 = bits 0,1 literal ('X', 'Y' placed at ring 0xFEE, 0xFEF),
        # bit 2 = backreference at offset 0xFEE, length = (0 + 3) = 3 ("XYX")
        # Wait: at r=0xFEE -> X, r=0xFEF -> Y, match copies k=0..2 from 0xFEE..0xFF0:
        # k=0 -> X (written to 0xFF0), k=1 -> Y (0xFF1), k=2 -> X (0xFF2)
        b1 = 0xEE
        b2 = 0xF0  # (0xF << 4) | 0 -> off=0xFEE, ln=3
        src = bytes([0x03, ord("X"), ord("Y"), b1, b2])
        self.assertEqual(lzss_decode(src, 0, len(src)), b"XYXYX")

    def test_spu_adpcm_decode_and_loop(self) -> None:
        # 2 blocks of 16 bytes: block 0 has loop_start flag (0x04), block 1 has loop_end+repeat (0x03)
        blk0 = bytes([0x0C, 0x04]) + bytes([0x11] * 14)
        blk1 = bytes([0x0C, 0x03]) + bytes([0x00] * 14)
        res = decode_spu_adpcm_with_loop(blk0 + blk1)
        self.assertTrue(res["has_loop"])
        self.assertEqual(res["loop_start"], 0)
        self.assertEqual(res["loop_end"], 56)
        self.assertEqual(len(res["samples"]), 56)

    def test_build_spu_bgm_bank_tres_deterministic(self) -> None:
        import base64

        vab_info = {
            "programs": {0: {"tones_count": 1, "vol": 127, "pan": 64}},
            "tones_by_prog": {
                0: [{
                    "min": 0, "max": 127, "vag": 1, "vol": 127, "pan": 64,
                    "center": 60, "shift": 0, "pbmin": 2, "pbmax": 2,
                    "adsr1": 0x80FF, "adsr2": 0x5FC8,
                }],
            },
        }
        vags = {1: {"samples": [0.0, 0.5, -0.5, 0.25], "has_loop": True, "loop_start": 0, "loop_end": 4}}
        seq_info = {
            "ppqn": 480,
            "bpm": 110.0,
            "duration_sec": 2.0,
            "loop_start_sec": 0.0,
            "loop_end_sec": 2.0,
            "voices": [{
                "t": 0.0, "dur": 1.5, "n": 60, "v": 100, "p": 0,
                "vol": 127, "expr": 127, "pan": 64, "bend": 0.0, "bend_events": [],
            }],
        }
        out_a = build_spu_bgm_bank_tres(5, vab_info, vags, seq_info)
        out_b = build_spu_bgm_bank_tres(5, vab_info, vags, seq_info)
        self.assertEqual(out_a, out_b)
        self.assertIn('script_class="SpuBgmBank"', out_a)
        self.assertIn("bgm_id = 5", out_a)
        self.assertIn('"loop":true', out_a)
        self.assertIn('"le":4,"len":4,"loop":true,"ls":0,"off":0', out_a)
        self.assertIn("events = [[0.0,1.5,60,100,0,127,127,64,0.0]]", out_a)
        expected_pcm = base64.b64encode(struct.pack("<4h", 0, 16384, -16384, 8192)).decode("ascii")
        self.assertIn(f'pcm_b64 = "{expected_pcm}"', out_a)

    def test_parse_tim_4bpp_and_8bpp(self) -> None:
        clut = struct.pack("<IHHHH", 12 + 32, 0, 480, 16, 1) + (b"\x1f\x00" * 16)
        pix4 = struct.pack("<IHHHH", 12 + 8, 640, 0, 2, 2) + (b"\x10" * 8)
        tim4 = struct.pack("<II", 0x10, 0x08) + clut + pix4
        parsed4 = parse_tim(tim4)
        self.assertEqual(parsed4["bpp"], 0)
        self.assertIsNotNone(parsed4["clut"])
        self.assertEqual(parsed4["pix"]["pw"], 2)

        pix8 = struct.pack("<IHHHH", 12 + 16, 640, 0, 2, 4) + bytes(range(16))
        tim8 = struct.pack("<II", 0x10, 0x01) + pix8
        parsed8 = parse_tim(tim8)
        self.assertEqual(parsed8["bpp"], 1)
        self.assertIsNone(parsed8["clut"])

        with self.assertRaises(ValueError):
            parse_tim(b"\x00\x00\x00\x00\x00\x00\x00\x00")

    def test_parse_vab_and_seq(self) -> None:
        vh = bytearray(32 + 128 * 16 + 512 + 512)
        struct.pack_into("<4sIIIHHHHBBBBI", vh, 0, b"pBAV", 5, 0, 1024, 0, 1, 1, 1, 127, 64, 0, 0, 0)
        vh[32 : 32 + 5] = bytes([1, 127, 1, 0, 64])  # prog 0
        toff = 2080
        vh[toff + 2 : toff + 8] = bytes([127, 64, 60, 0, 0, 127])
        struct.pack_into("<H", vh, toff + 22, 1)
        struct.pack_into("<H", vh, 2080 + 512 + 2, 4)  # vag[1] size = 32 bytes
        vab = parse_vab_header(bytes(vh))
        self.assertEqual(vab["programs_count"], 1)
        self.assertEqual(vab["vag_sizes"], [32])

        # pQES SEQ: header 15 bytes + note on (delta=0, 0x90 0x3C 0x64) + delta=240 note off + FF 2F
        seq = (
            struct.pack(">4sIH3sBB", b"pQES", 1, 480, b"\x07\xa1\x20", 4, 2)
            + bytes([0x00, 0x90, 60, 100, 0x81, 0x70, 0x80, 60, 0, 0x00, 0xFF, 0x2F, 0x00])
        )
        midi, info = parse_seq(seq)
        self.assertTrue(midi.startswith(b"MThd"))
        self.assertIn(b"MTrk", midi)
        self.assertEqual(info["ppqn"], 480)
        self.assertEqual(len(info["voices"]), 1)

    def test_mcr_directory_deleted_chain_and_game_pairing(self) -> None:
        sig_a = bytes(range(1, 17))
        sig_b = bytes(range(17, 33))
        dummy_sys = bytearray(0x1600)
        dummy_sys[6:15] = b"TestGameA"
        dummy_sce = bytearray(0x0840)

        sys_a = _make_rm_save_payload("ＧａｍｅＡ".encode("shift_jis"), 0x11111111, b"MakerA", b"Game Alpha", sig_a, bytes(dummy_sys))
        sce_a = _make_rm_save_payload("ＳｃｅＡ".encode("shift_jis"), 0x22222222, b"MakerA", b"Game Alpha", sig_a, bytes(dummy_sce))
        sys_b = _make_rm_save_payload("ＧａｍｅＢ".encode("shift_jis"), 0x33333333, b"MakerB", b"Game Beta", sig_b, bytes(dummy_sys))
        sce_b = _make_rm_save_payload("ＳｃｅＢ".encode("shift_jis"), 0x44444444, b"MakerB", b"Game Beta", sig_b, bytes(dummy_sce))
        deleted_sys = _make_rm_save_payload("Ｄｅｌ".encode("shift_jis"), 0x55555555, b"Old", b"Deleted", b"\x00" * 16, bytes(dummy_sys))

        with tempfile.TemporaryDirectory() as tmp:
            tdir = Path(tmp)
            c1 = tdir / "card1.mcr"
            c2 = tdir / "card2.mcr"
            c1.write_bytes(_build_synthetic_mcr([
                (1, 0x51, "BASLUS-00640RMSYSA", sys_a),
                (3, 0x51, "BASLUS-00640RMSYSB", sys_b),
                (5, 0xA1, "BASLUS-00640RMSYSC", deleted_sys),
            ]))
            c2.write_bytes(_build_synthetic_mcr([
                (1, 0x51, "BASLUS-00640RMSCEA", sce_a),
                (3, 0x51, "BASLUS-00640RMSCEB", sce_b),
            ]))

            hdr = parse_mcr_header(c1.read_bytes())
            self.assertTrue(hdr["valid_mc"])
            self.assertTrue(hdr["checksum_ok"])
            slots = parse_mcr_directory(c1.read_bytes())
            chain, _ = reconstruct_save_chain(c1.read_bytes(), slots, 5)
            self.assertGreaterEqual(len(chain), 1)

            cat = catalog_mcr_cards([c1, c2])
            self.assertEqual(len(cat["pairs"]), 2)
            with self.assertRaises(ValueError):
                select_game_pair(cat["pairs"])

            picked_b = select_game_pair(cat["pairs"], slot="B")
            self.assertEqual(picked_b.game_title, "Game Beta")
            picked_a = select_game_pair(cat["pairs"], game_name="alpha")
            self.assertEqual(picked_a.slot_letter, "A")

    def test_rmsys_and_rmsce_layout_parsers(self) -> None:
        # Build a synthetic RMSYS with 1 hero, 1 monster, 1 custom char slot, 1 custom monster slot,
        # 1 template map (rec=5, sub_mode=1, sub_id=2) + 1 custom map (rec=9)
        mag_sz = 40
        itm_sz = 24
        her_sz = 0x7C + 260 * 2
        cls_sz = 52
        mon_sz = 52 * 2
        map0 = bytearray(19)
        map0[0:5] = b"World"
        map0[12] = 2
        map0[16] = 5
        map0[17] = 1
        map0[18] = 2
        map1 = bytearray(32 + 24 * 20 * 2)
        map1[0:4] = b"Town"
        map1[12] = 0
        map1[16] = 9
        map1[17:23] = struct.pack("<BBBBH", 0, 0, 24, 20, 0)
        map1[23:29] = struct.pack("<BBBBH", 0, 0, 24, 20, 0)

        sys_buf = bytearray(0x15B4 + mag_sz + itm_sz + her_sz + cls_sz + mon_sz + 0x113 + len(map0) + len(map1) + 58)
        sys_buf[0x0006:0x0013] = b"Generic Quest"
        sys_buf[0x0028:0x0034] = "ＨｅｒｏＡ".encode("shift_jis")[:12]
        sys_buf[0x0094:0x00A0] = "Ｂｏｓｓ１".encode("shift_jis")[:12]
        sys_buf[0x0157:0x0163] = "Ｔｉｔｌｅ".encode("shift_jis")[:12]
        struct.pack_into("<I", sys_buf, 0x0224, mag_sz)
        sys_buf[0x0228] = 1
        struct.pack_into("<I", sys_buf, 0x0318, itm_sz)
        sys_buf[0x031C] = 1
        struct.pack_into("<I", sys_buf, 0x0420, her_sz)
        sys_buf[0x0424] = 2
        struct.pack_into("<I", sys_buf, 0x043C, cls_sz)
        sys_buf[0x0440] = 1
        struct.pack_into("<I", sys_buf, 0x0458, mon_sz)
        sys_buf[0x045C] = 2
        struct.pack_into("<I", sys_buf, 0x0580, len(map0) + len(map1))
        struct.pack_into("<H", sys_buf, 0x0584, 2)

        sys_start = 0x15B4 + mag_sz + itm_sz + her_sz + cls_sz + mon_sz + 0x113
        sys_buf[sys_start : sys_start + len(map0)] = map0
        sys_buf[sys_start + len(map0) : sys_start + len(map0) + len(map1)] = map1

        layout = parse_rmsys_layout(bytes(sys_buf))
        self.assertEqual(layout.game_title, "Generic Quest")
        self.assertEqual(layout.custom_char_slots, ((0x45, "HeroA"),))
        self.assertEqual(layout.custom_monster_slots, ((0x64, "Boss1"),))
        self.assertEqual(layout.custom_title_bg_name, "Title")
        self.assertEqual(layout.used_tileset_rec_ids, (5, 9))
        self.assertEqual(layout.used_sub_tileset_ids, (2,))
        self.assertEqual(layout.encounter_zones_start, sys_start + len(map0) + len(map1))

        sce_buf = bytearray(0x0830)
        sce_buf[0x0014:0x0021] = b"Generic Quest"
        struct.pack_into("<I", sce_buf, 0x002C, 4)
        struct.pack_into("<H", sce_buf, 0x0032, 1)
        struct.pack_into("<H", sce_buf, 0x07F8, 2)
        sce_buf[0x07FB:0x07FE] = bytes([5, 6, 1])
        sce_hdr = parse_rmsce_header(bytes(sce_buf))
        self.assertEqual(sce_hdr["start_map_id"], 2)
        self.assertEqual((sce_hdr["start_x"], sce_hdr["start_y"], sce_hdr["start_facing"]), (5, 6, 1))
        self.assertEqual(sce_hdr["num_sce_blocks"], 1)

    def test_disassemble_bytecode_and_unhandled_opcode(self) -> None:
        len_tbl = [1] * RPG3_BYTECODE_LEN_COUNT
        len_tbl[0x02] = 2
        len_tbl[0x33] = 1
        len_tbl[0x39] = 1
        len_tbl[0x3A] = 1

        code = (
            bytes([0x10, 0, 1])
            + b"Hello\x00"
            + bytes([0x33, 0x02, 5, 0x3A, 0x02, 10, 0x39, 0x5E])
        )
        unhandled = []
        cmds, dlgs = disassemble_bytecode(code, len_tbl, {}, {}, {}, {}, {}, {}, unhandled)
        self.assertEqual(dlgs, ["Hello"])
        self.assertEqual(cmds[1]["op"], "CHOICE_YES_NO")
        self.assertEqual(cmds[1]["branch_indices"], [2, 3])
        self.assertTrue(cmds[-1]["unhandled"])
        self.assertEqual(len(unhandled), 1)
        self.assertEqual(unhandled[0]["opcode"], 0x5E)

    def test_rom_rejects_7z_and_unsupported_serial(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tdir = Path(tmp)
            fake_7z = tdir / "disc.7z"
            fake_7z.write_bytes(b"7z\xbc\xaf\x27\x1c")
            with self.assertRaises(ValueError):
                DiscImageReader(fake_7z)

            iso_bad = tdir / "pal.iso"
            iso_bad.write_bytes(
                _build_synthetic_iso([
                    ("/SYSTEM.CNF", b"BOOT = cdrom:\\SLES_000.01;1\r\n"),
                    ("/RPG3/RPG3.EXE", b"PS-X EXE" + b"\x00" * 0x800),
                    ("/RPG3/COMDATA.BIN", b"\x00" * 16),
                    ("/RPG3/SOUND0.BIN", b"\x00" * 16),
                ])
            )
            with DiscImageReader(iso_bad) as reader:
                with self.assertRaises(UnsupportedRomError):
                    validate_rom_disc(reader)

    def test_vab_sparse_programs_unsigned_shift_and_psx_pitch(self) -> None:
        # 2 active programs in sparse slots: prog 0 and prog 112 (matching SOUND0 BGM 11/20 pattern)
        vh = bytearray(32 + 128 * 16 + 2 * 512 + 512)
        struct.pack_into("<4sIIIHHHHBBBBI", vh, 0, b"pBAV", 5, 0, 2048, 0, 2, 2, 2, 127, 64, 0, 0, 0)
        vh[32 : 32 + 5] = bytes([1, 127, 1, 0, 64])  # prog 0
        vh[32 + 112 * 16 : 32 + 112 * 16 + 5] = bytes([1, 110, 1, 0, 64])  # prog 112

        # Block 0 -> prog 0, shift=123, pbmin=2, pbmax=3
        t0 = 2080
        vh[t0 + 2 : t0 + 8] = bytes([127, 64, 67, 123, 0, 120])
        vh[t0 + 12 : t0 + 14] = bytes([2, 3])
        struct.pack_into("<HH", vh, t0 + 20, 0, 1)

        # Block 1 -> prog 112, shift=200 (tests unsigned u8 preservation)
        t1 = 2080 + 512
        vh[t1 + 2 : t1 + 8] = bytes([100, 64, 60, 200, 36, 84])
        struct.pack_into("<HH", vh, t1 + 20, 112, 2)

        vab = parse_vab_header(bytes(vh))
        self.assertIn(0, vab["tones_by_prog"])
        self.assertIn(112, vab["tones_by_prog"])
        self.assertEqual(vab["tones_by_prog"][0][0]["shift"], 123)
        self.assertEqual(vab["tones_by_prog"][0][0]["pbmin"], 2)
        self.assertEqual(vab["tones_by_prog"][0][0]["pbmax"], 3)
        self.assertEqual(vab["tones_by_prog"][112][0]["shift"], 200)

        # MIPS RPG3.EXE 0x8008E168 note2pitch checks
        self.assertAlmostEqual(psx_pitch_semitones(66, 67, 123), -1.0 + 123.0 / 128.0)
        self.assertAlmostEqual(psx_pitch_step(66, 66, 0), 1.0)
        self.assertLessEqual(psx_pitch_step(127, 0, 127), 0x3FFF / 4096.0)

        # pQES SEQ with:
        # - CC99=20 loop start at tick 0
        # - Note-On ch 0 note 60 at tick 0
        # - Raw 3-byte 0xFF 0x51 tempo whose first byte is 0x03 (250,000 us = 240 BPM) at tick 120
        # - Mid-note pitch bend 0xE0 val=12288 (+0.5 normalized) at tick 240
        # - Note-Off + CC99=30 loop end at tick 480
        body = bytes([
            0x00, 0xB0, 99, 20,
            0x00, 0x90, 60, 100,
            0x78, 0xFF, 0x51, 0x03, 0xD0, 0x90,
            0x78, 0xE0, 0x00, 0x60,
            0x81, 0x70, 0x80, 60, 0,
            0x00, 0xB0, 99, 30,
            0x00, 0xFF, 0x2F, 0x00,
        ])
        seq = struct.pack(">4sIH3sBB", b"pQES", 1, 480, b"\x07\xa1\x20", 4, 2) + body
        midi, info = parse_seq(seq)
        self.assertIn(b"\xFF\x51\x03\x03\xD0\x90", midi)
        self.assertEqual(info["loop_start_sec"], 0.0)
        self.assertIsNotNone(info["loop_end_sec"])
        self.assertEqual(len(info["voices"]), 1)
        voice = info["voices"][0]
        # 120 ticks @ 500000 us/480 = 0.125s; remaining 360 ticks @ 250000 us/480 = 0.1875s -> 0.3125s
        self.assertAlmostEqual(voice["dur"], 0.3125, places=4)
        self.assertEqual(len(voice["bend_events"]), 1)
        self.assertAlmostEqual(voice["bend_events"][0][0], 0.1875, places=4)
        self.assertAlmostEqual(voice["bend_events"][0][1], (12288 - 8192) / 8192.0, places=4)

    def test_dynamic_field_maps_and_variable_encounter_zones(self) -> None:
        world_off = 0x15B4 + 0x7C  # header-only hero section, zero mag/itm/cls/mon bytes
        f0 = bytearray(275)
        f0[0:3] = b"F0\x00"
        f0[12] = 1
        f1 = bytearray(275 + 2 * 21 + 1 * 7)
        f1[0:3] = b"F1\x00"
        f1[12] = 1
        f1[273] = 2
        f1[274] = 1
        field_sz = len(f0) + len(f1)
        self.assertEqual(field_sz, 599)

        map0 = bytearray(19)
        map0[0:6] = b"TownA\x00"
        map0[12] = 2
        map0[13] = 4  # escape_x
        map0[14] = 9  # escape_y
        map0[15] = 3  # bgm_id
        map1 = bytearray(19)
        map1[0:6] = b"TownB\x00"
        map1[12] = 2

        ez_bytes = bytes([1, 7, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 0, 0])
        sys_buf = bytearray(world_off + field_sz + len(map0) + len(map1) + len(ez_bytes))
        sys_buf[0x0006:0x000B] = b"Field"
        struct.pack_into("<I", sys_buf, 0x0420, 0x7C)
        struct.pack_into("<I", sys_buf, 0x0560, field_sz)
        struct.pack_into("<H", sys_buf, 0x0564, 2)
        struct.pack_into("<I", sys_buf, 0x0580, len(map0) + len(map1))
        struct.pack_into("<H", sys_buf, 0x0584, 2)

        sys_buf[world_off : world_off + len(f0)] = f0
        sys_buf[world_off + len(f0) : world_off + field_sz] = f1
        sys_start = world_off + field_sz
        sys_buf[sys_start : sys_start + len(map0)] = map0
        sys_buf[sys_start + len(map0) : sys_start + len(map0) + len(map1)] = map1
        ez_start = sys_start + len(map0) + len(map1)
        sys_buf[ez_start : ez_start + len(ez_bytes)] = ez_bytes

        layout = parse_rmsys_layout(bytes(sys_buf))
        self.assertEqual(layout.field_sz, 599)
        self.assertEqual(layout.field_slots, 2)
        self.assertEqual(len(layout.field_map_spans), 2)
        self.assertEqual(layout.field_map_spans[1]["num_towns"], 2)
        self.assertEqual(layout.field_map_spans[1]["num_paths"], 1)
        self.assertEqual(layout.sys_maps_start, sys_start)
        self.assertEqual(layout.sys_map_spans[0]["escape_x"], 4)
        self.assertEqual(layout.sys_map_spans[0]["escape_y"], 9)
        self.assertEqual(layout.sys_map_spans[0]["bgm_id"], 3)
        self.assertEqual(layout.encounter_zones_start, ez_start)

        ez = parse_encounter_zones_section(bytes(sys_buf), layout.encounter_zones_start, layout.num_sys_blocks)
        self.assertEqual(len(ez), 2)
        self.assertEqual(ez[0]["battle_bgm_id"], 7)
        self.assertEqual(len(ez[0]["zones"]), 1)
        self.assertIs(ez[0]["zones"][0]["enabled"], True)
        self.assertEqual(ez[0]["zones"][0]["prob_level"], 6)
        self.assertEqual(len(ez[1]["zones"]), 0)

    def test_decode_all_12_page_conditions(self) -> None:
        cond_bytes = bytes([
            0x00, 0x05,        # switch_on 5
            0x10, 0x06,        # switch_off 6
            0x20, 0x01,        # hero_in_party 1
            0x30, 0x01,        # hero_not_in_party 1
            0x40, 0x02,        # has_item 2
            0x50, 0x02,        # not_has_item 2
            0x61, 0x23, 0x45,  # gold_gte 0x12345 = 74565
            0x70, 0x01, 0xF4,  # gold_lt 0x001F4 = 500
            0x83,              # party_size_eq 3
            0x92,              # party_size_ne 2
            0xA4,              # system_flag_on 4
            0xB5,              # system_flag_off 5
        ])
        conds = decode_page_conditions(cond_bytes, {2: {"name": "Herb"}}, {1: {"name": "Hero"}})
        self.assertEqual(len(conds), 12)
        self.assertEqual(
            [c["type"] for c in conds],
            [
                "switch_on",
                "switch_off",
                "hero_in_party",
                "hero_not_in_party",
                "has_item",
                "not_has_item",
                "gold_gte",
                "gold_lt",
                "party_size_eq",
                "party_size_ne",
                "system_flag_on",
                "system_flag_off",
            ],
        )
        self.assertEqual(conds[0]["switch_id"], 5)
        self.assertEqual(conds[1]["switch_id"], 6)
        self.assertEqual(conds[2]["hero_id"], 1)
        self.assertEqual(conds[4]["item_id"], 2)
        self.assertEqual(conds[6]["amount"], 74565)
        self.assertEqual(conds[7]["amount"], 500)
        self.assertEqual(conds[8]["count"], 3)
        self.assertEqual(conds[9]["count"], 2)
        self.assertEqual(conds[10]["flag"], 4)
        self.assertEqual(conds[11]["flag"], 5)

    def test_disassemble_verified_opcodes(self) -> None:
        len_tbl = [1] * RPG3_BYTECODE_LEN_COUNT
        for op, ln in {
            0x01: 6, 0x07: 3, 0x08: 1, 0x0A: 1, 0x0B: 5, 0x0C: 5, 0x0D: 1, 0x0E: 1,
            0x17: 3, 0x18: 2, 0x19: 2, 0x27: 1, 0x28: 1, 0x29: 1, 0x2C: 3, 0x2D: 9,
            0x2E: 9, 0x2F: 9, 0x30: 8, 0x31: 9, 0x34: 1, 0x39: 1, 0x3A: 1, 0x3B: 1,
            0x3C: 1, 0x3D: 1, 0x3E: 1, 0x3F: 1, 0x40: 1, 0x41: 1, 0x42: 2, 0x43: 4,
            0x44: 1, 0x4C: 1, 0x4D: 2, 0x55: 1, 0x56: 1, 0x57: 1, 0x58: 1, 0x59: 19,
            0x5A: 2, 0x5B: 1,
        }.items():
            len_tbl[op] = ln

        code = b"".join([
            bytes([0x01, 0x01, 0x02, 0x80, 3, 4]),         # 0: TELEPORT field map 2
            bytes([0x01, 0x02, 0x05, 0x00, 6, 7]),         # 1: TELEPORT dungeon map 5
            bytes([0x07, 1, 2]),                           # 2: SHIFT_SCREEN
            bytes([0x08]),                                 # 3: DEFAULT_SCREEN
            bytes([0x0A]),                                 # 4: SWING_SCREEN
            bytes([0x0B, 1, 2, 3, 4]),                     # 5: CHANGE_COLOR_FADE
            bytes([0x0C, 1, 5, 6, 7]),                     # 6: CHANGE_COLOR_INSTANT
            bytes([0x0D]),                                 # 7: DEFAULT_COLOR_FADE
            bytes([0x0E]),                                 # 8: DEFAULT_COLOR_INSTANT
            bytes([0x17]) + struct.pack("<H", 250),        # 9: INN cost 250
            bytes([0x18, 4]),                              # 10: GAME_SYSTEM_ON flag 4
            bytes([0x19, 4]),                              # 11: GAME_SYSTEM_OFF flag 4
            bytes([0x27]),                                 # 12: INFLICT_POISON
            bytes([0x28]),                                 # 13: INFLICT_PARALYSIS
            bytes([0x29]),                                 # 14: INFLICT_PETRIFY
            bytes([0x2C, 1, 2]),                           # 15: CHANGE_SKILL
            bytes([0x2D, 1, 2, 3, 4, 5, 6, 7, 8]),         # 16: ITEM_SHOP
            bytes([0x2E, 1, 2, 3, 4, 5, 6, 7, 8]),         # 17: SKILL_SHOP
            bytes([0x2F, 1, 2, 3, 4, 5, 6, 7, 8]),         # 18: TRADE_SHOP
            bytes([0x30, 3, 1, 2, 0, 0, 0, 0]),            # 19: BATTLE bgm=3 turn_limit=0
            bytes([0x31, 4, 1, 2, 0, 0, 0, 0, 5]),         # 20: TURN_LIMIT_BATTLE bgm=4 turn_limit=5
            bytes([0x34, 0x08, 0x39, 0x08, 0x3A]),         # 21..25: CHOICE_WIN_LOSS / DEFAULT_SCREEN / 0x39 sep / DEFAULT_SCREEN / 0x3A end
            bytes([0x3B, 0x3C, 0x3D, 0x3E, 0x3F]),         # 26..30
            bytes([0x40, 0x41, 0x42, 3, 0x43, 1, 2, 3, 0x44]),  # 31..35
            bytes([0x4C, 0x4D, 1]),                        # 36..37
            bytes([0x55, 0x56, 0x57, 0x58]),               # 38..41
            bytes([0x59]) + b"PART2".ljust(18, b"\x00"),   # 42: NEXT_SCENARIO
            bytes([0x5A, 2, 0x5B]),                        # 43..44: ENDING, SNAPSHOT
        ])
        unhandled = []
        cmds, _ = disassemble_bytecode(code, len_tbl, {}, {}, {}, {}, {}, {}, unhandled)
        self.assertEqual(unhandled, [])
        self.assertEqual(cmds[0]["op"], "TELEPORT")
        self.assertIs(cmds[0]["is_field"], True)
        self.assertEqual(cmds[0]["field_id"], 2)
        self.assertEqual(cmds[0]["town_idx"], 3)
        self.assertEqual(cmds[0]["map_id"], 0)
        self.assertEqual(cmds[0]["transition_name"], "White")
        self.assertIs(cmds[1]["is_field"], False)
        self.assertEqual(cmds[1]["map_id"], 5)
        self.assertEqual(cmds[1]["transition_name"], "Black Melt")
        self.assertEqual(
            [c["op"] for c in cmds[2:21]],
            [
                "SHIFT_SCREEN", "DEFAULT_SCREEN", "SWING_SCREEN",
                "CHANGE_COLOR_FADE", "CHANGE_COLOR_INSTANT",
                "DEFAULT_COLOR_FADE", "DEFAULT_COLOR_INSTANT",
                "INN", "GAME_SYSTEM_ON", "GAME_SYSTEM_OFF",
                "INFLICT_POISON", "INFLICT_PARALYSIS", "INFLICT_PETRIFY", "CHANGE_SKILL",
                "ITEM_SHOP", "SKILL_SHOP", "TRADE_SHOP",
                "BATTLE", "TURN_LIMIT_BATTLE",
            ],
        )
        self.assertEqual(cmds[9]["cost"], 250)
        self.assertEqual(cmds[10]["flag"], 4)
        self.assertEqual(cmds[11]["flag"], 4)
        self.assertEqual(cmds[19]["battle_bgm_id"], 3)
        self.assertEqual(cmds[19]["turn_limit"], 0)
        self.assertEqual(cmds[20]["battle_bgm_id"], 4)
        self.assertEqual(cmds[20]["turn_limit"], 5)
        self.assertEqual(cmds[21]["op"], "CHOICE_WIN_LOSS")
        self.assertEqual(cmds[21]["branch_indices"], [22, 24])
        self.assertEqual(
            [c["op"] for c in cmds[26:]],
            [
                "RESTORE_MAP_BGM", "FADE_SCREEN", "RECALL_BGM", "LOOP_EVENT", "SAVE_POINT",
                "PARTY_DISAPPEAR", "PARTY_DEFAULT", "FLASH_PARTY", "SET_HERO_GFX", "PARTY_GHOST",
                "GATHER_PARTY", "REMOVE_EQUIP",
                "UNABLE_TO_EXECUTE", "GAME_OVER", "DISPLAY_TITLE", "PROHIBIT_ESCAPE",
                "NEXT_SCENARIO", "ENDING", "SNAPSHOT",
            ],
        )
        self.assertEqual(cmds[42]["scenario_name"], "PART2")

    def test_optional_rom_tables_and_com801_field_parser(self) -> None:
        rom_path = Path("input/rom/RPG Maker (USA).bin")
        if not rom_path.exists():
            self.skipTest("Local ROM image not present")
        with DiscImageReader(rom_path) as reader:
            info = validate_rom_disc(reader)
            by_name = {Path(k).name.upper(): v for k, v in info["entries_by_path"].items()}
            exe = reader.read_file(by_name["RPG3.EXE"])
            comdata = reader.read_file(by_name["COMDATA.BIN"])

        tbl = extract_exe_tables(exe)
        bt = tbl["bytecode_table"]
        self.assertEqual(len(bt), 92)
        self.assertTrue(all(row["mapped"] and not row["stubbed"] for row in bt))
        ft = tbl["formulas_and_timings"]
        self.assertEqual(ft["screen_width"], 312)
        self.assertEqual(ft["screen_height"], 224)
        self.assertEqual(ft["teleport_transitions"], ["Black", "White", "Black Melt", "White Melt", "Black Shimmer", "White Shimmer"])
        self.assertEqual(ft["walk_frame_cycle"], [1, 0, 1, 2])
        self.assertEqual(ft["hero_step_sec"], 0.2)
        self.assertEqual(ft["teleport_fade_frames"], 80)
        self.assertEqual(len(ft["exp_table_0_22"]), 23)
        self.assertEqual(ft["exp_table_0_22"][-1], 94846)
        self.assertEqual(len(ft["encounter_prob_table"]), 9)

        sys801 = get_comdata_entry(exe, comdata, 801)[0x200:]
        layout = parse_rmsys_layout(sys801)
        ez = parse_encounter_zones_section(sys801, layout.encounter_zones_start, layout.num_sys_blocks)
        self.assertEqual(layout.field_sz, 0x45F)
        self.assertEqual(layout.field_slots, 3)
        self.assertEqual(len(layout.field_map_spans), 3)
        self.assertEqual(layout.field_map_spans[1]["num_towns"], 8)
        self.assertEqual(layout.field_map_spans[1]["num_paths"], 7)
        self.assertEqual(layout.num_sys_blocks, 75)
        self.assertEqual(len(ez), 75)
        self.assertEqual(sum(len(b["zones"]) for b in ez), 35)

    def test_l2_layering_and_page_call_event_emission(self) -> None:
        # Verify 0x20 sets overhead even when 0x80 impassable is set.
        atlas_lines = _format_atlas_source(
            "TileSetAtlasSource_0",
            "1_src0",
            [
                (0, 0, 0xA0, False, True),  # blocked + 0x20 overhead -> still overhead!
                (1, 0, 0x90, False, True),  # blocked + 0x10 ysort -> not overhead
            ],
        )
        atlas_text = "\n".join(atlas_lines)
        self.assertIn("0:0/0/custom_data_2 = true", atlas_text)
        self.assertNotIn("1:0/0/custom_data_2 = true", atlas_text)

        # Verify _emit_map_scene emits root y_sort_enabled and splits L2 into Object/YSort/Overhead.
        map_payload = {
            "map_id": 1,
            "name": "TestMap",
            "width": 3,
            "height": 1,
            "bgm_id": 1,
            "tileset_atlas": "",
            "layer1": [[0, 0, 0]],
            "layer2": [[200, 201, 202]],
            "layer2_above": [[0, 2, 1]],
            "sub_mode": 0,
            "intro_event": [
                {"page_index": 0, "conditions": [], "commands": [{"op": "WAIT", "opcode": 0x00, "frames": 1}]},
                {
                    "page_index": 1,
                    "conditions": [{"type": "switch_on", "switch_id": 5}],
                    "commands": [{"op": "CALL_EVENT", "opcode": 0x0F, "event_id": 2, "page_num": 1}, {"op": "WAIT", "opcode": 0x00, "frames": 9}],
                },
                {"page_index": 2, "conditions": [], "commands": [{"op": "END", "opcode": 0x06}]},
            ],
            "events": [],
        }
        scene_text = _emit_map_scene(map_payload, "res://m1.gd", None)
        self.assertIn("y_sort_enabled = true", scene_text)
        self.assertIn('[node name="ObjectLayer2" type="TileMapLayer" parent="."]', scene_text)
        self.assertIn('[node name="YSortLayer2" type="TileMapLayer" parent="."]\nz_index = 2\ny_sort_enabled = true\ny_sort_origin = -11', scene_text)
        self.assertIn('[node name="OverheadLayer2" type="TileMapLayer" parent="."]\nz_index = 10', scene_text)

        script_text = _emit_map_script(map_payload)
        self.assertIn("if i < INTRO_DEFS.size() - 1 and (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty()):", script_text)

        # Verify CALL_EVENT stops emitting subsequent commands on the same execution path.
        cmd_lines = _emit_cmd_range(
            [
                {"op": "CALL_EVENT", "opcode": 0x0F, "event_id": 2, "page_num": 1},
                {"op": "WAIT", "opcode": 0x00, "frames": 9},
            ],
            0,
            2,
            "\t",
            [0],
        )
        cmd_text = "\n".join(cmd_lines)
        self.assertIn("call_map_event(2, 1)", cmd_text)
        self.assertNotIn("wait_psx_frames(9)", cmd_text)

    def test_emit_project_320x240_resolution(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "proj"
            runtime_dir = Path("runtime")
            sys_json = {
                "game_title": "Synthetic",
                "title_edit": {"bg_id": 1, "bgm_id": 0, "text_enabled": True, "color": 1, "place": 0, "effect": 2},
                "config": {},
                "gameplay_edit": {},
                "credits": {},
                "startup": {},
                "terminology": {},
                "heroes": [],
                "classes": [],
                "items": [],
                "magics": [],
                "monsters": [],
                "field_maps": [],
                "encounter_zones": [],
                "global_l2_atlas": "",
                "global_l2_pass_meta": [],
                "global_l2_coords": [],
                "map_objects": {},
                "map_directory": [],
            }
            emit_godot_project(out_dir, runtime_dir, sys_json, {}, {"formulas_and_timings": {"screen_width": 312, "screen_height": 224}})
            pg_text = (out_dir / "project.godot").read_text(encoding="utf-8")
            self.assertIn("window/size/viewport_width=312", pg_text)
            self.assertIn("window/size/viewport_height=204", pg_text)
            self.assertIn("window/size/window_width_override=936", pg_text)
            self.assertIn("window/size/window_height_override=612", pg_text)
            self.assertIn('window/stretch/aspect="keep"', pg_text)

        self.assertEqual(clean_ascii(b"  My  Game  \x00"), "My  Game")
        self.assertEqual(clean_ascii(b"  My  Game  \x00", preserve_spaces=True).rstrip(" "), "  My  Game")
        self.assertEqual(clean_ascii(b"\xa6OFFICE\"\x00"), '\u201cOFFICE"')
        cmds, _ = disassemble_bytecode(
            b"\x10\x00\x01\xa6Hello\"\x00\x00",
            [1] * 92,
            {},
            {},
            {},
            {},
            {},
            {},
        )
        self.assertEqual(cmds[0]["text"], '\u201cHello"')
        from converter.mcr_transcoder.data_exporter import MAGIC_EFFECT_NAMES
        self.assertEqual(MAGIC_EFFECT_NAMES[9], "cure_curse")
        self.assertEqual(MAGIC_EFFECT_NAMES[34], "encounter_down")

    def test_text_formatter_dialogue_and_scrolling(self) -> None:
        self.assertTrue(is_speaker_header("Alice:"))
        self.assertTrue(is_speaker_header("Guard #2:"))
        self.assertTrue(is_speaker_header("Alice, Bob, Carol:"))
        self.assertTrue(is_speaker_header("Alice, Bob, Carol, Dave:"))
        self.assertTrue(is_speaker_header("half-a-Hero:"))
        self.assertFalse(is_speaker_header("as far as the:"))
        self.assertFalse(is_speaker_header("Cost: 10 Gold"))
        self.assertFalse(is_speaker_header("   Listen very carefully:"))
        self.assertFalse(is_speaker_header("components:", prev_line="  A tool has 3 main"))
        self.assertFalse(is_speaker_header("You learned:"))
        self.assertFalse(is_speaker_header("You received:"))
        self.assertFalse(is_speaker_header("You got:"))
        self.assertFalse(is_speaker_header("To activate:"))

        lines = [
            "Alice:",
            "  There is a guy in the cafe-",
            "teria asking questions.",
            "  It's easy -",
            "  Just push the button.",
            "Bob:",
            "   What?",
            "as far as the:",
            "     NORTH GATE?",
        ]
        windows = format_dialogue_windows(lines)
        self.assertEqual(len(windows), 2)
        self.assertTrue(windows[0].startswith("Alice:\n  There is a guy in the cafeteria asking questions."))
        self.assertIn("It's easy -\n  Just push the button.", windows[0])
        self.assertEqual(windows[1], "Bob:\n  What? as far as the:\n  NORTH GATE?")

        # Context-aware speaker rejections keep prose in the same window
        self.assertEqual(
            format_dialogue_windows([
                "Alice:",
                "  A tool has 3 main",
                "components:",
                " A Handle, a Metal Rod, and",
                "...ummm...",
                "Oh - a Bent Metal Rod.",
            ]),
            ["Alice:\n  A tool has 3 main components: A Handle, a Metal Rod, and ...ummm... Oh - a Bent Metal Rod."],
        )
        self.assertEqual(
            format_dialogue_windows([
                "Bob:",
                "   You have it...",
                "   don't you?",
                "   Listen very carefully:",
                "The longer it exists,",
                "the worse it gets.",
            ]),
            ["Bob:\n  You have it...\n  don't you?\n  Listen very carefully: The longer it exists, the worse it gets."],
        )
        self.assertEqual(
            format_dialogue_windows([
                "To activate:",
                "Insert an old tool you",
                "wish to upgrade.",
            ]),
            ["  To activate: Insert an old tool you wish to upgrade."],
        )
        self.assertEqual(
            format_dialogue_windows([
                "You learned:",
                "       \u201cSPELL\"!",
            ]),
            ["  You learned:\n  \u201cSPELL\"!"],
        )
        self.assertEqual(
            format_dialogue_windows([
                "Alice:",
                "  I have a piece",
                "of info:",
                "   There is a path ahead.",
            ]),
            ["Alice:\n  I have a piece of info: There is a path ahead."],
        )

        # Comma-separated group speakers start new dialogue windows with indented body
        group_windows = format_dialogue_windows([
            "Alice:",
            "  Ready?",
            "",
            "Alice, Bob, Carol, Dave:",
            "  NOOOO!!!",
        ])
        self.assertEqual(group_windows, ["Alice:\n  Ready?", "Alice, Bob, Carol, Dave:\n  NOOOO!!!"])

        # Quote / title colon newline rule (multi-line & inline)
        self.assertEqual(
            format_dialogue_windows([
                "This door is locked.",
                "It says:",
                "   \u201cROOM A\"",
                "If only I had the key.",
            ]),
            ["  This door is locked. It says:\n  \u201cROOM A\"\n  If only I had the key."],
        )
        self.assertEqual(
            format_dialogue_windows([
                "This door is locked.",
                "It says:  \u201cLAB\".",
            ]),
            ["  This door is locked. It says:\n  \u201cLAB\"."],
        )
        self.assertEqual(
            format_dialogue_windows([
                "This door is locked.",
                "",
                "It says:  MAIN OFFICE",
            ]),
            ["  This door is locked.\n  It says:\n  MAIN OFFICE"],
        )
        self.assertEqual(
            format_dialogue_windows(["You found:  Pure Elixir!"]),
            ["  You found:\n  Pure Elixir!"],
        )
        self.assertEqual(
            format_dialogue_windows(["You received:", "     400 gold coins!"]),
            ["  You received:\n  400 gold coins!"],
        )

        scroll_lines = [
            "    - LOG ENTRY -",
            "",
            "4/12 -",
            "   'We have made much pro-",
            "gress at the",
            "MAIN PLANT,",
            "over the past few months.",
            "",
            "            -----",
            "",
            "            - Manager",
        ]
        scroll_out = format_scrolling_text(scroll_lines)
        self.assertIn("- LOG ENTRY -", scroll_out)
        self.assertIn("4/12 -\n  'We have made much progress at the MAIN PLANT, over the past few months.", scroll_out)
        self.assertIn("-----\n\n- Manager", scroll_out)

        banner_scroll = [
            "",
            "          DAILY BULLETIN",
            "",
            "   A Notice From the",
            "       Head Office:",
            "",
            "  'Please keep all",
            "hallways clear.",
        ]
        banner_out = format_scrolling_text(banner_scroll)
        self.assertEqual(
            banner_out,
            "DAILY BULLETIN\n\nA Notice From the Head Office:\n\n  'Please keep all hallways clear.",
        )

    def test_text_formatter_banner_rules_and_emission(self) -> None:
        # Single-line headings and ellipsis captions stay unindented
        self.assertEqual(format_banner_text(["", "        GALLERY"]), "GALLERY")
        self.assertEqual(format_banner_text(["", "    Studio Presents"]), "Studio Presents")
        self.assertEqual(format_banner_text(["", "   Upgrading Tool..."]), "Upgrading Tool...")
        self.assertEqual(format_banner_text(["", "        The end?..."]), "The end?...")

        # Single-line period-terminated sentence or long prose gets 2-space indent
        self.assertEqual(
            format_banner_text(["", "A quiet wind blows through the empty hall."]),
            "  A quiet wind blows through the empty hall.",
        )
        self.assertEqual(
            format_banner_text(["This is a single line message that definitely exceeds forty-four characters"]),
            "  This is a single line message that definitely exceeds forty-four characters",
        )

        # Spatial diagrams preserve internal spacing
        diagram_lines = [
            "        3           2",
            "6       5",
            "               4         1",
        ]
        self.assertEqual(
            format_banner_text(diagram_lines),
            "3           2\n6       5\n4         1",
        )

        # Multi-line paragraphs with line-wrap hyphens, 3-space indent, and indented colon starter
        journal_lines = [
            "   The hall was quiet to-",
            "day after the storm.",
            "   One thing is for sure:",
            "If that tool still exists",
            "anywhere, its bearer will",
            "prevail...",
        ]
        self.assertEqual(
            format_banner_text(journal_lines),
            "  The hall was quiet today after the storm.\n"
            "  One thing is for sure: If that tool still exists anywhere, its bearer will prevail...",
        )

        # Multi-line heading + blank line + date + paragraph matches Message 1 rules
        mixed_lines = [
            "          DAILY BULLETIN",
            "",
            "4/12 -",
            "   We have finished the",
            "inspection at dawn.",
        ]
        self.assertEqual(
            format_banner_text(mixed_lines),
            format_scrolling_text(mixed_lines),
        )

        # Multi-line wrapped title with a mid-sentence "- " continuation stays a single indented paragraph
        self.assertEqual(
            format_banner_text([
                "Avoiding Awkward Encounters",
                "- Keys to Navigating",
                "Conflict in the Workplace",
            ]),
            "  Avoiding Awkward Encounters - Keys to Navigating Conflict in the Workplace",
        )

        # _emit_cmd_gdscript applies format_banner_text for style 4
        emitted = _emit_cmd_gdscript({"op": "MESSAGE", "style": 4, "lines": mixed_lines})
        expected = format_banner_text(mixed_lines).replace("\n", "\\n")
        self.assertEqual(emitted, [f'\tawait MenuStack.show_message("{expected}", 4)'])

    def test_speech_balloon_asset_stitching(self) -> None:
        from PIL import Image

        def make_4bpp_tim(w: int, h: int, color_fn, clut_rgba: List[Tuple[int, int, int, int]]) -> bytes:
            clut_bytes = bytearray()
            for r, g, b, a in clut_rgba[:16]:
                val = 0 if a == 0 else (((b >> 3) << 10) | ((g >> 3) << 5) | (r >> 3))
                if val == 0 and a > 0:
                    val = 1
                clut_bytes.extend(struct.pack("<H", val))
            clut_bytes = clut_bytes.ljust(32, b"\x00")
            clut_blk = struct.pack("<IHHHH", 12 + len(clut_bytes), 960, 32, 16, 1) + clut_bytes

            pix = bytearray((w // 2) * h)
            for y in range(h):
                for x in range(0, w, 2):
                    c0 = color_fn(x, y) & 0xF
                    c1 = color_fn(x + 1, y) & 0xF
                    pix[y * (w // 2) + (x // 2)] = c0 | (c1 << 4)
            pix_blk = struct.pack("<IHHHH", 12 + len(pix), 960, 136, w // 4, h) + pix
            return struct.pack("<II", 0x10, 0x08) + clut_blk + pix_blk

        pal = [(0, 0, 0, 0), (248, 0, 0, 255), (0, 248, 0, 255), (0, 0, 248, 255), (248, 248, 0, 255)] + [(255, 255, 255, 255)] * 11

        def balloon_color(x: int, y: int) -> int:
            if y < 21:
                return 1
            if 24 <= y < 45:
                return 2
            if 48 <= y < 56:
                return 3
            if 56 <= y < 77:
                return 4
            return 0

        tim0 = make_4bpp_tim(8, 8, lambda _x, _y: 1, pal)
        tim2 = make_4bpp_tim(8, 80, balloon_color, pal)
        com866 = tim0 + tim0 + tim2

        # Minimal COMDATA + RPG3.EXE stubs for extract_backgrounds_and_ui
        exe = bytearray(0x089C + 899 * 8)
        com = bytearray()

        def add_com(idx: int, blob: bytes) -> None:
            off = len(com)
            com.extend(blob)
            struct.pack_into("<II", exe, 0x089C + idx * 8, off, len(blob))

        # 10 backgrounds (867..896) + fonts (802, 803) + 866 + empty 852/853
        for b in range(10):
            base = 867 + b * 3
            add_com(base, b"\x00" * 512)
            add_com(base + 1, b"\x00" * (288 * 104))
            add_com(base + 2, b"\x00" * (288 * 104))
        add_com(802, make_4bpp_tim(8, 8, lambda _x, _y: 1, pal))
        add_com(803, make_4bpp_tim(8, 8, lambda _x, _y: 1, pal))
        add_com(866, com866)

        with tempfile.TemporaryDirectory() as tmp:
            assets_dir = Path(tmp) / "assets"
            extract_backgrounds_and_ui(bytes(exe), bytes(com), assets_dir)
            with Image.open(assets_dir / "ui" / "ui_speech_balloon.png") as raw_img:
                self.assertEqual(raw_img.size, (8, 80))
            with Image.open(assets_dir / "ui" / "ui_speech_balloon_body.png") as body_img:
                self.assertEqual(body_img.size, (24, 21))
                self.assertEqual(body_img.getpixel((2, 2))[:3], (255, 0, 0))
                self.assertEqual(body_img.getpixel((10, 2))[:3], (0, 255, 0))
                self.assertEqual(body_img.getpixel((18, 2))[:3], (255, 255, 0))
            with Image.open(assets_dir / "ui" / "ui_speech_balloon_tail.png") as tail_img:
                self.assertEqual(tail_img.size, (8, 8))
                self.assertEqual(tail_img.getpixel((2, 2))[:3], (0, 0, 255))

    def test_event_page_priority_and_optional_rom_field_381(self) -> None:
        # Confirm EventDirector.gd and emitted Map_*.gd evaluate pages 0..N-1 (Page N -> Page 1)
        # while skipping conditionless higher pages (CALL_EVENT subroutines).
        ed_text = Path("runtime/addons/shinbun_runtime/autoloads/EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("for i in range(pages.size()):", ed_text)
        self.assertIn("if i < pages.size() - 1 and (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty()):", ed_text)

        rom_path = Path("input/rom/RPG Maker (USA).bin")
        if not rom_path.exists():
            return
        with DiscImageReader(rom_path) as reader:
            info = validate_rom_disc(reader)
            by_name = {Path(k).name.upper(): v for k, v in info["entries_by_path"].items()}
            exe = reader.read_file(by_name["RPG3.EXE"])
            comdata = reader.read_file(by_name["COMDATA.BIN"])

        self.assertEqual(len(get_comdata_entry(exe, comdata, 672)), 381)
        self.assertEqual(len(get_comdata_entry(exe, comdata, 673)), 381)
        with tempfile.TemporaryDirectory() as tmp:
            from PIL import Image
            assets_dir = Path(tmp) / "assets"
            manifest = extract_tilesets(exe, comdata, assets_dir, extra_rec_ids=[0], extra_sub_ids=[])
            self.assertEqual(manifest["field_tileset"]["num_tiles"], 381)
            with Image.open(assets_dir / "tilesets" / "field_tileset.png") as f_img:
                self.assertEqual(f_img.size, (240, 39 * 24))

    def test_com852_gas_clut_and_runtime_fidelity_fixes(self) -> None:
        from PIL import Image

        def make_8bpp_tim(w: int, h: int, fill_idx: int, clut_rgb: Tuple[int, int, int] | None) -> bytes:
            clut_blk = b""
            flag = 0x01
            if clut_rgb is not None:
                flag = 0x09
                r, g, b = clut_rgb
                val = ((b >> 3) << 10) | ((g >> 3) << 5) | (r >> 3)
                clut_bytes = struct.pack("<H", 0) + (struct.pack("<H", val) * 255)
                clut_blk = struct.pack("<IHHHH", 12 + len(clut_bytes), 832, 483, 256, 1) + clut_bytes
            pix = bytes([fill_idx] * (w * h))
            pix_blk = struct.pack("<IHHHH", 12 + len(pix), 832, 256, w // 2, h) + pix
            return struct.pack("<II", 0x10, flag) + clut_blk + pix_blk

        def make_4bpp_tim(w: int, h: int) -> bytes:
            clut_bytes = b"\x00\x00" + (b"\xff\x7f" * 15)
            clut_blk = struct.pack("<IHHHH", 12 + len(clut_bytes), 960, 32, 16, 1) + clut_bytes
            pix = bytes([0x11] * ((w // 2) * h))
            pix_blk = struct.pack("<IHHHH", 12 + len(pix), 960, 136, w // 4, h) + pix
            return struct.pack("<II", 0x10, 0x08) + clut_blk + pix_blk

        # Build a 17-entry COMDATA[852] stream: tim[0]=red, tim[1..14]=red, tim[15]=green, tim[16]=no CLUT (inherits tim[15] green!)
        tims_852 = [make_8bpp_tim(8, 8, 1, (248, 0, 0))]
        for _ in range(14):
            tims_852.append(make_8bpp_tim(8, 8, 1, None))
        tims_852.append(make_8bpp_tim(8, 8, 1, (0, 248, 0)))
        tims_852.append(make_8bpp_tim(8, 8, 1, None))

        exe = bytearray(0x089C + 899 * 8)
        com = bytearray()

        def add_com(idx: int, blob: bytes) -> None:
            off = len(com)
            com.extend(blob)
            struct.pack_into("<II", exe, 0x089C + idx * 8, off, len(blob))

        for b in range(10):
            base = 867 + b * 3
            add_com(base, b"\x00" * 512)
            add_com(base + 1, b"\x00" * (288 * 104))
            add_com(base + 2, b"\x00" * (288 * 104))
        add_com(802, make_4bpp_tim(8, 8))
        add_com(803, make_4bpp_tim(8, 8))
        add_com(866, make_4bpp_tim(8, 8))
        add_com(852, b"".join(tims_852))

        with tempfile.TemporaryDirectory() as tmp:
            assets_dir = Path(tmp) / "assets"
            extract_backgrounds_and_ui(bytes(exe), bytes(com), assets_dir)
            with Image.open(assets_dir / "effects" / "event_fx_16.png") as fx16:
                self.assertEqual(fx16.getpixel((0, 0))[:3], (0, 255, 0))

        sfx_text = Path("runtime/addons/shinbun_runtime/autoloads/ScreenFX.gd").read_text(encoding="utf-8")
        self.assertIn("camera_shift_sec_per_tile: float = 0.200", sfx_text)
        self.assertIn("cam.offset + delta", sfx_text)
        self.assertIn("begin_pre_fade_intro", sfx_text)
        self.assertIn("finish_pre_fade_intro", sfx_text)
        self.assertIn("_get_title_scanline_shader", sfx_text)
        self.assertIn("var tex_idx := 16 if (idx % 2) == 0 else 15", sfx_text)

        pc_text = Path("runtime/addons/shinbun_runtime/autoloads/PartyCaterpillar.gd").read_text(encoding="utf-8")
        self.assertIn("move_party_step_duration_sec: float = 0.200", pc_text)
        self.assertIn("step_duration_sec: float = -1.0", pc_text)
        self.assertNotIn("if not hero_visible:", pc_text)

        main_text = Path("runtime/addons/shinbun_runtime/scenes/Main.gd").read_text(encoding="utf-8")
        self.assertIn("camera.offset = Vector2.ZERO", main_text)
        self.assertIn("ScreenFX.begin_pre_fade_intro(reveal_sec, cover_col)", main_text)
        self.assertIn("await ScreenFX.finish_pre_fade_intro()", main_text)
        self.assertIn("await ScreenFX.play_teleport_out(transition, ScreenFX.teleport_fade_sec)", main_text)
        self.assertIn("AudioDirector.play_bgm(0)", main_text)

        self.assertIn("const WALK_FRAME_CYCLE: Array[int] = [1, 0, 1, 2]", pc_text)
        self.assertIn("format_psx_title_text", sfx_text)
        self.assertIn("play_teleport_out", sfx_text)
        self.assertIn("play_teleport_in", sfx_text)

    def test_clut_tile_animation_rotation_and_godot_tres(self) -> None:
        # 1. CLUT left rotation (direction = -1) & right rotation (direction = 0) across full cycle
        base_pal = [(i, 0, 0, 255) for i in range(16)]
        # Rotate slice [2, 3, 4] left (direction = -1)
        left_steps = [rotate_clut_palette(base_pal, 2, 3, s, direction=-1)[2:5] for s in range(4)]
        self.assertEqual(left_steps[0], [(2, 0, 0, 255), (3, 0, 0, 255), (4, 0, 0, 255)])
        self.assertEqual(left_steps[1], [(3, 0, 0, 255), (4, 0, 0, 255), (2, 0, 0, 255)])
        self.assertEqual(left_steps[2], [(4, 0, 0, 255), (2, 0, 0, 255), (3, 0, 0, 255)])
        self.assertEqual(left_steps[3], left_steps[0])

        # Rotate slice [2, 3, 4] right (direction = 0)
        right1 = rotate_clut_palette(base_pal, 2, 3, 1, direction=0)[2:5]
        self.assertEqual(right1, [(4, 0, 0, 255), (2, 0, 0, 255), (3, 0, 0, 255)])

        # 2. Synthetic PS-X EXE CLUT animation record parsing & bounds checks
        exe = bytearray(0x2000)
        t_addr = 0x80010080
        struct.pack_into("<8sI", exe, 0, b"PS-X EXE", 0)
        struct.pack_into("<I", exe, 0x18, t_addr)
        rec_ram = 0x80010800
        rec_off = (rec_ram - t_addr) + 0x800
        exe[rec_off : rec_off + 2] = bytes([2, 0])  # count=2, flag=0
        struct.pack_into("<BBbBB", exe, rec_off + 2, 4, 10, -1, 2, 5)
        struct.pack_into("<BBbBB", exe, rec_off + 7, 5, 0, -1, 1, 3)  # invalid delay=0 filtered out
        parsed = parse_clut_anim_record(bytes(exe), rec_ram)
        self.assertEqual(
            parsed,
            [{"pal_idx": 4, "frame_delay": 10, "direction": -1, "start_color": 2, "num_colors": 5}],
        )

        # 3. Godot 4.3 animated TileSet .tres syntax & map cell routing to sources 3/4/5 vs 0/1/2
        tres = _emit_tileset_tres(
            [(0, "res://assets/tilesets/tileset_rec_000.png", [(0, 0, 0, False, False)])],
            [
                (
                    3,
                    "res://assets/tilesets/tileset_rec_000_anim.png",
                    [
                        {
                            "tid": 12,
                            "row": 0,
                            "num_frames": 3,
                            "frame_delay": 10,
                            "direction": -1,
                            "pal_idx": 4,
                            "start_color": 2,
                            "pass_byte": 0xA0,
                            "is_gl2": False,
                            "is_primary_l2": True,
                        }
                    ],
                )
            ],
        )
        self.assertIn("load_steps=5", tres)
        self.assertIn("0:0/animation_columns = 3", tres)
        self.assertIn("0:0/animation_frame_0/duration = 0.166667", tres)
        self.assertIn("0:0/animation_frame_2/duration = 0.166667", tres)
        self.assertIn("0:0/0/physics_layer_0/polygon_0/points", tres)
        self.assertIn("0:0/0/custom_data_2 = true", tres)
        self.assertIn('sources/3 = SubResource("TileSetAtlasSource_3")', tres)

        scene_txt = _emit_map_scene(
            {
                "map_id": 1,
                "name": "AnimTest",
                "width": 2,
                "height": 1,
                "sub_mode": 1,
                "sub_tile_map": [3, 4],
                "layer1": [[0, 12]],
                "layer2": [[40, 205]],
                "layer2_above": [[0, 0]],
                "events": [],
            },
            "res://m1.gd",
            "res://resources/tilesets/tileset_rec_000_sub_01.tres",
            prim_anim_rows={12: 2, 205: 4},
            gl2_anim_rows={40: 1},
            sub_anim_rows={3: 0},
        )
        # Verify WallpaperLayer wraps SubGroundLayer0 and animated source IDs (3, 4, 5) are encoded
        self.assertIn('[node name="WallpaperLayer" type="CanvasLayer" parent="."]', scene_txt)
        self.assertIn("layer = -1", scene_txt)
        self.assertIn("metadata/wallpaper_size = Vector2i(312, 240)", scene_txt)

        def decode_cells(layer_name: str, parent_name: str = ".") -> List[Tuple[int, int, int, int, int]]:
            marker = f'[node name="{layer_name}" type="TileMapLayer" parent="{parent_name}"]'
            block = scene_txt.split(marker, 1)[1]
            pba_line = next(ln for ln in block.splitlines() if ln.startswith("tile_map_data = PackedByteArray("))
            raw = bytes(int(x.strip()) for x in pba_line[len("tile_map_data = PackedByteArray(") : -1].split(","))
            return [struct.unpack_from("<hhHHH", raw, 2 + i * 12) for i in range((len(raw) - 2) // 12)]

        self.assertEqual(decode_cells("SubGroundLayer0", "WallpaperLayer"), [(0, 0, 5, 0, 0), (1, 0, 2, 4, 0)])
        self.assertEqual(decode_cells("GroundLayer1"), [(1, 0, 3, 0, 2)])
        self.assertEqual(decode_cells("ObjectLayer2"), [(0, 0, 4, 0, 1), (1, 0, 3, 0, 4)])

        # 4. Optional full ROM verification when disc image is available
        rom_path = Path("input/rom/RPG Maker (USA).bin")
        if rom_path.exists():
            with DiscImageReader(rom_path) as reader:
                info = validate_rom_disc(reader)
                by_name = {Path(k).name.upper(): v for k, v in info["entries_by_path"].items()}
                rom_exe = reader.read_file(by_name["RPG3.EXE"])
            anims = extract_tile_animations(rom_exe)
            self.assertEqual(len(anims["primary"]), 68)
            self.assertEqual(len(anims["primary"]["0"]), 4)
            self.assertEqual(len(anims["sub"]), 9)
            self.assertEqual(len(anims["global_l2"]), 12)

    def test_sub_mode_wallpaper_non_repeating(self) -> None:
        sub_map = [1 + (i % 90) for i in range(130)]
        scene_txt = _emit_map_scene(
            {
                "map_id": 25,
                "name": "WallpaperTest",
                "width": 24,
                "height": 20,
                "sub_mode": 1,
                "sub_tile_map": sub_map,
                "layer1": [[0] * 24 for _ in range(20)],
                "layer2": [[-1] * 24 for _ in range(20)],
                "layer2_above": [[0] * 24 for _ in range(20)],
                "events": [],
            },
            "res://m25.gd",
            "res://resources/tilesets/tileset_rec_000_sub_01.tres",
            sub_dims=(13, 10),
        )
        self.assertIn('[node name="WallpaperLayer" type="CanvasLayer" parent="."]', scene_txt)
        self.assertIn("layer = -1", scene_txt)
        self.assertIn("metadata/wallpaper_size = Vector2i(312, 240)", scene_txt)

        def decode_cells(layer_name: str, parent_name: str = ".") -> List[Tuple[int, int, int, int, int]]:
            marker = f'[node name="{layer_name}" type="TileMapLayer" parent="{parent_name}"]'
            block = scene_txt.split(marker, 1)[1]
            pba_line = next(ln for ln in block.splitlines() if ln.startswith("tile_map_data = PackedByteArray("))
            raw = bytes(int(x.strip()) for x in pba_line[len("tile_map_data = PackedByteArray(") : -1].split(","))
            return [struct.unpack_from("<hhHHH", raw, 2 + i * 12) for i in range((len(raw) - 2) // 12)]

        sub_cells = decode_cells("SubGroundLayer0", "WallpaperLayer")
        self.assertEqual(len(sub_cells), 130)
        self.assertEqual({(c[0], c[1]) for c in sub_cells}, {(x, y) for y in range(10) for x in range(13)})
        self.assertEqual(decode_cells("GroundLayer1"), [])

    def test_sub_mode_bg_tile_and_invisible_hero_export(self) -> None:
        import json
        from converter.binary_structs import RPG3_BYTECODE_LEN_TABLE_RAM
        from converter.mcr_transcoder.data_exporter import export_game_data

        def decode_cells(txt: str, layer_name: str, parent_name: str = ".") -> List[Tuple[int, int, int, int, int]]:
            marker = f'[node name="{layer_name}" type="TileMapLayer" parent="{parent_name}"]'
            block = txt.split(marker, 1)[1]
            pba_line = next(ln for ln in block.splitlines() if ln.startswith("tile_map_data = PackedByteArray("))
            raw = bytes(int(x.strip()) for x in pba_line[len("tile_map_data = PackedByteArray(") : -1].split(","))
            return [struct.unpack_from("<hhHHH", raw, 2 + i * 12) for i in range((len(raw) - 2) // 12)]

        # 1. _emit_map_scene with sub_mode == 2, sub_id == 152 (non-animated)
        scene_bg = _emit_map_scene(
            {
                "map_id": 2,
                "name": "BgTileTest",
                "width": 3,
                "height": 2,
                "sub_mode": 2,
                "sub_id": 152,
                "layer1": [[0, 6, 0], [0, 0, 3]],
                "layer2": [[-1] * 3 for _ in range(2)],
                "layer2_above": [[0] * 3 for _ in range(2)],
                "events": [],
            },
            "res://m2.gd",
            "res://resources/tilesets/tileset_rec_001.tres",
        )
        self.assertNotIn("WallpaperLayer", scene_bg)
        self.assertIn('[node name="SubGroundLayer0" type="TileMapLayer" parent="."]', scene_bg)
        bg_cells = decode_cells(scene_bg, "SubGroundLayer0")
        self.assertEqual(len(bg_cells), 6)
        self.assertTrue(all(c[2:] == (0, 2, 15) for c in bg_cells))
        self.assertEqual(decode_cells(scene_bg, "GroundLayer1"), [(1, 0, 0, 6, 0), (2, 1, 0, 3, 0)])

        # 2. _emit_map_scene with sub_mode == 2, sub_id == 12 (animated primary tile)
        scene_anim_bg = _emit_map_scene(
            {
                "map_id": 3,
                "name": "BgAnimTest",
                "width": 2,
                "height": 1,
                "sub_mode": 2,
                "sub_id": 12,
                "layer1": [[0, 5]],
                "layer2": [[-1, -1]],
                "layer2_above": [[0, 0]],
                "events": [],
            },
            "res://m3.gd",
            "res://resources/tilesets/tileset_rec_001.tres",
            prim_anim_rows={12: 3},
        )
        self.assertEqual(decode_cells(scene_anim_bg, "SubGroundLayer0"), [(0, 0, 3, 0, 3), (1, 0, 3, 0, 3)])
        self.assertEqual(decode_cells(scene_anim_bg, "GroundLayer1"), [(1, 0, 0, 5, 0)])

        # 3. _emit_map_scene with sub_mode == 2, sub_id == 0 (no-op)
        scene_noop = _emit_map_scene(
            {
                "map_id": 4,
                "name": "BgNoopTest",
                "width": 2,
                "height": 1,
                "sub_mode": 2,
                "sub_id": 0,
                "layer1": [[0, 5]],
                "layer2": [[-1, -1]],
                "layer2_above": [[0, 0]],
                "events": [],
            },
            "res://m4.gd",
            "res://resources/tilesets/tileset_rec_001.tres",
        )
        self.assertNotIn("SubGroundLayer0", scene_noop)
        self.assertNotIn("WallpaperLayer", scene_noop)
        self.assertEqual(decode_cells(scene_noop, "GroundLayer1"), [(0, 0, 0, 0, 0), (1, 0, 0, 5, 0)])

        # 4. export_game_data: hero sprite_id == 0 -> sprite_file == "", and sub_mode == 2 passability
        t_addr = 0x80010000
        len_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
        exe_buf = bytearray(len_off + 256)
        exe_buf[0:8] = b"PS-X EXE"
        struct.pack_into("<I", exe_buf, 0x18, t_addr)

        her_bytes = bytearray(0x7C + 3 * 260)
        # Slot 1: invisible hero (sprite_id = 0)
        h1_off = 0x7C + 1 * 260
        her_bytes[h1_off : h1_off + 6] = b"Hidden"
        her_bytes[h1_off + 12] = 0
        her_bytes[h1_off + 251] = 1
        # Slot 2: visible hero (sprite_id = 1)
        h2_off = 0x7C + 2 * 260
        her_bytes[h2_off : h2_off + 5] = b"Actor"
        her_bytes[h2_off + 12] = 1
        her_bytes[h2_off + 251] = 1

        # One custom map block (sys_index = 1) with sub_mode = 2, sub_id = 2, 2x1 L1 = [0, 1]
        # Pad sys_index = 0 with a minimal custom map block so map_id=1 -> sys_index=1
        blk0 = bytearray(32)
        blk0[0:4] = b"Pad0"
        blk0[12] = 1  # custom map
        blk0[16] = 0  # rec_id=0

        blk1 = bytearray(32 + 2)
        blk1[0:6] = b"BgPass"
        blk1[12] = 1  # custom map
        blk1[16] = 0  # rec_id=0
        struct.pack_into("<BBBBH", blk1, 17, 0, 0, 2, 1, 0)
        struct.pack_into("<BBBBH", blk1, 23, 0, 0, 0, 0, 0)
        blk1[29] = 2  # sub_mode = 2
        blk1[30] = 2  # sub_id = 2
        blk1[31] = 0  # raw L1, raw L2
        blk1[32] = 0  # tile (0,0) = 0 -> inherits pass_meta[2]
        blk1[33] = 1  # tile (1,0) = 1 -> uses pass_meta[1]

        # Another map block (sys_index = 2) with sub_mode = 2, sub_id = 3 (blocked bg tile)
        blk2 = bytearray(32 + 2)
        blk2[0:7] = b"BgBlock"
        blk2[12] = 1
        blk2[16] = 0
        struct.pack_into("<BBBBH", blk2, 17, 0, 0, 2, 1, 0)
        struct.pack_into("<BBBBH", blk2, 23, 0, 0, 0, 0, 0)
        blk2[29] = 2
        blk2[30] = 3  # blocked bg tile
        blk2[31] = 0
        blk2[32] = 0
        blk2[33] = 1

        # Another map block (sys_index = 3) with sub_mode = 1 (wallpaper, t1=0 impassable)
        blk3 = bytearray(32 + 2)
        blk3[0:6] = b"WpMap3"
        blk3[12] = 1
        blk3[16] = 0
        struct.pack_into("<BBBBH", blk3, 17, 0, 0, 2, 1, 0)
        struct.pack_into("<BBBBH", blk3, 23, 0, 0, 0, 0, 0)
        blk3[29] = 1
        blk3[30] = 1
        blk3[31] = 0
        blk3[32] = 0
        blk3[33] = 1

        maps_bytes = bytes(blk0 + blk1 + blk2 + blk3)
        base = 0x15B4
        field_sz = 0x113
        sys_buf = bytearray(base + len(her_bytes) + field_sz + len(maps_bytes))
        sys_buf[0x0006:0x0010] = b"BgHeroTst\x00"
        struct.pack_into("<I", sys_buf, 0x0420, len(her_bytes))
        sys_buf[0x0424] = 3  # her_slots
        sys_buf[0x0426] = 0  # hero_remap[0]
        sys_buf[0x0427] = 1  # hero_remap[1] -> slot 1 (Hidden)
        sys_buf[0x0428] = 2  # hero_remap[2] -> slot 2 (Actor)
        struct.pack_into("<I", sys_buf, 0x0580, len(maps_bytes))
        struct.pack_into("<H", sys_buf, 0x0584, 4)
        struct.pack_into("<H", sys_buf, 0x0588 + 1 * 2, 1)  # map 1 -> sys 1
        struct.pack_into("<H", sys_buf, 0x0588 + 2 * 2, 2)  # map 2 -> sys 2
        struct.pack_into("<H", sys_buf, 0x0588 + 3 * 2, 3)  # map 3 -> sys 3
        sys_buf[base : base + len(her_bytes)] = her_bytes
        sys_buf[base + len(her_bytes) + field_sz :] = maps_bytes

        sce_buf = bytearray(0x82C)
        struct.pack_into("<H", sce_buf, 0x07F8, 1)

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "out"
            assets_dir = out_dir / "assets"
            (assets_dir / "tilesets").mkdir(parents=True)
            (assets_dir / "sprites").mkdir(parents=True)
            (assets_dir / "monsters").mkdir(parents=True)
            ts_manifest = {
                "primary_tilesets": {
                    "0": {
                        "rec_id": 0,
                        "default_width": 2,
                        "default_height": 1,
                        "c1": 4,
                        "c2": 4,
                        "l1_comdata": None,
                        "l2_comdata": None,
                        "atlas_file": "tileset_rec_000.png",
                        "pass_meta": [0x80, 0x00, 0x00, 0x80],
                    }
                },
                "sub_tilesets": {},
            }
            spr_manifest = {
                "map_objects": {},
                "builtin_characters": {
                    "1": {"file": "char_builtin_01.png", "variant_files": ["char_builtin_01.png"]}
                },
                "custom_characters": {},
            }
            (assets_dir / "tilesets" / "manifest.json").write_text(json.dumps(ts_manifest), encoding="utf-8")
            (assets_dir / "sprites" / "manifest.json").write_text(json.dumps(spr_manifest), encoding="utf-8")
            (assets_dir / "monsters" / "manifest.json").write_text("[]", encoding="utf-8")

            res = export_game_data(bytes(exe_buf), b"", bytes(sys_buf), bytes(sce_buf), out_dir)
            heroes = {h["id"]: h for h in res["system"]["heroes"]}
            self.assertEqual(heroes[1]["sprite_id"], 0)
            self.assertEqual(heroes[1]["sprite_file"], "")
            self.assertEqual(heroes[2]["sprite_id"], 1)
            self.assertEqual(heroes[2]["sprite_file"], "char_builtin_01.png")

            self.assertEqual(res["maps"][1]["passable"][0][0], 1)
            self.assertEqual(res["maps"][1]["passable"][0][1], 1)
            self.assertEqual(res["maps"][2]["passable"][0][0], 0)
            self.assertEqual(res["maps"][2]["passable"][0][1], 1)
            self.assertEqual(res["maps"][3]["passable"][0][0], 0)
            self.assertEqual(res["maps"][3]["passable"][0][1], 1)

    def test_compose_psx_window_frame(self) -> None:
        from PIL import Image

        fill_img = Image.new("RGBA", (32, 32), (10, 20, 30, 255))
        border_colors = [
            (255, 0, 0, 255),    # 0: TL
            (0, 255, 0, 255),    # 1: T
            (0, 0, 255, 255),    # 2: TR
            (255, 255, 0, 255),  # 3: R
            (255, 0, 255, 255),  # 4: BR
            (0, 255, 255, 255),  # 5: B
            (128, 64, 32, 255),  # 6: BL
            (64, 128, 192, 255), # 7: L
        ]
        borders = [Image.new("RGBA", (4, 4), col) for col in border_colors]
        frame = compose_psx_window_frame(fill_img, borders)
        self.assertEqual(frame.size, (40, 40))
        self.assertEqual(frame.getpixel((0, 0)), border_colors[0])
        self.assertEqual(frame.getpixel((12, 2)), border_colors[1])
        self.assertEqual(frame.getpixel((38, 1)), border_colors[2])
        self.assertEqual(frame.getpixel((37, 20)), border_colors[3])
        self.assertEqual(frame.getpixel((39, 39)), border_colors[4])
        self.assertEqual(frame.getpixel((20, 38)), border_colors[5])
        self.assertEqual(frame.getpixel((1, 37)), border_colors[6])
        self.assertEqual(frame.getpixel((2, 20)), border_colors[7])
        self.assertEqual(frame.getpixel((16, 16)), (10, 20, 30, 255))

    def test_runtime_message_sfx_and_camera_shift_bounds(self) -> None:
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        self.assertIn("func _play_message_sfx() -> void:", menu_text)
        self.assertIn('GameRegistry.config.get("message_sfx", 0)', menu_text)
        self.assertGreaterEqual(menu_text.count("_play_message_sfx()"), 4)
        show_msg_block = menu_text.split("func show_message(", 1)[1].split("if style == 4:", 1)[0]
        self.assertNotIn("AudioDirector.play_sfx", show_msg_block)
        unhandled_block = menu_text.split("func _unhandled_input(event: InputEvent) -> void:", 1)[1]
        dialogue_block = unhandled_block.split('if _mode == "inn"', 1)[0]
        self.assertNotIn("choice_confirm_sfx", dialogue_block)

        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        self.assertIn('var lu_sfx := int(config.get("level_up_sfx", 0))', reg_text)
        self.assertIn("if lu_sfx > 0:", reg_text)

        main_text = Path("runtime/addons/shinbun_runtime/scenes/Main.gd").read_text(encoding="utf-8")
        self.assertIn("@export var clamp_camera_to_map: bool = true", main_text)
        self.assertIn("@export var allow_camera_shift_beyond_bounds: bool = true", main_text)
        self.assertIn("func apply_camera_limits(", main_text)
        self.assertIn("func get_clamped_camera_rest_offset(", main_text)

        md_text = Path("runtime/addons/shinbun_runtime/autoloads/MapDirector.gd").read_text(encoding="utf-8")
        for fn in (
            "func apply_camera_limits(",
            "func get_clamped_camera_rest_offset(",
            "func is_camera_axis_clamped(",
            "func should_allow_camera_shift_beyond_bounds(",
        ):
            self.assertIn(fn, md_text)

        sfx_text = Path("runtime/addons/shinbun_runtime/autoloads/ScreenFX.gd").read_text(encoding="utf-8")
        self.assertIn("func clear_camera_shift_state() -> void:", sfx_text)
        self.assertIn("var _camera_shift_offset: Vector2 = Vector2.ZERO", sfx_text)
        self.assertIn("MapDirector.apply_camera_limits(", sfx_text)

    def test_item_u24_price_and_attached_magic_id_parsing(self) -> None:
        from converter.binary_structs import PSX_EXE_HEADER, RPG3_BYTECODE_LEN_TABLE_RAM
        from converter.mcr_transcoder.data_exporter import export_game_data

        # Build minimal synthetic EXE with valid header + 92-byte bytecode length table.
        t_addr = 0x80010000
        len_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
        exe_buf = bytearray(len_off + 256)
        exe_buf[0:8] = b"PS-X EXE"
        struct.pack_into("<I", exe_buf, 0x18, t_addr)

        # Magic slots: 2 slots (slot 0 unused, slot 1 = "ZapSpell"), 40B each
        mag_rec0 = bytearray(40)
        mag_rec0[0] = 0xDB
        mag_rec1 = bytearray(40)
        mag_rec1[0:8] = b"ZapSpell"
        mag_bytes = bytes(mag_rec0 + mag_rec1)

        # Item slots: 2 slots (slot 0 unused, slot 1 = Magic item price=10, rec[15]=30)
        itm_rec0 = bytearray(24)
        itm_rec0[0] = 0xDB
        itm_rec1 = bytearray(24)
        itm_rec1[0:9] = b"Test Band"
        itm_rec1[12] = 10   # price low byte
        itm_rec1[13] = 0    # price mid byte
        itm_rec1[14] = 0    # price high byte (u24 = 10)
        itm_rec1[15] = 30   # attached_magic_id (must NOT pollute price!)
        struct.pack_into("<h", itm_rec1, 16, 0)
        itm_rec1[18] = 0x76  # break rate 7, item_type 6 (tool/magic)
        struct.pack_into("<H", itm_rec1, 19, 0xFFFF)
        itm_rec1[21] = 0x40
        itm_rec1[22] = 0x38
        itm_rec1[23] = 0x33
        itm_bytes = bytes(itm_rec0 + itm_rec1)

        her_bytes = bytearray(0x7C)
        base = 0x15B4
        world_off = base + len(mag_bytes) + len(itm_bytes) + len(her_bytes)
        sys_buf = bytearray(world_off)
        sys_buf[0x0006:0x0010] = b"SynthTest\x00"
        struct.pack_into("<I", sys_buf, 0x0224, len(mag_bytes))
        struct.pack_into("<H", sys_buf, 0x0228, 2)
        sys_buf[0x022A] = 0
        sys_buf[0x022B] = 1
        struct.pack_into("<I", sys_buf, 0x0318, len(itm_bytes))
        struct.pack_into("<H", sys_buf, 0x031C, 2)
        sys_buf[0x031E] = 0
        sys_buf[0x031F] = 1
        struct.pack_into("<I", sys_buf, 0x0420, len(her_bytes))

        p = base
        sys_buf[p : p + len(mag_bytes)] = mag_bytes
        p += len(mag_bytes)
        sys_buf[p : p + len(itm_bytes)] = itm_bytes

        sce_buf = bytearray(0x82C)
        sce_buf[0x0004:0x0014] = b"\x00" * 16
        struct.pack_into("<H", sce_buf, 0x07F8, 1)

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "out"
            assets_dir = out_dir / "assets"
            (assets_dir / "tilesets").mkdir(parents=True)
            (assets_dir / "sprites").mkdir(parents=True)
            (assets_dir / "monsters").mkdir(parents=True)
            (assets_dir / "tilesets" / "manifest.json").write_text('{"primary_tilesets": {}, "sub_tilesets": {}}', encoding="utf-8")
            (assets_dir / "sprites" / "manifest.json").write_text('{"map_objects": {}, "builtin_characters": {}, "custom_characters": {}}', encoding="utf-8")
            (assets_dir / "monsters" / "manifest.json").write_text('[]', encoding="utf-8")

            res = export_game_data(bytes(exe_buf), b"", bytes(sys_buf), bytes(sce_buf), out_dir)
            items = res["system"]["items"]
            self.assertEqual(len(items), 1)
            self.assertEqual(items[0]["name"], "Test Band")
            self.assertEqual(items[0]["price"], 10)
            self.assertEqual(items[0]["attached_magic_id"], 30)

    def test_rom_monster_subtype_weapon_anim_tables_and_abilities(self) -> None:
        from converter.binary_structs import (
            MONSTER_GFX_ATTACK_SUBTYPE_TABLE,
            RPG3_BYTECODE_LEN_TABLE_RAM,
            WEAPON_SUBTYPE_ANIM_STAGES,
        )
        from converter.mcr_transcoder.data_exporter import export_game_data

        # 1. Verify ROM table dimensions and representative PSX OVL[15] / RPG3.EXE entries.
        self.assertEqual(len(MONSTER_GFX_ATTACK_SUBTYPE_TABLE), 100)
        self.assertEqual(MONSTER_GFX_ATTACK_SUBTYPE_TABLE[0], 3)
        self.assertEqual(MONSTER_GFX_ATTACK_SUBTYPE_TABLE[7], 9)
        self.assertEqual(MONSTER_GFX_ATTACK_SUBTYPE_TABLE[92], 5)
        self.assertEqual(MONSTER_GFX_ATTACK_SUBTYPE_TABLE[96], 10)
        self.assertEqual(list(WEAPON_SUBTYPE_ANIM_STAGES.keys()), list(range(11)))
        self.assertEqual(WEAPON_SUBTYPE_ANIM_STAGES[1][0]["sfx_id"], 47)
        self.assertEqual(WEAPON_SUBTYPE_ANIM_STAGES[5][0]["sfx_id"], 57)
        self.assertEqual(WEAPON_SUBTYPE_ANIM_STAGES[8][0]["sfx_id"], 54)
        self.assertEqual(WEAPON_SUBTYPE_ANIM_STAGES[8][1]["sfx_id"], 68)
        self.assertEqual(WEAPON_SUBTYPE_ANIM_STAGES[10][0]["sfx_id"], 56)

        # 2. Synthetic export verifying monster ability bits (0x01..0x40) & attack_sub_type.
        t_addr = 0x80010000
        len_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
        exe_buf = bytearray(len_off + 256)
        exe_buf[0:8] = b"PS-X EXE"
        struct.pack_into("<I", exe_buf, 0x18, t_addr)

        mon0 = bytearray(52)
        mon0[0] = 0xDB

        def _mk_mon(name: bytes, gfx_id: int, abi: int) -> bytes:
            m = bytearray(52)
            m[: len(name)] = name
            m[12] = gfx_id
            struct.pack_into("<8H", m, 14, 100, 10, 20, 10, 12, 8, 5, 5)
            m[34] = abi
            m[35] = 231
            m[43] = 100
            return bytes(m)

        # gfx=7 -> subtype 9, abi=0x22 -> ATK 3x + CRT UP
        # gfx=105 (custom >=100) -> subtype 10, abi=0x15 -> ATK 2x + Miss1/2 + NO CRT
        # gfx=12 -> subtype 7, abi=0x48 -> Auto AI + MG 2x
        mon_bytes = bytes(mon0) + _mk_mon(b"MonA", 7, 0x22) + _mk_mon(b"MonB", 105, 0x15) + _mk_mon(b"MonC", 12, 0x48)
        her_bytes = bytearray(0x7C)
        base = 0x15B4
        world_off = base + len(her_bytes) + len(mon_bytes)
        sys_buf = bytearray(world_off)
        sys_buf[0x0006:0x0010] = b"MonTest\x00"
        struct.pack_into("<I", sys_buf, 0x0420, len(her_bytes))
        struct.pack_into("<I", sys_buf, 0x0458, len(mon_bytes))
        struct.pack_into("<H", sys_buf, 0x045C, 4)
        for i in range(4):
            sys_buf[0x045E + i] = i
        sys_buf[base + len(her_bytes) : world_off] = mon_bytes

        sce_buf = bytearray(0x82C)
        sce_buf[0x0004:0x0014] = b"\x00" * 16
        struct.pack_into("<H", sce_buf, 0x07F8, 1)

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "out"
            assets_dir = out_dir / "assets"
            (assets_dir / "tilesets").mkdir(parents=True)
            (assets_dir / "sprites").mkdir(parents=True)
            (assets_dir / "monsters").mkdir(parents=True)
            (assets_dir / "tilesets" / "manifest.json").write_text('{"primary_tilesets": {}, "sub_tilesets": {}}', encoding="utf-8")
            (assets_dir / "sprites" / "manifest.json").write_text('{"map_objects": {}, "builtin_characters": {}, "custom_characters": {}}', encoding="utf-8")
            (assets_dir / "monsters" / "manifest.json").write_text('[]', encoding="utf-8")

            res = export_game_data(bytes(exe_buf), b"", bytes(sys_buf), bytes(sce_buf), out_dir)
            mons = res["system"]["monsters"]
            self.assertEqual(len(mons), 3)
            self.assertEqual(mons[0]["attack_sub_type"], 9)
            self.assertEqual(mons[0]["actions_per_turn"], 3)
            self.assertTrue(mons[0]["crit_up"])
            self.assertFalse(mons[0]["no_crit"])

            self.assertEqual(mons[1]["attack_sub_type"], 10)
            self.assertEqual(mons[1]["actions_per_turn"], 2)
            self.assertTrue(mons[1]["miss_half"])
            self.assertTrue(mons[1]["no_crit"])

            self.assertEqual(mons[2]["attack_sub_type"], 7)
            self.assertEqual(mons[2]["actions_per_turn"], 1)
            self.assertTrue(mons[2]["auto_ai"])
            self.assertTrue(mons[2]["magic_2x"])

    def test_shop_sfx_negative_items_equip_slots_and_scroll_headings(self) -> None:
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")

        # 1. Shop & UI SFX must use PS1 RPG3.EXE SFX 4 (not SFX 11)
        self.assertIn("@export var shop_transaction_sfx: int = 4", menu_text)
        shop_confirm_block = menu_text.split("func _confirm_shop_action() -> void:", 1)[1]
        self.assertNotIn("AudioDirector.play_sfx(11", shop_confirm_block)
        self.assertEqual(shop_confirm_block.count("AudioDirector.play_sfx(shop_transaction_sfx"), 4)

        # 2. Negative item power & Food sub_type 0..7 (including EXP)
        self.assertIn('return "consumable" if int(it.get("power", 0)) != 0 else "key_item"', reg_text)
        self.assertIn('"exp":', reg_text)
        self.assertNotIn("maxi(1, pwr)", menu_text)
        self.assertNotIn("maxi(1, int(it.get(\"power\"", menu_text)
        self.assertNotIn('absi(int(it.get("power"', menu_text)
        self.assertNotIn('absi(int(it.get("power"', battle_text)
        self.assertIn("func _format_signed_delta(val: int) -> String:", menu_text)

        # 3. Equipped grey-out, bag swap, unequip, and R/L hand selection
        self.assertIn("func get_equipped_count(item_id: int) -> int:", reg_text)
        self.assertIn("func get_valid_equip_slots(item: Dictionary) -> Array[String]:", reg_text)
        self.assertIn("func unequip_slot_on_hero(hero_idx: int, slot: String) -> bool:", reg_text)
        self.assertIn("if get_item_count(item_id) <= 0:", reg_text)
        self.assertIn("var avail := GameRegistry.get_item_count(giid)", menu_text)
        self.assertIn("var can_eq := GameRegistry.can_hero_equip(hero, git) and avail > 0", menu_text)
        self.assertIn("func _render_pause_equip_menu(", menu_text)
        self.assertIn("func preview_hero_equip_stats(", reg_text)
        self.assertIn("elif lh_is_weap:", battle_text)

        # 4. Scrolling headings centering
        self.assertIn("@export var scrolling_center_headings: bool = true", menu_text)
        self.assertIn("func is_scrolling_heading_line(", menu_text)
        self.assertIn("HORIZONTAL_ALIGNMENT_CENTER if (scrolling_center_headings and is_scrolling_heading_line(", menu_text)

    def test_battle_slashes_per_cell_cluts_and_ps1_battle_ui_flow(self) -> None:
        from PIL import Image

        # 1. COMDATA[853] TIM[1] per-cell CLUT mapping (RPG3.EXE 0x80098568)
        def make_4bpp_tim_multi_clut(w: int, h: int, clut_rows: list[list[int]]) -> bytes:
            cw = len(clut_rows[0])
            ch = len(clut_rows)
            clut_data = bytearray()
            for r in clut_rows:
                for c in r:
                    clut_data += struct.pack("<H", c)
            clut_blk = struct.pack("<IHHHH", 12 + len(clut_data), 832, 480, cw, ch) + bytes(clut_data)
            pw = w // 4
            pix_data = bytearray([0x11] * (pw * 2 * h))  # every pixel uses palette index 1
            pix_blk = struct.pack("<IHHHH", 12 + len(pix_data), 704, 256, pw, h) + bytes(pix_data)
            return struct.pack("<II", 0x10, 0x08) + clut_blk + pix_blk

        clut_row0 = [0] * 64
        clut_row0[1] = 0x7FFF          # grp 0 idx 1 = white (greyscale group)
        clut_row0[16 + 1] = 0x001F      # grp 1 idx 1 = pure red-orange (cell 6/7 blunt starburst)
        clut_row1 = [0] * 64
        clut_row1[32 + 1] = 0x03E0      # grp 2 idx 1 = green
        clut_row2 = [0] * 64
        clut_row2[1] = 0x7C00           # row 2 grp 0 idx 1 = blue (cells 20..22)

        tim0 = make_4bpp_tim_multi_clut(32, 32, [[0] * 16])
        tim1 = make_4bpp_tim_multi_clut(256, 96, [clut_row0, clut_row1, clut_row2])

        exe = bytearray(0x089C + 899 * 8)
        com = bytearray()

        def add_com(idx: int, blob: bytes) -> None:
            off = len(com)
            com.extend(blob)
            struct.pack_into("<II", exe, 0x089C + idx * 8, off, len(blob))

        for b in range(10):
            base = 867 + b * 3
            add_com(base, bytes(512))
            add_com(base + 1, bytes(288 * 104))
            add_com(base + 2, bytes(288 * 104))
        add_com(802, tim0)
        add_com(803, tim0)
        add_com(866, tim0)
        add_com(853, tim0 + tim1)

        with tempfile.TemporaryDirectory() as tmp:
            assets_dir = Path(tmp) / "assets"
            extract_backgrounds_and_ui(bytes(exe), bytes(com), assets_dir)
            with Image.open(assets_dir / "effects" / "battle_slashes.png") as slash_img:
                self.assertEqual(slash_img.size, (256, 96))
                # Cell 0 (pattern 32) uses CLUT 0 -> white
                self.assertEqual(slash_img.getpixel((0, 0))[:3], (255, 255, 255))
                # Cell 6 (pattern 38, x=192, y=0) uses CLUT 1 -> red-orange
                self.assertEqual(slash_img.getpixel((192, 0))[:3], (255, 0, 0))
                # Cell 20 (pattern 52, x=128, y=64) uses CLUT 8 -> blue
                self.assertEqual(slash_img.getpixel((128, 64))[:3], (0, 0, 255))

        # 2. BattleScene.tscn simplified PS1 hierarchy & FX layering
        scene_text = Path("runtime/addons/shinbun_runtime/scenes/BattleScene.tscn").read_text(encoding="utf-8")
        for node_name in ('[node name="ActionStripPanel"', '[node name="PartyCardsContainer"', '[node name="SubMenuPanel"', '[node name="BattleFXLayer"'):
            self.assertIn(node_name, scene_text)
        self.assertLess(scene_text.index('[node name="PartyCardsContainer"'), scene_text.index('[node name="BattleFXLayer"'))

        # 3. BattleSystem.gd party bar, cyan target label, ui_digits popup, dual-wield mirroring + retargeting, defeat flow
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        self.assertIn('return ["fight", "auto", "flee", "plan", "config"]', battle_text)
        self.assertIn("func _find_next_alive_enemy_idx(", battle_text)
        self.assertIn("res://assets/ui/ui_digits.png", battle_text)
        self.assertIn("rect.flip_h = flip_h", battle_text)
        self.assertIn('"%s Has Been Defeated!"', battle_text)
        self.assertIn('"%s\'s Party was Defeated.."', battle_text)
        self.assertIn("AudioDirector.discard_battle_bgm()", battle_text)

        # 4. Game Over metallic blue zoom + scanline split exit
        sfx_text = Path("runtime/addons/shinbun_runtime/autoloads/ScreenFX.gd").read_text(encoding="utf-8")
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        audio_text = Path("runtime/addons/shinbun_runtime/autoloads/AudioDirector.gd").read_text(encoding="utf-8")
        self.assertIn("func animate_psx_title_label_exit_split(", sfx_text)
        self.assertIn("func discard_battle_bgm(", audio_text)
        self.assertIn("game_over_color_idx: int = 3", menu_text)
        self.assertIn('apply_psx_title_label_style(_modal_label, "Game Over"', menu_text)
        self.assertIn("animate_psx_title_label_exit_split(", menu_text)

        # 5. D-pad quick scroll & scrolling line spacing
        self.assertIn("@export var scrolling_line_spacing_px: int = 5", menu_text)
        self.assertIn("@export var allow_dpad_quick_scroll: bool = true", menu_text)
        self.assertIn("@export var quick_scroll_speed_multiplier: float = 4.0", menu_text)
        self.assertIn("func _is_any_dpad_pressed() -> bool:", menu_text)
        self.assertIn("func _finish_dialogue_typewriter() -> bool:", menu_text)
        self.assertIn("_scroll_tween.set_speed_scale(", menu_text)

    def test_battle_fonts_step_forward_equip_shift_no_k_and_shop_confirm(self) -> None:
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")

        # 1. Larger Battle UI fonts + step-forward animations
        self.assertIn("@export var battle_bar_font_size: int = 10", battle_text)
        self.assertIn("@export var battle_card_font_size: int = 12", battle_text)
        self.assertIn("@export var attacker_step_px: float = 8.0", battle_text)
        self.assertIn("func _step_hero_card(hero_idx: int, forward: bool) -> void:", battle_text)
        self.assertIn("func _step_enemy_sprite(en_idx: int, forward: bool) -> void:", battle_text)

        # 2. Equip hand-shifting & clear R/L hand popup
        self.assertIn("func get_other_hand_slot(slot: String) -> String:", reg_text)
        self.assertIn("func can_shift_hand_item_to_other(hero: Dictionary, slot: String) -> bool:", reg_text)
        self.assertIn('"[E]"', menu_text)
        self.assertIn('"(Empty)"', menu_text)

        # 3. Inventory "K" artifact removed
        self.assertNotIn('" K"', menu_text)

        # 4. PS1-style shop buy/sell confirmation UI
        self.assertIn('"buy_confirm"', menu_text)
        self.assertIn('"sell_confirm"', menu_text)
        self.assertIn('"Balance of %s"', menu_text)
        self.assertIn('"Quantity"', menu_text)
        self.assertIn('"Total"', menu_text)

    def test_playtest_fixes_jingles_durability_walk_and_bounds(self) -> None:
        # 1. Exact MIPS-verified break-rate table
        self.assertEqual(ITEM_BREAK_RATE_TABLE, (0, 1, 5, 10, 30, 50, 80, 100))

        # 2. Sony SEP multi-sequence jingle parser
        body0 = bytes([0x00, 0xC0, 0x0B, 0x00, 0x90, 60, 100, 0x60, 0x80, 60, 0, 0x00, 0xFF, 0x2F, 0x00])
        body1 = bytes([0x00, 0xC0, 0x0C, 0x00, 0x90, 64, 100, 0x60, 0x80, 64, 0, 0x00, 0xFF, 0x2F, 0x00])
        sep = (
            b"pQES\x00\x00"
            + struct.pack(">HH", 0, 480) + bytes([0x05, 0x16, 0x15, 0x04, 0x02]) + struct.pack(">I", len(body0)) + body0
            + struct.pack(">HH", 1, 480) + bytes([0x07, 0xA1, 0x20, 0x04, 0x02]) + struct.pack(">I", len(body1)) + body1
        )
        parsed = parse_sep(sep)
        self.assertEqual(len(parsed), 2)
        self.assertEqual(parsed[0][0], 0)
        self.assertEqual(parsed[1][0], 1)
        self.assertEqual(len(parsed[0][2]["voices"]), 1)
        self.assertEqual(parsed[1][2]["voices"][0]["n"], 64)

        # 3. AudioDirector sequential BGM fade-out & jingles (no crossfades)
        audio_text = Path("runtime/addons/shinbun_runtime/autoloads/AudioDirector.gd").read_text(encoding="utf-8")
        self.assertIn("func _transition_to_stream(", audio_text)
        self.assertIn("func play_jingle(", audio_text)
        self.assertIn("@export var bgm_fade_out_sec: float = 0.35", audio_text)
        self.assertIn("@export var jingle_fade_out_sec: float = 0.15", audio_text)
        self.assertNotIn("_bgm_decks", audio_text)
        self.assertNotIn("default_bgm_crossfade_sec", audio_text)

        # 3b. SEP jingles use resident VAB 0 (SND[0]/SND[1], programs 11..14), not SND[3]/SND[4]
        audio_py = Path("converter/rom_extractor/audio_extractor.py").read_text(encoding="utf-8")
        self.assertIn("sfx_vab,", audio_py)
        self.assertIn("sfx_vags,", audio_py)
        self.assertNotIn("jingle_vab", audio_py)
        self.assertNotIn("jingle_vags", audio_py)

        # 4. BattleSystem jingles, stepped-down bar font, item menu fix, defeat guard, dual-wield pause & shake overscan
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        battle_tscn = Path("runtime/addons/shinbun_runtime/scenes/BattleScene.tscn").read_text(encoding="utf-8")
        self.assertIn("@export var battle_bar_font_size: int = 10", battle_text)
        self.assertIn("@export var battle_intro_jingle_id: int = 3", battle_text)
        self.assertIn("@export var battle_victory_jingle_id: int = 2", battle_text)
        self.assertIn("func _get_usable_battle_items(", battle_text)
        self.assertIn('"%s Was Broken!"', battle_text)
        self.assertNotIn('if phase in ["magic", "satk"] else []', battle_text)
        self.assertNotIn('if phase == "item" else []', battle_text)
        self.assertIn("_input_busy", battle_text)
        self.assertIn('if phase != "command":', battle_text)
        self.assertIn("@export var dual_wield_hand_pause_sec: float = 0.28", battle_text)
        self.assertIn("_hit_flash_rect.offset_left = -16.0", battle_text)
        self.assertIn("offset_left = -16.0", battle_tscn)

        # 5. MenuStack & GameRegistry (gated encounters, usable equipped items, durability, clean equip popup)
        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        ev_text_brk = Path("runtime/addons/shinbun_runtime/autoloads/EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("const ITEM_BREAK_RATE_TABLE: Array[int] = [0, 1, 5, 10, 30, 50, 80, 100]", reg_text)
        self.assertIn("func get_inventory_and_equipped_ids() -> Array[int]:", reg_text)
        self.assertIn("func roll_item_break(", reg_text)
        self.assertIn('"removed_from_equip": removed_from_equip', reg_text)
        self.assertIn("@export var show_debug_settings: bool = false", menu_text)
        self.assertIn("@export var item_break_sfx: int = 30", menu_text)
        self.assertIn("@export var show_field_item_break_message: bool = true", menu_text)
        self.assertIn("func find_use_item_event_index(", ev_text_brk)
        self.assertIn("func _get_system_menu_options()", menu_text)
        self.assertIn("GameRegistry.get_inventory_and_equipped_ids()", menu_text)
        self.assertNotIn('"-> Equips to %s"', menu_text)
        self.assertNotIn('"-> Swaps with %s"', menu_text)

        # 6. Smooth pixel-snapped walking & no camera smoothing lurch
        cat_text = Path("runtime/addons/shinbun_runtime/autoloads/PartyCaterpillar.gd").read_text(encoding="utf-8")
        main_gd = Path("runtime/addons/shinbun_runtime/scenes/Main.gd").read_text(encoding="utf-8")
        main_tscn = Path("runtime/addons/shinbun_runtime/scenes/Main.tscn").read_text(encoding="utf-8")
        proj_cfg = Path("runtime/project.godot").read_text(encoding="utf-8")
        emit_py = Path("converter/mcr_transcoder/godot_emitter.py").read_text(encoding="utf-8")
        self.assertIn("func reset_walk_idle() -> void:", cat_text)
        self.assertIn("func _run_walk_loop(", main_gd)
        self.assertIn("position_smoothing_enabled = false", main_tscn)
        self.assertIn("2d/snap/snap_2d_transforms_to_pixel=true", proj_cfg)
        self.assertIn("2d/snap/snap_2d_transforms_to_pixel=true", emit_py)

        # 7. Event graphic-aware collision bounds, moving touch triggers, & passable event tile overrides
        ev_text = Path("runtime/addons/shinbun_runtime/autoloads/EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("func get_event_occupied_cells(", ev_text)
        self.assertIn("func _update_event_collision_bounds(", ev_text)
        self.assertIn("func _does_event_override_tile_passable(", ev_text)
        self.assertIn("cell_pass_override", ev_text)
        self.assertIn("_collision_shape_cache", ev_text)

    def test_playtest_round2_fixes_switches_balloons_layering_and_magic(self) -> None:
        # 1. AudioDirector bypasses stale .godot/imported/*.oggvorbisstr caches for .ogg files
        audio_text = Path("runtime/addons/shinbun_runtime/autoloads/AudioDirector.gd").read_text(encoding="utf-8")
        self.assertIn("AudioStreamOggVorbis.load_from_buffer(", audio_text)

        # 2. Food & Medicine party target selection + exact Medicine sub_type Cure Status labels
        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        self.assertIn("func get_medicine_cure_mask(sub_type: int) -> int:", reg_text)
        self.assertIn("func get_medicine_status_label(sub_type: int) -> String:", reg_text)
        self.assertIn("_pause_target_picking", menu_text)
        self.assertIn("_apply_cure_item_to_hero(", battle_text)

        # 3. Speech balloon sets text before size & clears stale custom_minimum_size + caches active_page anchor
        ev_text = Path("runtime/addons/shinbun_runtime/autoloads/EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("TextServer.VC_CHARS_AFTER_SHAPING", menu_text)
        self.assertIn("_balloon_label.text = chunk", menu_text)
        self.assertIn("_balloon_final_rect", menu_text)
        self.assertIn('st.get("active_page", {})', ev_text)

        # 4. Tile Layering: YSortLayer2 y_sort_origin = -11 aligns 24px center +12 to row*24 + 1
        fake_map = {
            "map_id": 1,
            "name": "SortTest",
            "width": 4,
            "height": 4,
            "l1_tiles": [0] * 16,
            "l2_tiles": [0] * 16,
            "events": [],
        }
        tscn_text = _emit_map_scene(fake_map, "res://scripts/maps/map_01_SortTest_events.gd", None)
        self.assertIn("y_sort_origin = -11", tscn_text)
        self.assertNotIn("y_sort_origin = -20", tscn_text)

        # 5. Treasure switch flag uses (eflags & 7) == 2 (eflags=2 true vs eflags=6 false) & isolated bitset
        self.assertTrue(is_treasure_event_flags(0x02))
        self.assertTrue(is_treasure_event_flags(0x22))
        self.assertFalse(is_treasure_event_flags(0x06))
        self.assertFalse(is_treasure_event_flags(0x01))
        self.assertIn("var treasure_switches: Dictionary = {}", reg_text)
        self.assertIn("signal treasure_switch_changed(", reg_text)
        self.assertIn("func eval_page_conditions(page: Dictionary, is_treasure: bool = false)", ev_text)

        # 6. Magic 3-stage 7-byte MIPS decoder
        # b0=65(sfx), b1=0x03(arrange=3H), b2=0x05(pattern=5), b3=(2<<3)|4(start=50%, end=200%),
        # b4=(7<<4)|0(start=Above, end=Top-Left), b5=(4<<4)|3(motion=Turn 24f, fade=Fall Apart), b6=2(rotate=Horiz 3D spin)
        st = decode_magic_stage(bytes([65, 0x03, 0x05, (2 << 3) | 4, (7 << 4) | 0, (4 << 4) | 3, 2]))
        self.assertEqual(st["sfx_id"], 65)
        self.assertEqual(st["arrange_mode"], 3)
        self.assertEqual(st["pattern_id"], 5)
        self.assertEqual(st["start_size_pct"], 50)
        self.assertEqual(st["end_size_pct"], 200)
        self.assertEqual(st["start_pos"], 0)
        self.assertEqual(st["end_pos"], 7)
        self.assertEqual(st["motion_mode"], 3)
        self.assertEqual(st["fade_mode"], 4)
        self.assertEqual(st["rotate_mode"], 2)
        self.assertEqual(st["duration_frames"], 24)
        # Also verify pattern 32..55 (battle_slashes) & short hold motion=11 -> 15f
        st2 = decode_magic_stage(bytes([0, 1, 35, 3 | (0 << 3), 0x11, (3 << 4) | 11, 3]))
        self.assertEqual(st2["pattern_id"], 35)
        self.assertEqual(st2["start_size_pct"], 100)
        self.assertEqual(st2["end_size_pct"], 800)
        self.assertEqual(st2["fade_mode"], 3)
        self.assertEqual(st2["motion_mode"], 11)
        self.assertEqual(st2["duration_frames"], 15)
        self.assertEqual(st2["rotate_mode"], 3)
        self.assertIn("func _decode_magic_stage(", battle_text)
        self.assertIn("battle_slashes.png", battle_text)

    def test_clut_zero_transparency_animated_objects_save_completeness_and_ps1_timing(self) -> None:
        from PIL import Image

        # 1. PS1 0x0000 BGR555 CLUT entries at cidx > 0 are transparent while 0x8000 (STP=1) is opaque black.
        clut_bytes = struct.pack("<16H", 0x0000, 0x0000, 0x8000, 0x7FFF, *([0] * 12))
        pal = decode_palette(clut_bytes, 16, transparent_zero=True)
        self.assertEqual(pal[0], (0, 0, 0, 0))
        self.assertEqual(pal[1], (0, 0, 0, 0))
        self.assertEqual(pal[2], (0, 0, 0, 255))
        self.assertEqual(pal[3], (255, 255, 255, 255))
        # Row 0: pixel 0 -> cidx 1 (0x0000 transparent), pixel 1 -> cidx 2 (0x8000 opaque black)
        pix_raw = bytearray(12 * 24)
        pix_raw[0] = 0x21
        img = render_4bpp_tile(bytes(pix_raw), 12, 0, 0, 24, 24, pal, transparent_zero=True)
        self.assertEqual(img.getpixel((0, 0)), (0, 0, 0, 0))
        self.assertEqual(img.getpixel((1, 0)), (0, 0, 0, 255))

        # 2. If ROM is present, verify Object 39 pvar=2 (obj_26_p2.png) is transparent & animated map_objects emit strips
        rom_path = Path("input/rom/RPG Maker (USA).bin")
        if rom_path.exists():
            from converter.rom_extractor.iso_reader import DiscImageReader

            with DiscImageReader(rom_path) as disc:
                _, entries = disc.walk_iso9660()
                by_path = {e.path.upper(): e for e in entries}
                exe = disc.read_file(by_path["/RPG3/RPG3.EXE"])
                com = disc.read_file(by_path["/RPG3/COMDATA.BIN"])
            with tempfile.TemporaryDirectory() as tmp:
                spr_manifest = extract_sprites(exe, com, Path(tmp) / "assets")
                with Image.open(Path(tmp) / "assets" / "sprites" / "obj_26_p2.png") as obj39_p2:
                    self.assertEqual(obj39_p2.size, (24, 24))
                    self.assertTrue(all(obj39_p2.getpixel((x, y))[3] == 0 for y in range(24) for x in range(24)))
                m116 = spr_manifest["map_objects"]["116"]
                self.assertIn("variant_anims", m116)
                self.assertEqual(m116["variant_anims"][0]["file"], "obj_74_anim.png")
                self.assertEqual(m116["variant_anims"][0]["frames"], 6)
                with Image.open(Path(tmp) / "assets" / "sprites" / "obj_74_anim.png") as anim116:
                    self.assertEqual(anim116.size, (48 * 6, 48))
                # spr_id=100 pvar=1 and 3 have identical cycled colors -> None, while pvar=0 and 2 animate
                m100 = spr_manifest["map_objects"]["100"]
                self.assertIsNotNone(m100["variant_anims"][0])
                self.assertIsNone(m100["variant_anims"][1])
                self.assertNotIn("variant_anims", spr_manifest["map_objects"]["0"])

        # 3. PS1 event sequence pacing emitted GDScript & EventDirector runtime controls
        cmds = [
            {"op": "PLAY_SFX", "opcode": 0x16, "sfx_id": 44, "pitch_idx": 14},
            {"op": "PLAY_SFX_DEFAULT", "opcode": 0x12, "sfx_id": 5},
            {"op": "SET_BGM_VOLUME", "opcode": 0x13, "level": 3},
            {"op": "SET_HERO_FACING", "opcode": 0x49, "facing": 1},
            {"op": "SET_EVENT_DIR", "opcode": 0x4E, "dir": 3},
            {"op": "TURN_RIGHT", "opcode": 0x52},
            {"op": "TURN_LEFT", "opcode": 0x53},
            {"op": "FLASH_EVENT", "opcode": 0x51, "frames": 6},
            {"op": "SET_EVENT_GFX", "opcode": 0x54, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "facing": 0},
            {"op": "PARTY_DISAPPEAR", "opcode": 0x40},
            {"op": "PARTY_DEFAULT", "opcode": 0x41},
            {"op": "PARTY_GHOST", "opcode": 0x44},
            {"op": "SET_HERO_GFX", "opcode": 0x43, "hero_id": 1, "gfx_id": 2, "pal_var": 1},
        ]
        gd_lines = "\n".join(_emit_cmd_range(cmds, 0, len(cmds), "\t", [0]))
        for expected in (
            "await EventDirector.pace_sfx_command(44, 14)",
            "await EventDirector.pace_sfx_command(5, 10)",
            "await AudioDirector.set_bgm_volume_level(3)",
            "await EventDirector.pace_hero_facing(1)",
            "await EventDirector.set_active_event_dir(3)",
            "await EventDirector.turn_active_event(1)",
            "await EventDirector.turn_active_event(-1)",
            "await EventDirector.flash_active_event(6)",
            'await EventDirector.set_active_event_gfx("map_object", 116, "obj_74.png", 0)',
            "await EventDirector.pace_party_display_mode(1)",
            "await EventDirector.pace_party_display_mode(0)",
            "await EventDirector.pace_party_display_mode(2)",
            "await EventDirector.pace_hero_gfx(1, 2, 1)",
        ):
            self.assertIn(expected, gd_lines)

        ev_text = Path("runtime/addons/shinbun_runtime/autoloads/EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("@export var ps1_command_pacing_enabled: bool = true", ev_text)
        self.assertIn("@export var event_timing_scale: float = 1.0", ev_text)
        self.assertIn("var _animated_obj_indices: Array[int] = []", ev_text)
        self.assertIn("var _visual_anim_event_indices: Array[int] = []", ev_text)
        self.assertIn("func _resolve_map_object_anim(", ev_text)

        # 4. Save/Load completeness & persistent hero roster
        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        main_text = Path("runtime/addons/shinbun_runtime/scenes/Main.gd").read_text(encoding="utf-8")
        audio_text = Path("runtime/addons/shinbun_runtime/autoloads/AudioDirector.gd").read_text(encoding="utf-8")
        cat_text = Path("runtime/addons/shinbun_runtime/autoloads/PartyCaterpillar.gd").read_text(encoding="utf-8")
        self.assertIn("var hero_roster: Dictionary = {}", reg_text)
        self.assertIn("func _normalize_hero_dict(", reg_text)
        self.assertIn("func get_or_create_roster_hero(", reg_text)
        self.assertIn('"hero_roster": roster_out', reg_text)
        self.assertIn('"variables": variables', reg_text)
        self.assertIn('"audio_state": AudioDirector.get_persisted_audio_state()', reg_text)
        self.assertIn("preserve_loaded_state: bool = false", ev_text)
        self.assertIn("preserve_loaded_state: bool = false", main_text)
        self.assertIn("func get_persisted_audio_state()", audio_text)
        self.assertIn("func restore_persisted_audio_state(", audio_text)
        self.assertIn("func restore_persisted_state(", cat_text)

    def test_screen_fx_clut_cycles_bgm_pause_battle_config_and_auto_plan(self) -> None:
        import json
        from PIL import Image

        def make_8bpp_tim_grad(w: int, h: int, fill_idx: int) -> bytes:
            clut_words = [0]
            for i in range(1, 256):
                r5 = min(31, i)
                g5 = min(31, (i * 2) % 32)
                b5 = min(31, (31 - i) % 32)
                clut_words.append((b5 << 10) | (g5 << 5) | r5)
            clut_bytes = struct.pack("<256H", *clut_words)
            clut_blk = struct.pack("<IHHHH", 12 + len(clut_bytes), 832, 485, 256, 1) + clut_bytes
            pix = bytes([fill_idx] * (w * h))
            pix_blk = struct.pack("<IHHHH", 12 + len(pix), 832, 256, w // 2, h) + pix
            return struct.pack("<II", 0x10, 0x09) + clut_blk + pix_blk

        def make_4bpp_tim(w: int, h: int) -> bytes:
            clut_bytes = b"\x00\x00" + (b"\xff\x7f" * 15)
            clut_blk = struct.pack("<IHHHH", 12 + len(clut_bytes), 960, 32, 16, 1) + clut_bytes
            pix = bytes([0x11] * ((w // 2) * h))
            pix_blk = struct.pack("<IHHHH", 12 + len(pix), 960, 136, w // 4, h) + pix
            return struct.pack("<II", 0x10, 0x08) + clut_blk + pix_blk

        tim_specs = [
            (48, 48, 1),   # 0: Skeleton
            (24, 24, 1),   # 1: Bird
            (24, 24, 1),   # 2
            (24, 24, 1),   # 3
            (48, 32, 5),   # 4: Explosion (start=4, num=9)
            (48, 32, 6),   # 5: Explosion (start=4, num=9)
            (48, 32, 3),   # 6: BigExp (start=1, num=15)
            (24, 24, 2),   # 7: Light Ball (start=1, num=12)
            (48, 24, 4),   # 8: Light (start=1, num=14)
        ] + [(24, 24, 1)] * 6 + [(72, 24, 1), (144, 48, 1), (72, 72, 1)]

        tims_852 = [make_8bpp_tim_grad(w, h, idx) for (w, h, idx) in tim_specs]
        exe = bytearray(0x089C + 899 * 8)
        com = bytearray()

        def add_com(idx: int, blob: bytes) -> None:
            off = len(com)
            com.extend(blob)
            struct.pack_into("<II", exe, 0x089C + idx * 8, off, len(blob))

        for b in range(10):
            base = 867 + b * 3
            add_com(base, b"\x00" * 512)
            add_com(base + 1, b"\x00" * (288 * 104))
            add_com(base + 2, b"\x00" * (288 * 104))
        add_com(802, make_4bpp_tim(8, 8))
        add_com(803, make_4bpp_tim(8, 8))
        add_com(866, make_4bpp_tim(8, 8))
        add_com(852, b"".join(tims_852))

        with tempfile.TemporaryDirectory() as tmp:
            assets_dir = Path(tmp) / "assets"
            extract_backgrounds_and_ui(bytes(exe), bytes(com), assets_dir)
            fx_dir = assets_dir / "effects"
            expected_cycles = {
                4: (48, 32, 9),
                5: (48, 32, 9),
                6: (48, 32, 15),
                7: (24, 24, 12),
                8: (48, 24, 14),
            }
            for fidx, (w, h, n_frames) in expected_cycles.items():
                cycle_path = fx_dir / f"event_fx_{fidx:02d}_cycle.png"
                self.assertTrue(cycle_path.is_file(), f"missing {cycle_path}")
                with Image.open(cycle_path) as strip:
                    self.assertEqual(strip.size, (w * n_frames, h))
                    self.assertNotEqual(strip.getpixel((0, 0)), strip.getpixel((w, 0)))

            manifest = json.loads((fx_dir / "manifest.json").read_text(encoding="utf-8"))
            by_idx = {entry["index"]: entry for entry in manifest["event_effects"]}
            for fidx, (_w, _h, n_frames) in expected_cycles.items():
                self.assertEqual(by_idx[fidx]["cycle_file"], f"event_fx_{fidx:02d}_cycle.png")
                self.assertEqual(by_idx[fidx]["cycle_frames"], n_frames)
                self.assertEqual(by_idx[fidx]["cycle_delay"], 2)

        sfx_text = Path("runtime/addons/shinbun_runtime/autoloads/ScreenFX.gd").read_text(encoding="utf-8")
        self.assertIn("class _ScreenEffectPlayer", sfx_text)
        self.assertIn("CYCLE_FRAME_COUNTS", sfx_text)
        self.assertIn("BLEND_MODE_ADD", sfx_text)

        audio_text = Path("runtime/addons/shinbun_runtime/autoloads/AudioDirector.gd").read_text(encoding="utf-8")
        for sym in (
            "signal jingle_finished(jingle_id: int)",
            "@export var bgm_resume_fade_in_sec: float = 0.45",
            "@export var jingle_resume_gap_sec: float = 0.25",
            "func is_jingle_playing()",
            "func await_jingle_finished()",
            "var current_bgm_pitch_scale: float = 1.0",
            "func set_bgm_pitch_scale(",
            "func pause_bgm_for_menu()",
            "func resume_bgm_from_menu()",
            "func push_battle_bgm_state()",
            "func pop_battle_bgm()",
        ):
            self.assertIn(sym, audio_text)

        menu_text = Path("runtime/addons/shinbun_runtime/autoloads/MenuStack.gd").read_text(encoding="utf-8")
        self.assertIn("AudioDirector.pause_bgm_for_menu()", menu_text)
        self.assertIn("AudioDirector.resume_bgm_from_menu()", menu_text)
        self.assertIn('"battle_msg_speed"', menu_text)

        reg_text = Path("runtime/addons/shinbun_runtime/autoloads/GameRegistry.gd").read_text(encoding="utf-8")
        for sym in (
            "const PLAN_ALL_ENABLED_MASK := 0x3FF",
            "func is_hero_plan_enabled(",
            "func toggle_hero_plan_bit(",
            '"battle_message_speed":',
            '"start_battle_auto":',
        ):
            self.assertIn(sym, reg_text)

        bat_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        for sym in (
            'const BATTLE_MSG_SPEED_LABELS: Array[String] = ["Confirm", "Slow", "Normal", "Fast", "No Messages"]',
            "BATTLE_MSG_SPEED_CONFIRM",
            "BATTLE_MSG_SPEED_NONE",
            "AudioDirector.await_jingle_finished()",
            "func _get_battle_plan_rows()",
            "func _choose_auto_hero_action(",
            "func _pick_auto_cure(",
            "func _pick_auto_aid(",
            "func _pick_auto_offense(",
        ):
            self.assertIn(sym, bat_text)

    def test_item_drop_sell_bits_magic_verbs_and_xl_monsters(self) -> None:
        import json
        from converter.binary_structs import MAGIC_VERB_TEMPLATES
        from converter.mcr_transcoder.data_exporter import export_game_data

        self.assertEqual(len(MAGIC_VERB_TEMPLATES), 20)
        self.assertEqual(MAGIC_VERB_TEMPLATES[2], "Invoke %s!")
        self.assertEqual(MAGIC_VERB_TEMPLATES[13], "Release %s!")
        self.assertEqual(MAGIC_VERB_TEMPLATES[19], "%s!")

        # Build a minimal valid RMSYS + RMSCE pair in memory with custom item flags, magic verbs, and monster widths
        sys_buf = bytearray(0x2000)
        sys_buf[0x06:0x18] = b"VerbDropTest".ljust(18, b"\x00")
        sig = b"\x11" * 16
        sys_buf[0x18:0x28] = sig

        mag_off = 0x15B4
        mag_slots = 4
        itm_off = mag_off + mag_slots * 40
        itm_slots = 4
        her_off = itm_off + itm_slots * 24
        her_slots = 2
        cls_off = her_off + 0x7C + her_slots * 260
        cls_slots = 2
        mon_off = cls_off + cls_slots * 52
        mon_slots = 3
        world_off = mon_off + mon_slots * 52
        sys_start = world_off
        ez_off = sys_start + 19

        struct.pack_into("<IH", sys_buf, 0x0224, mag_slots * 40, mag_slots)
        struct.pack_into("<IH", sys_buf, 0x0318, itm_slots * 24, itm_slots)
        struct.pack_into("<IH", sys_buf, 0x0420, 0x7C + her_slots * 260, her_slots)
        struct.pack_into("<IH", sys_buf, 0x043C, cls_slots * 52, cls_slots)
        struct.pack_into("<IH", sys_buf, 0x0458, mon_slots * 52, mon_slots)
        struct.pack_into("<IH", sys_buf, 0x0560, 0, 0)
        struct.pack_into("<IH", sys_buf, 0x0580, 19, 1)

        for i in range(mag_slots):
            sys_buf[0x022A + i] = i
        for i in range(itm_slots):
            sys_buf[0x031E + i] = i
        for i in range(her_slots):
            sys_buf[0x0426 + i] = i
        for i in range(cls_slots):
            sys_buf[0x0442 + i] = i
        for i in range(mon_slots):
            sys_buf[0x045E + i] = i
        struct.pack_into("<H", sys_buf, 0x0588 + 2, 1)

        # Magics 1..3 with bit 0x20 set on byte 17: 0x22 (Invoke), 0x2D (Release), 0x33 (%s!)
        for mid, nm, b17 in [(1, b"Zap", 0x22), (2, b"Flame", 0x2D), (3, b"Slash", 0x33)]:
            mo = mag_off + mid * 40
            sys_buf[mo : mo + 12] = nm.ljust(12, b"\x00")
            sys_buf[mo + 15] = 0x04
            sys_buf[mo + 17] = b17

        # Items 1..3: 0x10 (no sell, can drop), 0x20 (can sell, no drop), 0x30 (neither)
        for iid, nm, b21 in [(1, b"Trash", 0x10), (2, b"Tome", 0x20), (3, b"Key", 0x30)]:
            io = itm_off + iid * 24
            sys_buf[io : io + 12] = nm.ljust(12, b"\x00")
            sys_buf[io + 21] = b21

        # Hero 1 + Class 1
        sys_buf[cls_off + 52 : cls_off + 64] = b"Base".ljust(12, b"\x00")
        ho = her_off + 0x7C + 260
        sys_buf[ho : ho + 12] = b"Hero".ljust(12, b"\x00")
        sys_buf[ho + 251] = 1
        sys_buf[ho + 258] = 1 << 2

        # Monsters 1 (width 72) & 2 (width 240)
        for mid, nm in [(1, b"Imp"), (2, b"MegaBoss")]:
            mo = mon_off + mid * 52
            sys_buf[mo : mo + 12] = nm.ljust(12, b"\x00")
            sys_buf[mo + 12] = mid

        # SYS map 1 (mode 2 template) + encounter zone
        sys_buf[sys_start : sys_start + 12] = b"Start".ljust(12, b"\x00")
        sys_buf[sys_start + 12] = 2
        sys_buf[ez_off] = 0
        sys_buf[ez_off + 1] = 1

        sce_buf = bytearray(0x0900)
        sce_buf[0x04:0x14] = sig
        sce_buf[0x14:0x26] = b"VerbDropTest".ljust(18, b"\x00")
        struct.pack_into("<I", sce_buf, 0x002C, 20)
        struct.pack_into("<H", sce_buf, 0x0032, 1)
        struct.pack_into("<H", sce_buf, 0x0034 + 2, 1)
        struct.pack_into("<H", sce_buf, 0x07F8, 1)
        sce_buf[0x0807] = 1
        struct.pack_into("<H", sce_buf, 0x082C, 20)
        struct.pack_into("<I", sce_buf, 0x0833, 4)

        exe = bytearray(0xA0000)
        struct.pack_into("<I", exe, 0x18, 0x80010080)
        # COMDATA[0] directory entry at 0x089C -> offset=0, size=280
        struct.pack_into("<II", exe, 0x089C, 0, 280)
        com = bytes(280)

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp)
            (out_dir / "assets" / "tilesets").mkdir(parents=True)
            (out_dir / "assets" / "sprites").mkdir(parents=True)
            (out_dir / "assets" / "monsters").mkdir(parents=True)
            (out_dir / "assets" / "tilesets" / "manifest.json").write_text(json.dumps({
                "primary_tilesets": {
                    "0": {"default_width": 20, "default_height": 14, "c1": 1, "c2": 1, "l1_comdata": 0, "l2_comdata": None, "pass_meta": [0]}
                },
                "global_l2": {"atlas_file": "tileset_global_l2.png", "pass_meta": [0] * 194, "tile_coords": []},
            }), encoding="utf-8")
            (out_dir / "assets" / "sprites" / "manifest.json").write_text(json.dumps({
                "builtin_characters": {},
                "custom_characters": {},
            }), encoding="utf-8")
            (out_dir / "assets" / "monsters" / "manifest.json").write_text(json.dumps([
                {"id": 1, "physical_index": 1, "width": 72, "height": 120, "sprite_file": "m1.png"},
                {"id": 2, "physical_index": 2, "width": 240, "height": 120, "sprite_file": "m2.png"},
            ]), encoding="utf-8")

            res = export_game_data(bytes(exe), com, bytes(sys_buf), bytes(sce_buf), out_dir)

        sys_out = res["system"]
        mags = {m["id"]: m for m in sys_out["magics"]}
        self.assertEqual(mags[1]["verb_id"], 2)
        self.assertEqual(mags[1]["verb_template"], "Invoke %s!")
        self.assertEqual(mags[2]["verb_id"], 13)
        self.assertEqual(mags[2]["verb_template"], "Release %s!")
        self.assertEqual(mags[3]["verb_id"], 19)
        self.assertEqual(mags[3]["verb_template"], "%s!")

        itms = {it["id"]: it for it in sys_out["items"]}
        self.assertFalse(itms[1]["can_sell"])
        self.assertTrue(itms[1]["can_drop"])
        self.assertTrue(itms[2]["can_sell"])
        self.assertFalse(itms[2]["can_drop"])
        self.assertFalse(itms[3]["can_sell"])
        self.assertFalse(itms[3]["can_drop"])

        mons = {m["id"]: m for m in sys_out["monsters"]}
        self.assertFalse(mons[1]["is_extra_large"])
        self.assertTrue(mons[2]["is_extra_large"])

    def test_sparse_high_logical_item_250_and_take_item_emission(self) -> None:
        import json
        from converter.mcr_transcoder.data_exporter import export_game_data
        from converter.mcr_transcoder.godot_emitter import _emit_cmd_gdscript

        exe = bytearray(0x2000)
        com = {681: None}
        sys_buf = bytearray(0x2400)
        sys_buf[0x06:0x18] = b"SparseItem250".ljust(18, b"\x00")
        sig = b"\x22" * 16
        sys_buf[0x18:0x28] = sig

        mag_off = 0x15B4
        mag_slots = 2
        itm_off = mag_off + mag_slots * 40
        itm_slots = 4
        her_off = itm_off + itm_slots * 24
        her_slots = 2
        cls_off = her_off + 0x7C + her_slots * 260
        cls_slots = 2
        mon_off = cls_off + cls_slots * 52
        mon_slots = 2
        sys_start = mon_off + mon_slots * 52

        struct.pack_into("<IH", sys_buf, 0x0224, mag_slots * 40, mag_slots)
        struct.pack_into("<IH", sys_buf, 0x0318, itm_slots * 24, itm_slots)
        struct.pack_into("<IH", sys_buf, 0x0420, 0x7C + her_slots * 260, her_slots)
        struct.pack_into("<IH", sys_buf, 0x043C, cls_slots * 52, cls_slots)
        struct.pack_into("<IH", sys_buf, 0x0458, mon_slots * 52, mon_slots)
        struct.pack_into("<IH", sys_buf, 0x0560, 0, 0)
        struct.pack_into("<IH", sys_buf, 0x0580, 19, 1)
        for i in range(mag_slots):
            sys_buf[0x022A + i] = i
        for i in range(3):
            sys_buf[0x031E + i] = i
        sys_buf[0x031E + 250] = 3
        for i in range(her_slots):
            sys_buf[0x0426 + i] = i
        for i in range(cls_slots):
            sys_buf[0x0442 + i] = i
        for i in range(mon_slots):
            sys_buf[0x045E + i] = i
        struct.pack_into("<H", sys_buf, 0x0588 + 2, 1)

        # Physical item 0 sentinel (0xDB), 1..2 normal, 3 mapped by logical ID 250 -> Grease Scoop
        sys_buf[itm_off] = 0xDB
        for phys, nm, price in [(1, b"Rusty Hook", 50), (2, b"Keen Hook", 150), (3, b"Grease Scoop", 700)]:
            io = itm_off + phys * 24
            sys_buf[io : io + 12] = nm.ljust(12, b"\x00")
            sys_buf[io + 12] = price & 0xFF
            sys_buf[io + 13] = (price >> 8) & 0xFF
            sys_buf[io + 14] = (price >> 16) & 0xFF
            sys_buf[io + 18] = 0x01
            sys_buf[io + 19] = 0x1F

        sys_buf[cls_off + 52 : cls_off + 64] = b"Base".ljust(12, b"\x00")
        ho = her_off + 0x7C + 260
        sys_buf[ho : ho + 12] = b"Hero".ljust(12, b"\x00")
        sys_buf[ho + 251] = 1
        sys_buf[ho + 258] = 1 << 2
        sys_buf[mon_off + 52 : mon_off + 64] = b"Slime".ljust(12, b"\x00")
        sys_buf[sys_start : sys_start + 12] = b"Map1".ljust(12, b"\x00")
        sys_buf[sys_start + 12] = 2

        sce_buf = bytearray(0x900)
        sce_buf[0x04:0x14] = sig
        struct.pack_into("<H", sce_buf, 0x34 + 2, 1)
        struct.pack_into("<H", sce_buf, 0x07F8, 1)
        sce_buf[0x0807] = 1
        struct.pack_into("<H5sIBH", sce_buf, 0x082C, 14, b"\x00" * 5, 0, 0, 0)

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp)
            (out_dir / "assets" / "tilesets").mkdir(parents=True)
            (out_dir / "assets" / "sprites").mkdir(parents=True)
            (out_dir / "assets" / "monsters").mkdir(parents=True)
            (out_dir / "assets" / "tilesets" / "manifest.json").write_text(json.dumps({
                "primary_tilesets": {"0": {"default_width": 20, "default_height": 14, "c1": 1, "c2": 1, "l1_comdata": 0, "l2_comdata": None, "pass_meta": [0]}},
                "global_l2": {"atlas_file": "tileset_global_l2.png", "pass_meta": [0] * 194, "tile_coords": []},
            }), encoding="utf-8")
            (out_dir / "assets" / "sprites" / "manifest.json").write_text(json.dumps({"builtin_characters": {}, "custom_characters": {}}), encoding="utf-8")
            (out_dir / "assets" / "monsters" / "manifest.json").write_text(json.dumps([{"id": 1, "physical_index": 1, "width": 48, "height": 48, "sprite_file": "m1.png"}]), encoding="utf-8")
            res = export_game_data(bytes(exe), com, bytes(sys_buf), bytes(sce_buf), out_dir)

        itms = {it["id"]: it for it in res["system"]["items"]}
        self.assertIn(250, itms)
        self.assertEqual(itms[250]["name"], "Grease Scoop")
        self.assertEqual(itms[250]["price"], 700)
        self.assertEqual(itms[250]["physical_index"], 3)
        self.assertNotIn(3, itms)
        self.assertNotIn(4, itms)

        lines = _emit_cmd_gdscript({"op": "TAKE_ITEM", "item_id": 250}, "\t")
        self.assertEqual(lines, ["\tGameRegistry.take_item(250, 1)"])

    def test_ps1_battle_defeat_and_card_recoil_alignment(self) -> None:
        battle_text = Path("runtime/addons/shinbun_runtime/autoloads/BattleSystem.gd").read_text(encoding="utf-8")
        spec_text = Path("converter/SPEC.md").read_text(encoding="utf-8")

        self.assertIn("@export var enemy_defeat_duration_sec: float = 0.50", battle_text)
        self.assertIn("@export var enemy_defeat_additive_dissolve: bool = true", battle_text)
        self.assertIn("@export var enemy_crit_defeat_stretch_y: float = 2.0", battle_text)
        self.assertIn("@export var hero_hit_screen_flash: bool = true", battle_text)
        self.assertIn("@export var hero_hit_screen_shake: bool = false", battle_text)
        self.assertIn("@export var psx_beveled_party_cards: bool = true", battle_text)
        self.assertIn("@export var show_critical_hit_banner: bool = true", battle_text)
        self.assertIn("@export var party_card_slide_in: bool = true", battle_text)
        self.assertIn("func _play_enemy_defeat_anim(entries: Array, play_sfx: bool = true) -> void:", battle_text)
        self.assertIn("func _play_party_enter_anim() -> void:", battle_text)
        self.assertIn("func _attach_psx_card_bevel(card: PanelContainer, highlighted: bool) -> void:", battle_text)
        self.assertIn("func _get_party_card_row_count() -> int:", battle_text)
        self.assertIn('"Critical Hit!"', battle_text)
        self.assertIn("CanvasItemMaterial.BLEND_MODE_ADD", battle_text)
        self.assertIn('"scale:y", maxf(1.2, enemy_crit_defeat_stretch_y)', battle_text)
        self.assertIn('tween_property(card, "position:y"', battle_text)
        self.assertIn('tween_property(tr, "position:y", rest_y - recoil_px', battle_text)
        self.assertIn("0x8012AD88", spec_text)

    def test_custom_characters_exported_to_system_json_and_tres(self) -> None:
        import json
        from converter.mcr_transcoder.data_exporter import export_game_data
        from converter.mcr_transcoder.godot_emitter import emit_godot_project

        com = {681: None}
        exe = bytearray(0x2000)

        sys_buf = bytearray(0x2400)
        sig = b"\x33" * 16
        sys_buf[0x18:0x28] = sig

        mag_off = 0x15B4
        mag_slots = 1
        itm_off = mag_off + mag_slots * 40
        itm_slots = 1
        her_off = itm_off + itm_slots * 24
        her_slots = 2
        cls_off = her_off + 0x7C + her_slots * 260
        cls_slots = 2
        mon_off = cls_off + cls_slots * 52
        mon_slots = 1
        sys_start = mon_off + mon_slots * 52

        struct.pack_into("<IH", sys_buf, 0x0224, mag_slots * 40, mag_slots)
        struct.pack_into("<IH", sys_buf, 0x0318, itm_slots * 24, itm_slots)
        struct.pack_into("<IH", sys_buf, 0x0420, 0x7C + her_slots * 260, her_slots)
        struct.pack_into("<IH", sys_buf, 0x043C, cls_slots * 52, cls_slots)
        struct.pack_into("<IH", sys_buf, 0x0458, mon_slots * 52, mon_slots)
        struct.pack_into("<IH", sys_buf, 0x0560, 0, 0)
        struct.pack_into("<IH", sys_buf, 0x0580, 19, 1)
        sys_buf[0x0426 + 1] = 1
        sys_buf[0x0442 + 1] = 1
        struct.pack_into("<H", sys_buf, 0x0588 + 2, 1)
        sys_buf[cls_off + 52 : cls_off + 64] = b"Base".ljust(12, b"\x00")
        ho = her_off + 0x7C + 260
        sys_buf[ho : ho + 12] = b"Hero".ljust(12, b"\x00")
        sys_buf[ho + 251] = 1
        sys_buf[ho + 258] = 1 << 2
        sys_buf[sys_start : sys_start + 12] = b"Map1".ljust(12, b"\x00")
        sys_buf[sys_start + 12] = 2

        sce_buf = bytearray(0x900)
        sce_buf[0x04:0x14] = sig
        struct.pack_into("<H", sce_buf, 0x34 + 2, 1)
        struct.pack_into("<H", sce_buf, 0x07F8, 1)
        sce_buf[0x0807] = 1
        struct.pack_into("<H5sIBH", sce_buf, 0x082C, 14, b"\x00" * 5, 0, 0, 0)

        custom_chars = {
            "69": {"id": 69, "slot": 0, "name": "Alpha", "file": "char_custom_45_Alpha.png"},
            "76": {"id": 76, "slot": 7, "name": "Vehicle", "file": "char_custom_4C_Vehicle.png"},
        }
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp)
            (out_dir / "assets" / "tilesets").mkdir(parents=True)
            (out_dir / "assets" / "sprites").mkdir(parents=True)
            (out_dir / "assets" / "monsters").mkdir(parents=True)
            (out_dir / "assets" / "tilesets" / "manifest.json").write_text(json.dumps({
                "primary_tilesets": {"0": {"default_width": 20, "default_height": 14, "c1": 1, "c2": 1, "l1_comdata": 0, "l2_comdata": None, "pass_meta": [0]}},
                "global_l2": {"atlas_file": "tileset_global_l2.png", "pass_meta": [0] * 194, "tile_coords": []},
            }), encoding="utf-8")
            (out_dir / "assets" / "sprites" / "manifest.json").write_text(json.dumps({
                "builtin_characters": {},
                "custom_characters": custom_chars,
            }), encoding="utf-8")
            (out_dir / "assets" / "monsters" / "manifest.json").write_text(json.dumps([]), encoding="utf-8")

            res = export_game_data(bytes(exe), com, bytes(sys_buf), bytes(sce_buf), out_dir)
            self.assertEqual(res["system"]["custom_characters"], custom_chars)
            sys_json = json.loads((out_dir / "data" / "system.json").read_text(encoding="utf-8"))
            self.assertEqual(sys_json["custom_characters"], custom_chars)

            runtime_dir = Path(__file__).resolve().parent.parent.parent / "runtime"
            emit_godot_project(
                out_dir=out_dir,
                runtime_dir=runtime_dir,
                system_json=res["system"],
                maps_payloads=res["maps"],
                engine_tables={"formulas_and_timings": {}, "audio_tables": {}},
                audio_manifest={"bgm_tracks": []},
            )
            tres_text = (out_dir / "resources" / "system_database.tres").read_text(encoding="utf-8")
            self.assertIn("custom_characters = {", tres_text)
            self.assertIn("char_custom_4C_Vehicle.png", tres_text)

    def test_extract_ending_script_and_snapshot_await_emission(self) -> None:
        from converter.mcr_transcoder.godot_emitter import _emit_cmd_gdscript
        from converter.rom_extractor.exe_tables import (
            RPG3_ENDING_SCRIPT_START_RAM,
            extract_ending_script,
        )

        # 1. Emitter emits await for SNAPSHOT (0x5B)
        snap_lines = _emit_cmd_gdscript({"op": "SNAPSHOT"}, "\t")
        self.assertEqual(snap_lines, ["\tawait GameRegistry.capture_snapshot()"])

        # 2. Synthetic short EXE returns empty list safely
        self.assertEqual(extract_ending_script(b"\x00" * 16), [])

        # 3. Real ROM check when available
        rom_path = Path("input/rom/RPG Maker (USA).bin")
        if rom_path.exists():
            from converter.rom_extractor.iso_reader import DiscImageReader

            with DiscImageReader(rom_path) as disc:
                _, entries = disc.walk_iso9660()
                by_path = {e.path.upper(): e for e in entries}
                exe = disc.read_file(by_path["/RPG3/RPG3.EXE"])
            script = extract_ending_script(exe)
            self.assertGreater(len(script), 250)
            self.assertEqual(sum(1 for e in script if e.get("op") == "next_snapshot"), 37)
            self.assertEqual(sum(1 for e in script if e.get("op") == "wait_hold"), 41)
            self.assertEqual(script[-1]["op"], "end")
            texts = [e.get("text", "") for e in script if e.get("op") == "text"]
            self.assertIn("ORIGINAL GAME STAFF", texts)
            self.assertIn("RPG MAKER STAFF", texts)
            self.assertIn("End", texts)
            roles = [e for e in script if e.get("slot_kind") == "credit_role"]
            authors = [e for e in script if e.get("slot_kind") == "credit_author"]
            self.assertEqual([r["slot_index"] for r in roles], [0, 1, 2, 3])
            self.assertEqual([a["slot_index"] for a in authors], [0, 1, 2, 3])
            self.assertEqual(RPG3_ENDING_SCRIPT_START_RAM, 0x800986E8)

    def test_set_event_gfx_builtin_char_palette_variants(self) -> None:
        from converter.mcr_transcoder.data_exporter import disassemble_bytecode
        from converter.mcr_transcoder.godot_emitter import _emit_cmd_gdscript

        len_tbl = [0] * 128
        len_tbl[0x54] = 3
        spr_manifest = {
            "builtin_characters": {
                "27": {
                    "file": "char_builtin_1B.png",
                    "variant_files": [
                        "char_builtin_1B.png",
                        "char_builtin_1B_p1.png",
                        "char_builtin_1B_p2.png",
                        "char_builtin_1B_p3.png",
                    ],
                },
            },
            "map_objects": {
                "112": {
                    "file": "obj_70.png",
                    "variant_files": [
                        "obj_70.png",
                        "obj_70_p1.png",
                        "obj_70_p2.png",
                        "obj_70_p3.png",
                    ],
                },
            },
            "custom_characters": {
                "77": {"file": "char_custom_4D_Test.png"},
            },
        }
        code = bytes([
            0x54, 0x9B, 0x02,  # builtin_char 27, pal 2
            0x54, 0x9B, 0x00,  # builtin_char 27, pal 0
            0x54, 0x70, 0x03,  # map_object 112, pal 3
            0x54, 0xCD, 0x02,  # custom_char 77, pal 2 (ignored)
            0x54, 0x80, 0x00,  # none
        ])
        cmds, _ = disassemble_bytecode(
            code, len_tbl, {}, {}, {}, {}, {}, spr_manifest
        )
        self.assertEqual(len(cmds), 5)

        self.assertEqual(cmds[0]["sprite_type"], "builtin_char")
        self.assertEqual(cmds[0]["sprite_id"], 27)
        self.assertEqual(cmds[0]["pal"], 2)
        self.assertEqual(cmds[0]["sprite_file"], "char_builtin_1B_p2.png")

        self.assertEqual(cmds[1]["sprite_type"], "builtin_char")
        self.assertEqual(cmds[1]["sprite_id"], 27)
        self.assertEqual(cmds[1]["pal"], 0)
        self.assertEqual(cmds[1]["sprite_file"], "char_builtin_1B.png")

        self.assertEqual(cmds[2]["sprite_type"], "map_object")
        self.assertEqual(cmds[2]["sprite_id"], 112)
        self.assertEqual(cmds[2]["pal"], 3)
        self.assertEqual(cmds[2]["sprite_file"], "obj_70_p3.png")

        self.assertEqual(cmds[3]["sprite_type"], "custom_char")
        self.assertEqual(cmds[3]["sprite_id"], 77)
        self.assertEqual(cmds[3]["sprite_file"], "char_custom_4D_Test.png")

        self.assertEqual(cmds[4]["sprite_type"], "none")
        self.assertEqual(cmds[4]["sprite_id"], 0)
        self.assertIsNone(cmds[4]["sprite_file"])

        # Emitter uses explicit facing/pal, and defaults to -1 when both omitted
        self.assertEqual(
            _emit_cmd_gdscript(cmds[0], "\t"),
            ['\tawait EventDirector.set_active_event_gfx("builtin_char", 27, "char_builtin_1B_p2.png", 2)'],
        )
        self.assertEqual(
            _emit_cmd_gdscript(
                {"op": "SET_EVENT_GFX", "opcode": 0x54, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png"},
                "\t",
            ),
            ['\tawait EventDirector.set_active_event_gfx("builtin_char", 27, "char_builtin_1B_p2.png", -1)'],
        )

    def test_sfx_bandlimited_gaussian_upsampling_and_dc_block(self) -> None:
        import json
        import math
        from converter.rom_extractor.audio_extractor import (
            _dc_block_highpass,
            _resample_cubic_bspline,
            export_sfx_wavs,
        )
        from converter.rom_extractor.bgm_synth import HAS_NUMPY, resample_bandlimited

        orig_sr = 6000.0
        target_sr = 44100
        n_in = 600
        freq = 750.0
        sig = [0.7 * math.sin(2.0 * math.pi * freq * i / orig_sr) for i in range(n_in)]
        expected_len = int(round(n_in / (orig_sr / float(target_sr))))

        bsp = _resample_cubic_bspline(sig, orig_sr, target_sr)
        self.assertEqual(len(bsp), expected_len)
        self.assertEqual(bsp, _resample_cubic_bspline(sig, orig_sr, target_sr))

        biased = [0.5 + 0.2 * math.sin(2.0 * math.pi * 440.0 * i / target_sr) for i in range(4410)]
        dc_out = _dc_block_highpass(biased, float(target_sr), cutoff_hz=20.0)
        self.assertLess(abs(sum(dc_out[2000:]) / len(dc_out[2000:])), 0.05)

        if HAS_NUMPY:
            import numpy as np

            up_a = resample_bandlimited(sig, orig_sr, target_sr)
            up_b = resample_bandlimited(sig, orig_sr, target_sr)
            self.assertEqual(len(up_a), expected_len)
            self.assertEqual(up_a, up_b)

            arr = np.asarray(up_a, dtype=np.float64)
            spec = np.abs(np.fft.rfft(arr)) ** 2
            freqs = np.fft.rfftfreq(len(arr), d=1.0 / float(target_sr))
            in_e = float(np.sum(spec[freqs <= orig_sr * 0.5])) + 1e-18
            oob_e = float(np.sum(spec[freqs > orig_sr * 0.5]))
            oob_db = 10.0 * math.log10((oob_e + 1e-24) / in_e)
            self.assertLess(oob_db, -40.0)

        # Verify export_sfx_wavs preserves existing BGM/jingle fields in manifest.json.
        with tempfile.TemporaryDirectory() as tmp:
            audio_dir = Path(tmp)
            manifest_path = audio_dir / "manifest.json"
            manifest_path.write_text(
                json.dumps({
                    "pitch_table_semitones": [0],
                    "bgm_synthesis_status": "synthesized",
                    "sfx_resampler": "legacy",
                    "bgm_tracks": [{"bgm_id": 1, "ogg_file": "bgm/bgm_01.ogg"}],
                    "jingles": [{"jingle_id": 1, "ogg_file": "bgm/jingle_01.ogg"}],
                    "sfx_samples": [],
                }),
                encoding="utf-8",
            )
            exe_buf = bytearray(0x85000)
            vab_info = {
                "programs": {0: {"tones_count": 1, "vol": 127, "pan": 64}},
                "tones_by_prog": {
                    0: [{
                        "tone_idx": 0, "mode": 0, "vol": 127, "pan": 64, "center": 60,
                        "shift": 0, "min": 0, "max": 127, "pbmin": 0, "pbmax": 0,
                        "adsr1": 0, "adsr2": 0, "prog": 0, "vag": 1,
                    }],
                },
            }
            vags = {1: {"samples": sig, "has_loop": False, "loop_start": 0, "loop_end": len(sig)}}
            # SFX 1 entry: prog=0, tone=0, note=60, unk=0, vol=127, min_p=0
            exe_buf[0x84804 : 0x84804 + 6] = bytes([0, 0, 60, 0, 127, 0])
            emitted = export_sfx_wavs(
                bytes(exe_buf),
                b"",
                audio_dir,
                update_manifest=True,
                sfx_vab=vab_info,
                sfx_vags=vags,
            )
            self.assertEqual(len(emitted), 78)
            self.assertEqual(emitted[0]["sfx_id"], 1)
            self.assertEqual(emitted[0]["sample_rate"], 44100)
            self.assertTrue((audio_dir / "sfx" / "sfx_001.wav").is_file())
            updated = json.loads(manifest_path.read_text(encoding="utf-8"))
            self.assertEqual(updated["bgm_tracks"], [{"bgm_id": 1, "ogg_file": "bgm/bgm_01.ogg"}])
            self.assertEqual(updated["jingles"], [{"jingle_id": 1, "ogg_file": "bgm/jingle_01.ogg"}])
            self.assertEqual(updated["sfx_resampler"], "bandlimited_fft_gaussian" if HAS_NUMPY else "cubic_bspline")


if __name__ == "__main__":
    unittest.main()
