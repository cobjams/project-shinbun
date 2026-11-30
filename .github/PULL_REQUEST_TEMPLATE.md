## Summary

<!-- Describe what this PR changes and why. -->

## Verification Checklist

- [ ] Ran `python3 -m unittest discover -s tests/unit -v` (all unit tests pass, including no single-game hardcodes)
- [ ] Ran `godot --headless --path ./runtime --quit` (no parser, type, or scene-loading errors)
- [ ] If converter/runtime behavior changed and local ROM + `.mcr` inputs are present, ran `python3 -m unittest discover -s tests -v` and `godot --headless --path build/<game_title> --quit`
- [ ] Updated `converter/SPEC.md`, `converter/unhandled_opcodes_audit.md`, or `docs/` if formats, opcodes, or user-facing options changed
- [ ] Confirmed no copyrighted ROMs, BIOSes, `.mcr` saves, or extracted RTP assets are included in the diff
