#!/usr/bin/env bash
# One-time global setup for Antigravity/Gemini and Claude Code.
# Usage:
#   ./scripts/setup-global.sh           # Link global/skills and global/CLAUDE.md when destinations are free
#   ./scripts/setup-global.sh --merge   # Link individual skills into existing dirs and @import global/CLAUDE.md

set -euo pipefail

MERGE=false
for arg in "$@"; do
  case "$arg" in
    --merge)
      MERGE=true
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./scripts/setup-global.sh [--merge]

Options:
  --merge    Preserve existing ~/.agents/skills, ~/.claude/skills, and ~/.claude/CLAUDE.md;
             symlinks each skill individually and adds an @import to ~/.claude/CLAUDE.md.
  -h, --help Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$arg'. Run './scripts/setup-global.sh --help'." >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_DIR="${AI_DEV_KIT_DIR:-$(cd -P "$SCRIPT_DIR/.." && pwd)}"

if [ ! -d "$KIT_DIR/global" ]; then
  echo "Error: '$KIT_DIR/global' not found. Set AI_DEV_KIT_DIR to your ai-dev-kit path." >&2
  exit 1
fi

mkdir -p "$HOME/.agents" "$HOME/.claude"

link_skills_dir() {
  local src="$1"
  local dest="$2"
  local skill
  local name
  local target

  if [ -L "$dest" ]; then
    if [ "$(readlink "$dest")" = "$src" ]; then
      echo "Already linked $dest -> $src"
      return 0
    fi
    if [ "$MERGE" = false ]; then
      echo "Skipped '$dest': symlink already exists ($(readlink "$dest"))." >&2
      return 1
    fi
  elif [ -d "$dest" ]; then
    if [ -z "$(ls -A "$dest")" ]; then
      rmdir "$dest"
    elif [ "$MERGE" = true ]; then
      for skill in "$src"/*; do
        [ -d "$skill" ] || continue
        name="$(basename "$skill")"
        target="$dest/$name"
        if [ -e "$target" ] && [ ! -L "$target" ]; then
          echo "Preserved existing skill directory: $target"
        elif [ -L "$target" ] && [ "$(readlink "$target")" != "$skill" ]; then
          echo "Preserved existing skill symlink: $target -> $(readlink "$target")"
        else
          ln -sfn "$skill" "$target"
          echo "Linked skill $target -> $skill"
        fi
      done
      return 0
    else
      echo "Skipped '$dest': non-empty directory already exists. Re-run with --merge to link individual skills." >&2
      return 1
    fi
  elif [ -e "$dest" ]; then
    echo "Skipped '$dest': file already exists." >&2
    return 1
  fi

  ln -s "$src" "$dest"
  echo "Linked $dest -> $src"
}

link_claude_md() {
  local src="$1"
  local dest="$2"
  local import_line="@$src"

  if [ -L "$dest" ]; then
    if [ "$(readlink "$dest")" = "$src" ]; then
      echo "Already linked $dest -> $src"
      return 0
    fi
    echo "Skipped '$dest': symlink already exists ($(readlink "$dest"))." >&2
    return 1
  elif [ -f "$dest" ]; then
    if [ "$MERGE" = true ]; then
      if grep -qxF "$import_line" "$dest" 2>/dev/null; then
        echo "Already imported in $dest: $import_line"
      else
        printf '\n%s\n' "$import_line" >> "$dest"
        echo "Appended $import_line to $dest"
      fi
      return 0
    else
      echo "Skipped '$dest': regular file already exists. Re-run with --merge to append an @import." >&2
      return 1
    fi
  elif [ -e "$dest" ]; then
    echo "Skipped '$dest': non-regular entry already exists." >&2
    return 1
  fi

  ln -s "$src" "$dest"
  echo "Linked $dest -> $src"
}

status=0
link_skills_dir "$KIT_DIR/global/skills" "$HOME/.agents/skills" || status=1
link_skills_dir "$KIT_DIR/global/skills" "$HOME/.claude/skills" || status=1
link_claude_md "$KIT_DIR/global/CLAUDE.md" "$HOME/.claude/CLAUDE.md" || status=1

cat <<EOF

To enable the 'init-ai' command in your shell, add this to ~/.zshrc or ~/.bashrc:

  source "$KIT_DIR/scripts/init-ai.sh"
EOF

exit "$status"
