# User Input Directory

Place your own legal PlayStation 1 **RPG Maker (USA)** (`SLUS-00640`) disc image and memory card saves in the subdirectories below before running the transcoder.

## Directory Layout

- `input/rom/` — Place your unpacked PS1 RPG Maker disc image (`.bin` + `.cue` or `.iso`) here.
  - Compressed archives (`.7z`, `.zip`, `.rar`) must be extracted locally first.
  - Only `RPG Maker (USA)` (`SLUS_006.40`) is currently supported.
- `input/memory_cards/` — Place your `.mcr` PlayStation memory card image files here (e.g., cards containing `RMSYS*` system saves, `RMSCE*` scenario saves, and optional `BASLUS-00640C_*` / `M_*` / `B_*` / `P_*` Anime Maker asset saves).

## Git & Copyright Notice

Everything placed inside `input/rom/` and `input/memory_cards/` (except `.gitkeep`) is ignored by `.gitignore` so copyrighted ROM dumps and personal save data are never committed to version control.
