---
name: sync-and-push-build
description: >-
  Sync runtime addon updates into a generated Godot build directory, verify
  headlessly with Godot and unittest, and safely commit/push both the main
  repository and the external shinbun-build repository. Use this skill when
  syncing changes to build/, verifying builds, or pushing to origin main and
  shinbun-build.
---

# Sync, Verify & Push Build Runbook

## 1. Syncing Runtime Changes (Safe / Preserves Audio)

For changes under `runtime/addons/shinbun_runtime/`, use [sync_runtime.py](./scripts/sync_runtime.py) (auto-detects the single build directory under `build/`):

```bash
python3 .agents/skills/sync-and-push-build/scripts/sync_runtime.py --dry-run
python3 .agents/skills/sync-and-push-build/scripts/sync_runtime.py
```

> **Warning:** Do **not** run `converter convert --no-bgm-synth` directly against an existing build directory that already has synthesized `audio/bgm/*.ogg` files — it overwrites `audio/manifest.json` with `"ogg_file": null`. For converter-side database/map changes, either:
> - Run a targeted re-export of only the changed files (preserving `audio/bgm/*.ogg` and `audio/manifest.json`), or
> - Run a full rebuild with `./scripts/build_and_push.sh --no-push` (slow; re-synthesizes all BGM tracks).

## 2. Verification

Run both headless Godot checks and the `unittest` suite (note: `pytest` is not installed):

```bash
godot --headless --path ./runtime --quit
godot --headless --path ./build/<game_dir> --quit
python3 -m unittest \
  tests/unit/test_no_hardcoded_game.py \
  tests/unit/test_binary_parsers.py \
  tests/unit/test_playtest_debug_mode.py \
  tests/unit/test_runtime_upgrades.py
```

## 3. Commit & Push Both Repositories

Only commit/push when requested by the user.

1. **Main repository (`origin main`):**
   - Check `git status --short` and stage **only** your intended files (never stage untracked `attachments/` or scratch files).
   - Commit and `git push origin main`.
2. **Build repository (`shinbun-build` via `.shinbun-build.git`):**
   - Inspect pending build changes first:
     ```bash
     git --git-dir=.shinbun-build.git --work-tree=build/<game_dir> status --short
     ```
   - Confirm only expected files are modified, then commit and push with [push_build.sh](../../../scripts/push_build.sh):
     ```bash
     ./scripts/push_build.sh -m "Sync build: <summary>" build/<game_dir>
     ```
3. Re-check `git status --short` on both repos before reporting commit hashes.
