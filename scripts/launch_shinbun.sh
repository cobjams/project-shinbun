#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VENV_DIR=".venv"
PYTHON_BIN="$VENV_DIR/bin/python"

confirm() {
    local prompt="$1"
    local reply=""
    read -r -p "$prompt [Y/n] " reply || true
    case "$reply" in
        [nN]|[nN][oO]) return 1 ;;
        *) return 0 ;;
    esac
}

if [ -x "$PYTHON_BIN" ] && "$PYTHON_BIN" -c "import PIL, numpy, converter" >/dev/null 2>&1; then
    :
else
    echo "========================================================"
    echo "  Project Shinbun - First-Time Setup Check"
    echo "========================================================"
    echo ""

    if ! command -v python3 >/dev/null 2>&1; then
        echo "Python 3.8+ was not found. Please install python3 via your package manager."
        exit 1
    fi

    if [ ! -x "$PYTHON_BIN" ]; then
        if confirm "Create local .venv and install dependencies (Pillow, numpy, project-shinbun)?"; then
            python3 -m venv "$VENV_DIR"
        else
            echo "Setup cancelled."
            exit 1
        fi
    elif ! confirm "Install/update missing Python dependencies (Pillow, numpy, project-shinbun)?"; then
        echo "Setup cancelled."
        exit 1
    fi

    "$PYTHON_BIN" -m pip install --upgrade pip >/dev/null 2>&1 || true
    "$PYTHON_BIN" -m pip install -e .

    if ! command -v ffmpeg >/dev/null 2>&1; then
        echo ""
        echo "Optional: ffmpeg not found. Install it later if you want synthesized .ogg BGM (.wav SFX + .mid BGM still work)."
    fi
fi

if ! "$PYTHON_BIN" -c "import tkinter" >/dev/null 2>&1; then
    echo ""
    echo "tkinter is not available in this Python environment."
    echo "Install it via your package manager:"
    echo "  Debian/Ubuntu: sudo apt install python3-tk"
    echo "  Fedora:        sudo dnf install python3-tkinter"
    echo "  Arch:          sudo pacman -S tk"
    exit 1
fi

exec "$PYTHON_BIN" -m converter gui
