"""Pure-Python CD-ROM (2352-byte Mode 2 / 2048-byte ISO) and 7z archive reader."""

from __future__ import annotations

import lzma
import struct
import zlib
from dataclasses import dataclass
from pathlib import Path
from typing import BinaryIO, List, Optional, Tuple

from converter.binary_structs import (
    CD_DATA_SECTOR_SIZE,
    CD_MODE2_FORM1_HEADER,
    CD_RAW_SECTOR_SIZE,
    ISO_PVD_ROOT_LEN,
    ISO_PVD_ROOT_OFFSET,
)

CD_SYNC_MAGIC = b"\x00\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\x00"
ISO_PVD_MAGIC = b"\x01CD001\x01"


@dataclass(frozen=True)
class IsoEntry:
    path: str
    lba: int
    size: int
    flags: int
    is_dir: bool


def _read_7z_uint64(buf: bytes, pos: int) -> Tuple[int, int]:
    first = buf[pos]
    pos += 1
    mask = 0x80
    val = 0
    for i in range(8):
        if (first & mask) == 0:
            val |= (first & (mask - 1)) << (8 * i)
            return val, pos
        val |= buf[pos] << (8 * i)
        pos += 1
        mask >>= 1
    return val, pos


def extract_7z_lzma1(archive_path: Path, out_dir: Path) -> List[Path]:
    """Extract a standard LZMA1 solid .7z archive using Python stdlib `lzma`."""
    out_dir.mkdir(parents=True, exist_ok=True)
    with archive_path.open("rb") as f:
        sig, _, _, _, next_off, next_sz, next_crc = struct.unpack("<6sBBIQQI", f.read(32))
        if sig != b"7z\xbc\xaf\x27\x1c":
            raise ValueError(f"Not a valid 7z archive: {archive_path}")
        f.seek(32 + next_off)
        nh = f.read(next_sz)
        if zlib.crc32(nh) != next_crc:
            raise ValueError(f"7z NextHeader CRC mismatch in {archive_path}")

        if nh[0] == 0x17:  # EncodedHeader
            pos = 1
            assert nh[pos] == 0x06
            pos += 1
            hdr_pack_pos, pos = _read_7z_uint64(nh, pos)
            _, pos = _read_7z_uint64(nh, pos)
            assert nh[pos] == 0x09
            pos += 1
            hdr_pack_sz, pos = _read_7z_uint64(nh, pos)
            assert nh[pos] == 0x00 and nh[pos + 1] == 0x07 and nh[pos + 2] == 0x0B
            pos += 3
            _, pos = _read_7z_uint64(nh, pos)
            pos += 1  # external
            _, pos = _read_7z_uint64(nh, pos)
            coder_flags = nh[pos]
            pos += 1
            codec_id_len = coder_flags & 0x0F
            pos += codec_id_len
            props_sz, pos = _read_7z_uint64(nh, pos)
            hdr_props = nh[pos : pos + props_sz]
            pos += props_sz
            assert nh[pos] == 0x0C
            pos += 1
            hdr_unpack_sz, pos = _read_7z_uint64(nh, pos)
            f.seek(32 + hdr_pack_pos)
            comp_hdr = f.read(hdr_pack_sz)
            filt = lzma._decode_filter_properties(lzma.FILTER_LZMA1, hdr_props)
            hdr = lzma.LZMADecompressor(lzma.FORMAT_RAW, filters=[filt]).decompress(
                comp_hdr, max_length=hdr_unpack_sz
            )
        else:
            hdr = nh

        assert hdr[0] == 0x01 and hdr[1] == 0x04
        pos = 2
        assert hdr[pos] == 0x06
        pos += 1
        data_pack_pos, pos = _read_7z_uint64(hdr, pos)
        _, pos = _read_7z_uint64(hdr, pos)
        assert hdr[pos] == 0x09
        pos += 1
        data_pack_sz, pos = _read_7z_uint64(hdr, pos)
        assert hdr[pos] == 0x00 and hdr[pos + 1] == 0x07 and hdr[pos + 2] == 0x0B
        pos += 3
        _, pos = _read_7z_uint64(hdr, pos)
        pos += 1
        _, pos = _read_7z_uint64(hdr, pos)
        coder_flags = hdr[pos]
        pos += 1
        codec_id_len = coder_flags & 0x0F
        pos += codec_id_len
        props_sz, pos = _read_7z_uint64(hdr, pos)
        data_props = hdr[pos : pos + props_sz]
        pos += props_sz
        assert hdr[pos] == 0x0C
        pos += 1
        total_unpack_sz, pos = _read_7z_uint64(hdr, pos)
        assert hdr[pos] == 0x00 and hdr[pos + 1] == 0x08 and hdr[pos + 2] == 0x0D
        pos += 3
        num_streams, pos = _read_7z_uint64(hdr, pos)
        assert hdr[pos] == 0x09
        pos += 1
        stream_sizes: List[int] = []
        running = 0
        for _ in range(num_streams - 1):
            sz, pos = _read_7z_uint64(hdr, pos)
            stream_sizes.append(sz)
            running += sz
        stream_sizes.append(total_unpack_sz - running)
        assert hdr[pos] == 0x0A
        pos += 2  # skip all_defined byte
        crcs = [struct.unpack_from("<I", hdr, pos + 4 * i)[0] for i in range(num_streams)]
        pos += 4 * num_streams + 2  # skip End SubStreamsInfo + End MainStreamsInfo
        assert hdr[pos] == 0x05
        pos += 1
        num_files, pos = _read_7z_uint64(hdr, pos)
        names: List[str] = []
        while pos < len(hdr):
            prop_type = hdr[pos]
            pos += 1
            if prop_type == 0x00:
                break
            prop_sz, pos = _read_7z_uint64(hdr, pos)
            prop_data = hdr[pos : pos + prop_sz]
            pos += prop_sz
            if prop_type == 0x11:
                raw_names = prop_data[1:].decode("utf-16le")
                names = [n for n in raw_names.split("\x00") if n]

        if len(names) != num_files or num_files != num_streams:
            raise ValueError("Unsupported 7z file table layout")

        data_filt = lzma._decode_filter_properties(lzma.FILTER_LZMA1, data_props)
        decomp = lzma.LZMADecompressor(lzma.FORMAT_RAW, filters=[data_filt])
        extracted: List[Path] = []
        chunk_size = 1024 * 1024
        f.seek(32 + data_pack_pos)
        rem_comp = data_pack_sz
        cur_idx = 0
        cur_rem = stream_sizes[0]
        cur_crc = 0
        out_path = out_dir / Path(names[0]).name
        cur_out = out_path.open("wb")
        while cur_idx < num_streams:
            if rem_comp > 0 and decomp.needs_input:
                buf = f.read(min(chunk_size, rem_comp))
                rem_comp -= len(buf)
            else:
                buf = b""
            dec = decomp.decompress(buf, max_length=chunk_size)
            if not dec and rem_comp == 0:
                break
            off = 0
            while off < len(dec) and cur_idx < num_streams:
                take = min(len(dec) - off, cur_rem)
                piece = dec[off : off + take]
                cur_out.write(piece)
                cur_crc = zlib.crc32(piece, cur_crc)
                cur_rem -= take
                off += take
                if cur_rem == 0:
                    cur_out.close()
                    if cur_crc != crcs[cur_idx]:
                        raise ValueError(
                            f"CRC32 mismatch extracting {names[cur_idx]}: {cur_crc:#x} != {crcs[cur_idx]:#x}"
                        )
                    extracted.append(out_path)
                    cur_idx += 1
                    if cur_idx < num_streams:
                        cur_rem = stream_sizes[cur_idx]
                        cur_crc = 0
                        out_path = out_dir / Path(names[cur_idx]).name
                        cur_out = out_path.open("wb")
        return extracted


