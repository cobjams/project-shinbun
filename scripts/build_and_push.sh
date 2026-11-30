#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BRANCH="main"
MESSAGE=""
BUILD_GIT_DIR=""
SKIP_VERIFY=0
DRY_RUN=0
NO_PUSH=0
EXPLICIT_OUT=""
CONVERT_ARGS=()

usage() {
    cat <<'EOF'
Usage:
  ./scripts/build_and_push.sh [wrapper-options] [--] [converter-options]

Transcode a PS1 RPG Maker ROM + .mcr saves into a Godot 4 project, verify
both ./runtime and the generated project with headless Godot, and commit/push
an incremental update to the private build repo (via scripts/push_build.sh).

Wrapper options:
  --branch <name>       Target branch in the build repo (default: main)
  -m, --message <msg>   Commit message for push_build.sh
  --git-dir <path>      External git dir (forwarded to push_build.sh)
  --skip-verify         Skip headless Godot verification
  --dry-run             Build + verify, then run push_build.sh --dry-run
  --no-push             Build + verify only; skip push_build.sh
  -h, --help            Show this help message

Any other options (such as --game, --slot, --out, --rom, --mcr-dir,
--no-bgm-synth, --render-maps, --renderer) are forwarded to `converter convert`.

Examples:
  # Rebuild default game, verify headlessly, and push incremental commit to main
  ./scripts/build_and_push.sh

  # Rebuild a specific game/slot with map PNGs rendered
  ./scripts/build_and_push.sh --game "WARRIOR" --render-maps

  # On your Godot test device, merge updated main into your custom dev branch:
  #   git fetch origin && git checkout dev && git merge origin/main
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --branch)
            [ $# -ge 2 ] || { echo "Error: --branch requires a branch name" >&2; exit 2; }
            BRANCH="$2"
            shift 2
            ;;
        -m|--message)
            [ $# -ge 2 ] || { echo "Error: $1 requires a commit message" >&2; exit 2; }
            MESSAGE="$2"
            shift 2
            ;;
        --git-dir)
            [ $# -ge 2 ] || { echo "Error: --git-dir requires a path" >&2; exit 2; }
            BUILD_GIT_DIR="$2"
            shift 2
            ;;
        --skip-verify)
            SKIP_VERIFY=1
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --no-push)
            NO_PUSH=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --out)
            [ $# -ge 2 ] || { echo "Error: --out requires a directory path" >&2; exit 2; }
            EXPLICIT_OUT="$2"
            CONVERT_ARGS+=("$1" "$2")
            shift 2
            ;;
        --out=*)
            EXPLICIT_OUT="${1#--out=}"
            CONVERT_ARGS+=("$1")
            shift
            ;;
        --)
            shift
            while [ $# -gt 0 ]; do
                if [ "$1" = "--out" ] && [ $# -ge 2 ]; then
                    EXPLICIT_OUT="$2"
                    CONVERT_ARGS+=("$1" "$2")
                    shift 2
                    continue
                elif [[ "$1" == --out=* ]]; then
                    EXPLICIT_OUT="${1#--out=}"
                fi
                CONVERT_ARGS+=("$1")
                shift
            done
            ;;
        *)
            CONVERT_ARGS+=("$1")
            shift
            ;;
    esac
done

if [ -n "${VIRTUAL_ENV:-}" ]; then
    PYTHON_BIN="python3"
elif [ -x "$ROOT_DIR/.venv/bin/python" ]; then
    PYTHON_BIN="$ROOT_DIR/.venv/bin/python"
else
    PYTHON_BIN="python3"
fi

TMP_LOG="$(mktemp)"
GODOT_LOG="$(mktemp)"
cleanup() {
    rm -f "$TMP_LOG" "$GODOT_LOG"
}
trap cleanup EXIT

echo "==> [1/3] Running converter convert..."
(
    cd "$ROOT_DIR"
    "$PYTHON_BIN" -m converter convert ${CONVERT_ARGS[@]+"${CONVERT_ARGS[@]}"}
) 2>&1 | tee "$TMP_LOG"

resolve_abs_dir() {
    local p="$1"
    if [[ "$p" != /* ]]; then
        p="$ROOT_DIR/$p"
    fi
    (cd "$p" && pwd)
}

if [ -n "$EXPLICIT_OUT" ]; then
    if [ ! -d "$EXPLICIT_OUT" ] && [ ! -d "$ROOT_DIR/$EXPLICIT_OUT" ]; then
        echo "Error: explicit --out directory does not exist: $EXPLICIT_OUT" >&2
        exit 1
    fi
    OUT_DIR="$(resolve_abs_dir "$EXPLICIT_OUT")"
else
    PARSED_PROJECT="$(
        grep -E -- '-> .+/project\.godot$' "$TMP_LOG" \
            | tail -n 1 \
            | sed -E 's/^.*-> (.+)\/project\.godot$/\1/' || true
    )"
    if [ -z "$PARSED_PROJECT" ]; then
        echo "Error: could not determine generated project path from converter output." >&2
        exit 1
    fi
    OUT_DIR="$(resolve_abs_dir "$PARSED_PROJECT")"
fi

if [ ! -f "$OUT_DIR/project.godot" ]; then
    echo "Error: expected Godot project not found at $OUT_DIR/project.godot" >&2
    exit 1
fi

echo "==> Generated project: $OUT_DIR"

if [ "$SKIP_VERIFY" -eq 0 ]; then
    if [ -n "${GODOT_BIN:-}" ]; then
        GODOT_CMD="$GODOT_BIN"
    elif command -v godot >/dev/null 2>&1; then
        GODOT_CMD="$(command -v godot)"
    elif [ -x "$ROOT_DIR/bin/godot" ]; then
        GODOT_CMD="$ROOT_DIR/bin/godot"
    else
        echo "Error: Godot binary not found (set GODOT_BIN, install 'godot', or place at ./bin/godot)." >&2
        exit 1
    fi

    verify_godot_project() {
        local dir="$1"
        echo "==> Verifying with headless Godot: $dir"
        if ! "$GODOT_CMD" --headless --path "$dir" --quit 2>&1 | tee "$GODOT_LOG"; then
            echo "Error: headless Godot verification failed (non-zero exit) for $dir" >&2
            exit 1
        fi
        if grep -Eq '(SCRIPT ERROR:|Parse Error:)' "$GODOT_LOG"; then
            echo "Error: headless Godot reported script/parse errors for $dir" >&2
            exit 1
        fi
    }

    echo "==> [2/3] Verifying ./runtime and generated project..."
    verify_godot_project "$ROOT_DIR/runtime"
    verify_godot_project "$OUT_DIR"
else
    echo "==> [2/3] Skipping headless Godot verification (--skip-verify)"
fi

if [ "$NO_PUSH" -eq 1 ]; then
    echo "==> [3/3] Skipping push (--no-push)"
    exit 0
fi

PUSH_ARGS=(--branch "$BRANCH")
if [ -n "$MESSAGE" ]; then
    PUSH_ARGS+=(-m "$MESSAGE")
fi
if [ -n "$BUILD_GIT_DIR" ]; then
    PUSH_ARGS+=(--git-dir "$BUILD_GIT_DIR")
fi
if [ "$DRY_RUN" -eq 1 ]; then
    PUSH_ARGS+=(--dry-run)
fi
PUSH_ARGS+=("$OUT_DIR")

echo "==> [3/3] Pushing incremental build via scripts/push_build.sh..."
"$ROOT_DIR/scripts/push_build.sh" ${PUSH_ARGS[@]+"${PUSH_ARGS[@]}"}
