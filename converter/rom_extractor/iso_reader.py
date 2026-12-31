"""Pure-Python CD-ROM (2352-byte Mode 2 / 2048-byte ISO) reader and disc validator."""

from __future__ import annotations

import hashlib
import re
import struct
from dataclasses import dataclass
from pathlib import Path
from typing import Any, BinaryIO, Dict, List, Optional, Tuple

from converter.binary_structs import (
    CD_DATA_SECTOR_SIZE,
    CD_MODE2_FORM1_HEADER,
    CD_RAW_SECTOR_SIZE,
    ISO_PVD_ROOT_LEN,
    ISO_PVD_ROOT_OFFSET,
)

CD_SYNC_MAGIC = b"\x00\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\x00"
ISO_PVD_MAGIC = b"\x01CD001\x01"

SUPPORTED_ROMS: Dict[str, Dict[str, str]] = {
    "SLUS_006.40": {
        "title": "RPG Maker (USA)",
        "rpg3_exe_sha256": "c362a00cd5f51e9a9790188adf1e39e1fdec5621bb48de68402d7066db1d42b4",
    }
}

REQUIRED_DISC_PATHS = ("/SYSTEM.CNF", "/RPG3/RPG3.EXE", "/RPG3/COMDATA.BIN", "/RPG3/SOUND0.BIN")


class UnsupportedRomError(ValueError):
    """Raised when the provided disc image is not a supported RPG Maker PS1 release."""


@dataclass(frozen=True)
class IsoEntry:
    path: str
    lba: int
    size: int
    flags: int
    is_dir: bool


def _parse_boot_serial(system_cnf: str) -> str:
    m = re.search(r"BOOT\s*=\s*cdrom:\\*([A-Z0-9_.-]+)", system_cnf, flags=re.IGNORECASE)
    if not m:
        return ""
    serial = m.group(1).split(";")[0].strip().upper()
    return serial


def validate_rom_disc(reader: "DiscImageReader") -> Dict[str, Any]:
    """Verify the disc image is a supported RPG Maker PS1 release before reading tables."""
    _, entries = reader.walk_iso9660()
    entries_by_path: Dict[str, IsoEntry] = {e.path.upper(): e for e in entries}

    missing = [p for p in REQUIRED_DISC_PATHS if p not in entries_by_path]
    if missing:
        raise UnsupportedRomError(
            f"Unsupported disc image '{reader.path.name}': missing required RPG Maker files {missing}."
        )

    sys_cnf = reader.read_file(entries_by_path["/SYSTEM.CNF"]).decode("ascii", "replace")
    serial = _parse_boot_serial(sys_cnf)
    if serial not in SUPPORTED_ROMS:
        supported = ", ".join(f"{k} ({v['title']})" for k, v in sorted(SUPPORTED_ROMS.items()))
        raise UnsupportedRomError(
            f"Unsupported PlayStation serial '{serial or 'UNKNOWN'}' in {reader.path.name}. "
            f"Currently supported releases: {supported}."
        )

    rom_meta = SUPPORTED_ROMS[serial]
    exe_bytes = reader.read_file(entries_by_path["/RPG3/RPG3.EXE"])
    exe_sha256 = hashlib.sha256(exe_bytes).hexdigest()
    exe_hash_matched = exe_sha256 == rom_meta["rpg3_exe_sha256"]

    return {
        "serial": serial,
        "title": rom_meta["title"],
        "exe_sha256": exe_sha256,
        "exe_hash_matched": exe_hash_matched,
        "entries_by_path": entries_by_path,
    }


class DiscImageReader:
    """Reader supporting raw 2352-byte Mode 2 CD images and cooked 2048-byte ISOs."""

    def __init__(self, path: Path) -> None:
        self.path = path
        if path.suffix.lower() == ".7z":
            raise ValueError(
                "Compressed .7z archives are not supported directly. "
                "Extract the .bin/.cue or .iso disc image into input/rom/ first."
            )
        self.file_size = path.stat().st_size
        self._fp: Optional[BinaryIO] = None
        self.sector_size, self.data_offset, self.disc_format = self._detect_format()
        self.total_sectors = self.file_size // self.sector_size

    def __enter__(self) -> "DiscImageReader":
        self._fp = self.path.open("rb")
        return self

    def __exit__(self, exc_type: Any, exc_val: Any, exc_tb: Any) -> None:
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

    def read_file_slice(self, entry: IsoEntry, offset: int, size: int) -> bytes:
        if offset < 0:
            raise ValueError(f"Slice offset must be non-negative: {offset}")
        if size <= 0 or offset >= entry.size:
            return b""
        clamped_size = min(size, entry.size - offset)
        start_sec = offset // CD_DATA_SECTOR_SIZE
        end_sec = (offset + clamped_size - 1) // CD_DATA_SECTOR_SIZE
        count = (end_sec - start_sec) + 1
        data = self.read_sectors(entry.lba + start_sec, count)
        local_off = offset - start_sec * CD_DATA_SECTOR_SIZE
        return data[local_off : local_off + clamped_size]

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