class DiscImageReader:
    """Reader supporting raw 2352-byte Mode 2 CD images and cooked 2048-byte ISOs."""

    def __init__(self, path: Path) -> None:
        self.path = path
        self.file_size = path.stat().st_size
        self._fp: Optional[BinaryIO] = None
        self.sector_size, self.data_offset, self.disc_format = self._detect_format()
        self.total_sectors = self.file_size // self.sector_size

    def __enter__(self) -> "DiscImageReader":
        self._fp = self.path.open("rb")
        return self

    def __exit__(self, exc_type, exc_val, exc_tb) -> None:
        if self._fp is not None:
            self._fp.close()
            self._fp = None

    def _detect_format(self) -> Tuple[int, int, str]:
        with self.path.open("rb") as f:
            head = f.read(24)
            if head[:12] == CD_SYNC_MAGIC:
                hdr = CD_MODE2_FORM1_HEADER.parse(head, 0)
                mode = hdr["mode"]
                f.seek(16 * CD_RAW_SECTOR_SIZE + 24)
                if f.read(7) == ISO_PVD_MAGIC:
                    return CD_RAW_SECTOR_SIZE, 24, f"Raw 2352-byte CD-ROM (Mode {mode} / Form 1)"
                f.seek(16 * CD_RAW_SECTOR_SIZE + 16)
                if f.read(7) == ISO_PVD_MAGIC:
                    return CD_RAW_SECTOR_SIZE, 16, f"Raw 2352-byte CD-ROM (Mode {mode})"
            f.seek(16 * CD_DATA_SECTOR_SIZE)
            if f.read(7) == ISO_PVD_MAGIC:
                return CD_DATA_SECTOR_SIZE, 0, "Cooked 2048-byte ISO-9660"
        raise ValueError(f"Unrecognized CD/ISO format (PVD not found at LBA 16): {self.path}")

    def read_sectors(self, lba: int, count: int = 1) -> bytes:
        assert self._fp is not None
        out = bytearray()
        for i in range(count):
            self._fp.seek((lba + i) * self.sector_size + self.data_offset)
            out += self._fp.read(CD_DATA_SECTOR_SIZE)
        return bytes(out)

    def read_raw_sector_meta(self, lba: int) -> Tuple[int, int]:
        """Return (mode, subheader_form_byte) for raw 2352-byte sectors."""
        assert self._fp is not None
        if self.sector_size != CD_RAW_SECTOR_SIZE:
            return (1, 0)
        self._fp.seek(lba * CD_RAW_SECTOR_SIZE)
        hdr = CD_MODE2_FORM1_HEADER.parse(self._fp.read(24), 0)
        return (hdr["mode"], hdr["subhdr_a"][2])

    def read_file(self, entry: IsoEntry) -> bytes:
        if entry.size == 0:
            return b""
        sectors = (entry.size + CD_DATA_SECTOR_SIZE - 1) // CD_DATA_SECTOR_SIZE
        return self.read_sectors(entry.lba, sectors)[: entry.size]

    def walk_iso9660(self) -> Tuple[str, List[IsoEntry]]:
        pvd = self.read_sectors(16, 1)
        if pvd[:7] != ISO_PVD_MAGIC:
            raise ValueError("Invalid ISO-9660 Primary Volume Descriptor at LBA 16")
        vol_id = pvd[40:72].decode("ascii", "replace").strip()
        root_rec = pvd[ISO_PVD_ROOT_OFFSET : ISO_PVD_ROOT_OFFSET + ISO_PVD_ROOT_LEN]
        root_lba = struct.unpack_from("<I", root_rec, 2)[0]
        root_size = struct.unpack_from("<I", root_rec, 10)[0]
        entries: List[IsoEntry] = []
        self._walk_dir(root_lba, root_size, "", entries)
        return vol_id, entries

    def _walk_dir(self, lba: int, size: int, path: str, out: List[IsoEntry]) -> None:
        n_sec = (size + CD_DATA_SECTOR_SIZE - 1) // CD_DATA_SECTOR_SIZE
        data = self.read_sectors(lba, n_sec)
        off = 0
        while off < size:
            rec_len = data[off]
            if rec_len == 0:
                off = ((off // CD_DATA_SECTOR_SIZE) + 1) * CD_DATA_SECTOR_SIZE
                continue
            rec = data[off : off + rec_len]
            off += rec_len
            elba = struct.unpack_from("<I", rec, 2)[0]
            esize = struct.unpack_from("<I", rec, 10)[0]
            flags = rec[25]
            name_len = rec[32]
            raw_name = rec[33 : 33 + name_len]
            if raw_name in (b"\x00", b"\x01"):
                continue
            clean_name = raw_name.decode("ascii", "replace").split(";")[0]
            full_path = f"{path}/{clean_name}"
            is_dir = bool(flags & 2)
            out.append(IsoEntry(path=full_path, lba=elba, size=esize, flags=flags, is_dir=is_dir))
            if is_dir:
                self._walk_dir(elba, esize, full_path, out)
