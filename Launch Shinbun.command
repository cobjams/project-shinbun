#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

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
        echo "Python 3.8+ was not found."
        if command -v brew >/dev/null 2>&1 && confirm "Install Python 3 via Homebrew?"; then
            brew install python
        else
            echo "Please install Python 3.8+ from https://www.python.org/downloads/"
            read -r -p "Press Enter to close..." _ || true
            exit 1
        fi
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
        echo "Optional: FFmpeg not found (.wav SFX + .mid BGM still work)."
        if command -v brew >/dev/null 2>&1 && confirm "Install FFmpeg via Homebrew for .ogg music synthesis?"; then
            brew install ffmpeg || true
        fi
    fi
fi

if ! "$PYTHON_BIN" -c "import tkinter" >/dev/null 2>&1; then
    echo ""
    echo "tkinter is not available in this Python installation."
    if command -v brew >/dev/null 2>&1; then
        echo "Run: brew install python-tk"
    else
        echo "Install Python with Tcl/Tk support from https://www.python.org/downloads/"
    fi
    read -r -p "Press Enter to close..." _ || true
    exit 1
fi

exec "$PYTHON_BIN" -m converter gui
