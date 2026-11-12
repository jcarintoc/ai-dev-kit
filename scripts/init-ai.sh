#!/usr/bin/env bash
# Dual-agent project initializer for Antigravity/Gemini and Claude Code.
# Usage:
#   source /path/to/ai-dev-kit/scripts/init-ai.sh
#   init-ai [--local] [stack ...]
# Or run directly:
#   /path/to/ai-dev-kit/scripts/init-ai.sh [--local] [stack ...]

if [ -n "${BASH_SOURCE[0]:-}" ]; then
  _ai_src="${BASH_SOURCE[0]}"
elif [ -n "${ZSH_VERSION:-}" ]; then
  eval '_ai_src="${(%):-%x}"'
else
  _ai_src="$0"
fi

while [ -L "$_ai_src" ]; do
  _ai_dir="$(cd -P "$(dirname "$_ai_src")" && pwd)"
  _ai_src="$(readlink "$_ai_src")"
  case "$_ai_src" in
    /*) ;;
    *) _ai_src="$_ai_dir/$_ai_src" ;;
  esac
done

_AI_DEV_KIT_DEFAULT_DIR="$(cd -P "$(dirname "$_ai_src")/.." && pwd)"
unset _ai_src _ai_dir

init-ai() {
  local kit_dir="${AI_DEV_KIT_DIR:-$_AI_DEV_KIT_DEFAULT_DIR}"
  local local_only=false
  local stacks=()

  for arg in "$@"; do
    case "$arg" in
      -h|--help)
        cat <<'EOF'
Usage: init-ai [--local] [stack ...]

Options:
  --local    Add AI config paths to .git/info/exclude (stealth mode for team repos)
  -h, --help Show this help message

Stacks:
  Defaults to "nextjs" when omitted. Available stacks live in $AI_DEV_KIT_DIR/stacks/.
EOF
        return 0
        ;;
      --local)
        local_only=true
        ;;
      -*)
        echo "Error: Unknown option '$arg'. Run 'init-ai --help' for usage." >&2
        return 1
        ;;
      *)
        stacks+=("$arg")
        ;;
    esac
  done

  if [ ! -d "$kit_dir/base" ]; then
    echo "Error: ai-dev-kit base directory not found at '$kit_dir/base'." >&2
    echo "Set AI_DEV_KIT_DIR to your ai-dev-kit repository path." >&2
    return 1
  fi

  if [ ${#stacks[@]} -eq 0 ]; then
    stacks=("nextjs")
  fi

  # 1. Copy base configuration
  cp -R "$kit_dir/base/." . || return 1

  # 2. Layer requested stacks and append @imports to CLAUDE.md (idempotently)
  local stack
  local import_line
  for stack in "${stacks[@]}"; do
    if [ -d "$kit_dir/stacks/$stack" ]; then
      cp -R "$kit_dir/stacks/$stack/." . || return 1
      import_line="@.agents/rules/stack-$stack.md"
      if [ -f "$kit_dir/stacks/$stack/.agents/rules/stack-$stack.md" ]; then
        grep -qxF "$import_line" CLAUDE.md 2>/dev/null || printf '%s\n' "$import_line" >> CLAUDE.md
      fi
    else
      echo "Warning: Stack '$stack' not found in '$kit_dir/stacks/'" >&2
    fi
  done

  # 3. Bridge workflows to Claude Code slash commands
  mkdir -p .claude
  if [ -d .claude/commands ] && [ ! -L .claude/commands ]; then
    echo "Warning: .claude/commands is an existing directory; skipping symlink to avoid overwriting it." >&2
  else
    ln -sfn ../.agents/workflows .claude/commands
  fi

  # 4. Stealth mode for existing team repos (hides files from git status)
  if [ "$local_only" = true ]; then
    local git_dir
    git_dir=$(git rev-parse --git-dir 2>/dev/null || true)
    if [ -n "$git_dir" ]; then
      mkdir -p "$git_dir/info"
      touch "$git_dir/info/exclude"
      local item
      for item in "AGENTS.md" "CLAUDE.md" ".agents/" ".claude/"; do
        grep -qxF "$item" "$git_dir/info/exclude" || printf '%s\n' "$item" >> "$git_dir/info/exclude"
      done
      echo "Stealth mode enabled: AI files added to $git_dir/info/exclude"
    else
      echo "Warning: --local requested, but current directory is not inside a git repository." >&2
    fi
  fi

  echo "AI Dev Kit initialized with stacks: ${stacks[*]}"
}

# Execute directly if invoked as a script rather than sourced (supports bash & zsh)
if [ -n "${BASH_SOURCE[0]:-}" ]; then
  if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    init-ai "$@"
  fi
elif [ -n "${ZSH_EVAL_CONTEXT:-}" ]; then
  case "$ZSH_EVAL_CONTEXT" in
    *:file*) ;;
    *) init-ai "$@" ;;
  esac
fi
