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

_init_ai_copy_tree() {
  local src_root="$1"
  local force="$2"
  local dest_root="${3:-.}"
  local rel
  local dest

  while IFS= read -r rel; do
    rel="${rel#./}"
    dest="$dest_root/$rel"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      if [ "$force" = true ]; then
        cp "$src_root/$rel" "$dest" || return 1
      else
        echo "Preserved existing ${dest#./}"
      fi
    else
      cp "$src_root/$rel" "$dest" || return 1
    fi
  done < <(cd "$src_root" && find . -type f | sort)
}

_init_ai_link_bridge() {
  local target="$1"
  local link_path="$2"
  local force="$3"

  mkdir -p "$(dirname "$link_path")"
  if [ -d "$link_path" ] && [ ! -L "$link_path" ]; then
    echo "Warning: $link_path is an existing directory; skipping symlink to avoid overwriting it." >&2
    return 0
  fi
  if [ -L "$link_path" ]; then
    if [ "$(readlink "$link_path")" = "$target" ]; then
      return 0
    fi
    if [ "$force" = false ]; then
      echo "Preserved existing symlink $link_path"
      return 0
    fi
  elif [ -e "$link_path" ] && [ "$force" = false ]; then
    echo "Preserved existing $link_path"
    return 0
  fi
  ln -sfn "$target" "$link_path"
}

_init_ai_list() {
  local kit_dir="$1"
  local dir
  local name
  local desc

  echo "Available stacks (use: init-ai <stack ...>):"
  if [ -d "$kit_dir/stacks" ]; then
    for dir in "$kit_dir"/stacks/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      desc="$(sed -n 's/^description: //p' "$dir/.agents/rules/stack-$name.md" 2>/dev/null | head -n 1)"
      if [ -n "$desc" ]; then
        printf '  %-16s %s\n' "$name" "$desc"
      else
        printf '  %s\n' "$name"
      fi
    done
  fi

  echo ""
  echo "Available optional skills (use: init-ai --skill <name> or --skills a,b):"
  if [ -d "$kit_dir/skills" ]; then
    for dir in "$kit_dir"/skills/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      desc="$(sed -n 's/^description: //p' "$dir/SKILL.md" 2>/dev/null | head -n 1)"
      if [ -n "$desc" ]; then
        printf '  %-16s %s\n' "$name" "$desc"
      else
        printf '  %s\n' "$name"
      fi
    done
  fi
}

