#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKIP_FFMPEG=0

for arg in "$@"; do
    case "$arg" in
        --skip-ffmpeg)
            SKIP_FFMPEG=1
            ;;
        -h|--help)
            cat <<'EOF'
Usage: ./scripts/install.sh [--skip-ffmpeg]

Sets up Python dependencies (Pillow, numpy, and the `shinbun` CLI) inside a
virtual environment (or active $VIRTUAL_ENV) and installs ffmpeg if missing.
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 2
            ;;
    esac
done

echo "==> Project Shinbun setup ($ROOT_DIR)"

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 not found. Please install Python 3.8+ first." >&2
    exit 1
fi

run_priv() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        echo "Warning: need root privileges to run: $*" >&2
        return 1
    fi
}

if [ "$SKIP_FFMPEG" -eq 0 ]; then
    if command -v ffmpeg >/dev/null 2>&1; then
        echo "✓ ffmpeg found: $(ffmpeg -version | head -n 1)"
    else
        echo "==> Installing ffmpeg for PS1 VAB/SEQ -> .ogg BGM synthesis..."
        if command -v brew >/dev/null 2>&1; then
            brew install ffmpeg
        elif command -v apt-get >/dev/null 2>&1; then
            run_priv apt-get update && run_priv apt-get install -y ffmpeg
        elif command -v dnf >/dev/null 2>&1; then
            run_priv dnf install -y ffmpeg
        elif command -v pacman >/dev/null 2>&1; then
            run_priv pacman -Sy --noconfirm ffmpeg
        else
            echo "Warning: No supported package manager found for automatic ffmpeg install." >&2
            echo "Install ffmpeg manually so BGM .ogg synthesis is enabled." >&2
        fi
    fi
fi

USED_LOCAL_VENV=0
if [ -n "${VIRTUAL_ENV:-}" ]; then
    PYTHON_BIN="python3"
    echo "==> Using active virtual environment: $VIRTUAL_ENV"
else
    VENV_DIR="$ROOT_DIR/.venv"
    if [ ! -d "$VENV_DIR" ]; then
        echo "==> Creating virtual environment at $VENV_DIR..."
        python3 -m venv "$VENV_DIR"
    fi
    PYTHON_BIN="$VENV_DIR/bin/python"
    USED_LOCAL_VENV=1
fi

echo "==> Installing Python package & dependencies (Pillow, numpy)..."
"$PYTHON_BIN" -m pip install --upgrade pip >/dev/null 2>&1 || true
"$PYTHON_BIN" -m pip install -e "$ROOT_DIR"

echo "==> Verifying environment..."
"$PYTHON_BIN" -c '
import PIL, numpy
from converter.rom_extractor.bgm_synth import can_synthesize_bgm
ok, reason = can_synthesize_bgm()
print(f"✓ Pillow {PIL.__version__}")
print(f"✓ NumPy {numpy.__version__}")
if ok:
    print("✓ BGM .ogg synthesis ready (numpy + ffmpeg)")
else:
    print(f"! BGM .ogg synthesis disabled ({reason}); .wav SFX + .mid BGM still work")
'

echo ""
if [ "$USED_LOCAL_VENV" -eq 1 ]; then
    echo "Setup complete! Activate the environment before running shinbun:"
    echo "  source .venv/bin/activate"
    echo "  shinbun list-saves"
else
    echo "Setup complete! Run: shinbun list-saves"
fi
