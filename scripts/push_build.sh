#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_GIT_DIR="${SHINBUN_BUILD_GIT_DIR:-$ROOT_DIR/.shinbun-build.git}"

INIT_URL=""
BRANCH="main"
MESSAGE=""
SNAPSHOT=0
DRY_RUN=0
BUILD_DIR_ARG=""

usage() {
    cat <<'EOF'
Usage:
  ./scripts/push_build.sh --init <remote-url> [options] [<build_dir>]
  ./scripts/push_build.sh [options] <build_dir>

Push a generated Godot project directory (e.g., build/W_A_R_R_I_O_R) to a
separate remote repository using an external --git-dir, without creating any
nested .git folders inside the workspace or touching the public repo.

Options:
  --init <remote-url>   Initialize the external git dir (or update origin)
  --branch <name>       Target branch in the build repo (default: main)
  -m, --message <msg>   Commit message
  --snapshot            Create a parentless commit and force-push (no history)
  --dry-run             Stage files and show summary without committing/pushing
  --git-dir <path>      External git dir (default: ./.shinbun-build.git or
                        $SHINBUN_BUILD_GIT_DIR)
  -h, --help            Show this help message
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --init)
            [ $# -ge 2 ] || { echo "Error: --init requires a remote URL" >&2; exit 2; }
            INIT_URL="$2"
            shift 2
            ;;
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
        --snapshot)
            SNAPSHOT=1
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --git-dir)
            [ $# -ge 2 ] || { echo "Error: --git-dir requires a path" >&2; exit 2; }
            BUILD_GIT_DIR="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [ -n "$BUILD_DIR_ARG" ]; then
                echo "Error: unexpected extra argument: $1" >&2
                usage >&2
                exit 2
            fi
            BUILD_DIR_ARG="$1"
            shift
            ;;
    esac
done

ensure_exclude() {
    mkdir -p "$BUILD_GIT_DIR/info"
    cat >"$BUILD_GIT_DIR/info/exclude" <<'EOF'
.godot/
*.import
.DS_Store
EOF
}

ensure_identity() {
    local key val
    for key in user.name user.email; do
        if ! git --git-dir="$BUILD_GIT_DIR" config --get "$key" >/dev/null 2>&1; then
            val="$(git -C "$ROOT_DIR" config --get "$key" 2>/dev/null || true)"
            if [ -n "$val" ]; then
                git --git-dir="$BUILD_GIT_DIR" config "$key" "$val"
            else
                echo "Error: git '$key' is not configured in $BUILD_GIT_DIR or $ROOT_DIR." >&2
                exit 1
            fi
        fi
    done
}

if [ -n "$INIT_URL" ]; then
    if [ ! -d "$BUILD_GIT_DIR" ]; then
        echo "==> Initializing bare build repo at $BUILD_GIT_DIR..."
        git init --bare "$BUILD_GIT_DIR" >/dev/null
        git --git-dir="$BUILD_GIT_DIR" symbolic-ref HEAD "refs/heads/$BRANCH"
    fi

    if git --git-dir="$BUILD_GIT_DIR" remote get-url origin >/dev/null 2>&1; then
        git --git-dir="$BUILD_GIT_DIR" remote set-url origin "$INIT_URL"
    else
        git --git-dir="$BUILD_GIT_DIR" remote add origin "$INIT_URL"
    fi

    ensure_exclude
    ensure_identity

    echo "==> Fetching origin ($INIT_URL)..."
    git --git-dir="$BUILD_GIT_DIR" fetch origin >/dev/null 2>&1 || true

    if git --git-dir="$BUILD_GIT_DIR" rev-parse --verify --quiet "refs/remotes/origin/$BRANCH" >/dev/null && \
       ! git --git-dir="$BUILD_GIT_DIR" rev-parse --verify --quiet "refs/heads/$BRANCH" >/dev/null; then
        git --git-dir="$BUILD_GIT_DIR" branch "$BRANCH" "refs/remotes/origin/$BRANCH" >/dev/null
    fi

    echo "✓ Build git dir ready: $BUILD_GIT_DIR -> $INIT_URL"
    if [ -z "$BUILD_DIR_ARG" ]; then
        exit 0
    fi
fi

if [ -z "$BUILD_DIR_ARG" ]; then
    echo "Error: <build_dir> is required unless --init is used alone." >&2
    usage >&2
    exit 2
fi

if [ ! -d "$BUILD_GIT_DIR" ] || ! git --git-dir="$BUILD_GIT_DIR" remote get-url origin >/dev/null 2>&1; then
    echo "Error: build git dir '$BUILD_GIT_DIR' is not initialized with an 'origin' remote." >&2
    echo "Run: ./scripts/push_build.sh --init <remote-url>" >&2
    exit 1
fi

if [ ! -d "$BUILD_DIR_ARG" ]; then
    echo "Error: build directory does not exist: $BUILD_DIR_ARG" >&2
    exit 1
fi

TARGET_DIR="$(cd "$BUILD_DIR_ARG" && pwd)"
if [ ! -f "$TARGET_DIR/project.godot" ]; then
    echo "Warning: $TARGET_DIR/project.godot not found; continuing anyway." >&2
fi

ensure_exclude
ensure_identity

if [ -z "$MESSAGE" ]; then
    SHINBUN_SHA="$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo "unknown")"
    MESSAGE="Build snapshot: $(basename "$TARGET_DIR") (shinbun $SHINBUN_SHA)"
fi

# Point HEAD to the target branch without touching the worktree.
git --git-dir="$BUILD_GIT_DIR" symbolic-ref HEAD "refs/heads/$BRANCH"
if git --git-dir="$BUILD_GIT_DIR" rev-parse --verify --quiet "refs/heads/$BRANCH" >/dev/null; then
    git --git-dir="$BUILD_GIT_DIR" --work-tree="$TARGET_DIR" -c core.bare=false read-tree --reset "refs/heads/$BRANCH"
else
    rm -f "$BUILD_GIT_DIR/index"
fi

git --git-dir="$BUILD_GIT_DIR" --work-tree="$TARGET_DIR" -c core.bare=false add -A

if [ "$DRY_RUN" -eq 1 ]; then
    FILE_COUNT="$(git --git-dir="$BUILD_GIT_DIR" ls-files | wc -l | tr -d ' ')"
    echo "==> Dry run for $TARGET_DIR (branch: $BRANCH, git-dir: $BUILD_GIT_DIR)"
    echo "Staged files: $FILE_COUNT"
    git --git-dir="$BUILD_GIT_DIR" --work-tree="$TARGET_DIR" -c core.bare=false status --short | head -n 40
    exit 0
fi

if [ "$SNAPSHOT" -eq 1 ]; then
    TREE="$(git --git-dir="$BUILD_GIT_DIR" write-tree)"
    COMMIT="$(git --git-dir="$BUILD_GIT_DIR" commit-tree "$TREE" -m "$MESSAGE")"
    git --git-dir="$BUILD_GIT_DIR" update-ref "refs/heads/$BRANCH" "$COMMIT"
    git --git-dir="$BUILD_GIT_DIR" push --force -u origin "$BRANCH"
    echo "✓ Snapshot force-pushed to origin/$BRANCH ($COMMIT)"
    exit 0
fi

BRANCH_EXISTS=0
if git --git-dir="$BUILD_GIT_DIR" rev-parse --verify --quiet "refs/heads/$BRANCH" >/dev/null; then
    BRANCH_EXISTS=1
fi

if [ "$BRANCH_EXISTS" -eq 1 ] && git --git-dir="$BUILD_GIT_DIR" --work-tree="$TARGET_DIR" -c core.bare=false diff --cached --quiet; then
    echo "No file changes in $TARGET_DIR compared to $BRANCH."
    LOCAL_SHA="$(git --git-dir="$BUILD_GIT_DIR" rev-parse "refs/heads/$BRANCH")"
    REMOTE_SHA="$(git --git-dir="$BUILD_GIT_DIR" rev-parse --verify --quiet "refs/remotes/origin/$BRANCH" 2>/dev/null || true)"
    if [ "$LOCAL_SHA" != "$REMOTE_SHA" ]; then
        git --git-dir="$BUILD_GIT_DIR" push -u origin "$BRANCH"
    else
        echo "✓ Already up to date with origin/$BRANCH ($LOCAL_SHA)"
    fi
    exit 0
fi

git --git-dir="$BUILD_GIT_DIR" --work-tree="$TARGET_DIR" -c core.bare=false commit -m "$MESSAGE"
git --git-dir="$BUILD_GIT_DIR" push -u origin "$BRANCH"
echo "✓ Pushed $TARGET_DIR to origin/$BRANCH"