init-ai() {
  local kit_dir="${AI_DEV_KIT_DIR:-$_AI_DEV_KIT_DEFAULT_DIR}"
  local local_only=false
  local force=false
  local list_only=false
  local stacks=()
  local skills=()
  local raw_skills
  local rest
  local item

  while [ $# -gt 0 ]; do
    case "$1" in
      -h|--help)
        cat <<'EOF'
Usage: init-ai [--local] [--force] [--skill <name>] [--skills <a,b>] [stack ...]
       init-ai --list

Options:
  --local           Add untracked AI config paths to .git/info/exclude (stealth mode)
  --force           Overwrite existing AI kit files instead of preserving them
  --skill, -s NAME  Install an optional project skill from skills/ (repeatable)
  --skills NAMES    Install comma-separated optional project skills
  --list, -l        List available stacks and optional skills
  -h, --help        Show this help message

Stacks:
  Defaults to "nextjs" when no stacks and no skills are specified.
EOF
        return 0
        ;;
      -l|--list)
        list_only=true
        ;;
      --local)
        local_only=true
        ;;
      --force)
        force=true
        ;;
      -s|--skill|--skills)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          echo "Error: '$1' requires a skill name or comma-separated list." >&2
          return 1
        fi
        raw_skills="$2"
        shift
        rest="$raw_skills"
        while [ -n "$rest" ]; do
          case "$rest" in
            *,*)
              item="${rest%%,*}"
              rest="${rest#*,}"
              ;;
            *)
              item="$rest"
              rest=""
              ;;
          esac
          [ -n "$item" ] && skills+=("$item")
        done
        ;;
      --skill=*|--skills=*)
        raw_skills="${1#*=}"
        if [ -z "$raw_skills" ]; then
          echo "Error: '${1%%=*}=' requires a skill name." >&2
          return 1
        fi
        rest="$raw_skills"
        while [ -n "$rest" ]; do
          case "$rest" in
            *,*)
              item="${rest%%,*}"
              rest="${rest#*,}"
              ;;
            *)
              item="$rest"
              rest=""
              ;;
          esac
          [ -n "$item" ] && skills+=("$item")
        done
        ;;
      -*)
        echo "Error: Unknown option '$1'. Run 'init-ai --help' for usage." >&2
        return 1
        ;;
      *)
        stacks+=("$1")
        ;;
    esac
    shift
  done

  if [ ! -d "$kit_dir/base" ]; then
    echo "Error: ai-dev-kit base directory not found at '$kit_dir/base'." >&2
    echo "Set AI_DEV_KIT_DIR to your ai-dev-kit repository path." >&2
    return 1
  fi

  if [ "$list_only" = true ]; then
    _init_ai_list "$kit_dir"
    return 0
  fi

  if [ ${#stacks[@]} -eq 0 ] && [ ${#skills[@]} -eq 0 ]; then
    stacks=("nextjs")
  fi

  local include_base=false
  if [ ${#stacks[@]} -gt 0 ]; then
    include_base=true
  fi

  local claude_existed=false
  if [ -e CLAUDE.md ] || [ -L CLAUDE.md ]; then
    claude_existed=true
  fi

  # 1. Copy base configuration only when initializing stacks (skip in skills-only mode)
  if [ "$include_base" = true ]; then
    _init_ai_copy_tree "$kit_dir/base" "$force" "." || return 1
  fi

  # 2. Layer requested stacks and append @imports only to newly created CLAUDE.md
  local stack
  local import_line
  for stack in "${stacks[@]}"; do
    if [ -d "$kit_dir/stacks/$stack" ]; then
      _init_ai_copy_tree "$kit_dir/stacks/$stack" "$force" "." || return 1
      import_line="@.agents/rules/stack-$stack.md"
      if [ -f "$kit_dir/stacks/$stack/.agents/rules/stack-$stack.md" ]; then
        if [ "$claude_existed" = true ] && [ "$force" = false ]; then
          if ! grep -qxF "$import_line" CLAUDE.md 2>/dev/null; then
            echo "Note: Preserved existing CLAUDE.md (add $import_line manually if desired)."
          fi
        else
          grep -qxF "$import_line" CLAUDE.md 2>/dev/null || printf '%s\n' "$import_line" >> CLAUDE.md
        fi
      fi
    else
      echo "Warning: Stack '$stack' not found in '$kit_dir/stacks/'" >&2
    fi
  done

  # 3. Install requested optional project skills (skip any existing skill unless --force)
  local skill
  local installed_skills=()
  for skill in "${skills[@]}"; do
    if [ ! -d "$kit_dir/skills/$skill" ]; then
      echo "Warning: Skill '$skill' not found in '$kit_dir/skills/'. Run 'init-ai --list' to see available skills." >&2
      continue
    fi
    if [ "$force" = false ] && { [ -e ".agents/skills/$skill" ] || [ -L ".agents/skills/$skill" ] || [ -e ".claude/skills/$skill" ] || [ -L ".claude/skills/$skill" ]; }; then
      echo "Preserved existing skill '$skill'"
      continue
    fi
    _init_ai_copy_tree "$kit_dir/skills/$skill" "$force" ".agents/skills/$skill" || return 1
    installed_skills+=("$skill")
  done

  # 4. Bridge workflows and optional skills to Claude Code without clobbering existing targets
  if [ "$include_base" = true ]; then
    _init_ai_link_bridge "../.agents/workflows" ".claude/commands" "$force"
  fi
  if [ -d .agents/skills ]; then
    _init_ai_link_bridge "../.agents/skills" ".claude/skills" "$force"
  fi

  # 5. Stealth mode for existing team repos (hides untracked AI files from git status)
  if [ "$local_only" = true ]; then
    local git_dir
    git_dir=$(git rev-parse --git-dir 2>/dev/null || true)
    if [ -n "$git_dir" ]; then
      mkdir -p "$git_dir/info"
      touch "$git_dir/info/exclude"
      local exclude_items=(".agents/" ".claude/")
      if [ "$include_base" = true ]; then
        exclude_items=("AGENTS.md" "CLAUDE.md" "BRAIN.md" "PROJECT-LOGS.md" "ROADMAP.md" ".agents/" ".claude/")
      fi
      for item in "${exclude_items[@]}"; do
        if [ -z "$(git ls-files -- "$item" 2>/dev/null)" ]; then
          grep -qxF "$item" "$git_dir/info/exclude" || printf '%s\n' "$item" >> "$git_dir/info/exclude"
        fi
      done
      echo "Stealth mode enabled: untracked AI files added to $git_dir/info/exclude"
    else
      echo "Warning: --local requested, but current directory is not inside a git repository." >&2
    fi
  fi

  if [ ${#stacks[@]} -gt 0 ] && [ ${#installed_skills[@]} -gt 0 ]; then
    echo "AI Dev Kit initialized with stacks: ${stacks[*]} | skills: ${installed_skills[*]}"
  elif [ ${#stacks[@]} -gt 0 ]; then
    echo "AI Dev Kit initialized with stacks: ${stacks[*]}"
  elif [ ${#installed_skills[@]} -gt 0 ]; then
    echo "AI Dev Kit updated with skills: ${installed_skills[*]}"
  else
    echo "AI Dev Kit initialized."
  fi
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
