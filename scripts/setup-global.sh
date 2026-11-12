#!/usr/bin/env bash
# One-time global setup for Antigravity/Gemini and Claude Code.
# Safely links global/skills and global/CLAUDE.md into ~/.agents and ~/.claude.

set -euo pipefail

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_DIR="${AI_DEV_KIT_DIR:-$(cd -P "$SCRIPT_DIR/.." && pwd)}"

if [ ! -d "$KIT_DIR/global" ]; then
  echo "Error: '$KIT_DIR/global' not found. Set AI_DEV_KIT_DIR to your ai-dev-kit path." >&2
  exit 1
fi

mkdir -p "$HOME/.agents" "$HOME/.claude"

link_safely() {
  local src="$1"
  local dest="$2"

  if [ -L "$dest" ]; then
    rm "$dest"
  elif [ -d "$dest" ]; then
    if [ -z "$(ls -A "$dest")" ]; then
      rmdir "$dest"
    else
      echo "Skipped '$dest': non-empty directory already exists. Back up or remove it manually." >&2
      return 1
    fi
  elif [ -e "$dest" ]; then
    echo "Skipped '$dest': regular file already exists. Back up or remove it manually." >&2
    return 1
  fi

  ln -s "$src" "$dest"
  echo "Linked $dest -> $src"
}

status=0
link_safely "$KIT_DIR/global/skills" "$HOME/.agents/skills" || status=1
link_safely "$KIT_DIR/global/skills" "$HOME/.claude/skills" || status=1
link_safely "$KIT_DIR/global/CLAUDE.md" "$HOME/.claude/CLAUDE.md" || status=1

cat <<EOF

To enable the 'init-ai' command in your shell, add this to ~/.zshrc or ~/.bashrc:

  source "$KIT_DIR/scripts/init-ai.sh"
EOF

exit "$status"
