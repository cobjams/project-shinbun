# User Input Directory

Place your own legal PlayStation 1 **RPG Maker (USA)** (`SLUS-00640`) disc image and memory card saves in the subdirectories below before running `shinbun`.

For full setup instructions and troubleshooting, see the [README](../README.md) and [User Guide](../docs/USER_GUIDE.md).

## Directory Layout

- `input/rom/` — Place your unpacked PS1 RPG Maker disc image (`.bin` + `.cue` or `.iso`) here.
  - Compressed archives (`.7z`, `.zip`, `.rar`) must be extracted locally first.
  - Only `RPG Maker (USA)` (`SLUS_006.40`) is currently supported.
- `input/memory_cards/` — Place your `.mcr` PlayStation memory card image files here (cards containing `RMSYS*` system saves, `RMSCE*` scenario saves, and optional `BASLUS-00640C_*` / `M_*` / `B_*` / `P_*` Anime Maker asset saves).
  - Project Shinbun scans all `.mcr` files in this folder together and pairs matching saves and custom art across cards automatically.
  - To check what was detected (including recoverable deleted slots), run `shinbun list-saves --include-deleted`.

## Git & Copyright Notice

Everything placed inside `input/rom/` and `input/memory_cards/` (except `.gitkeep`) is ignored by `.gitignore` so copyrighted ROM dumps and personal save data are never committed to version control. Your input files are read-only during conversion and are never modified.
