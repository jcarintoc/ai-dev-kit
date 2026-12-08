#!/usr/bin/env bash
# Dual-agent project initializer for Antigravity/Gemini and Claude Code.
# Usage:
#   source /path/to/ai-dev-kit/scripts/init-ai.sh
#   init-ai [options] [stack ...]
#   init-ai status | update | list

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

# When sourced into an interactive shell, define a thin dispatcher so future
# edits to scripts/init-ai.sh take effect without re-sourcing ~/.zshrc.
_ai_is_sourced=false
if [ -n "${BASH_SOURCE[0]:-}" ]; then
  [ "${BASH_SOURCE[0]}" != "$0" ] && _ai_is_sourced=true
elif [ -n "${ZSH_EVAL_CONTEXT:-}" ]; then
  case "$ZSH_EVAL_CONTEXT" in
    *:file*) _ai_is_sourced=true ;;
  esac
fi

if [ "$_ai_is_sourced" = true ]; then
  unset _ai_is_sourced
  init-ai() {
    "${AI_DEV_KIT_DIR:-$_AI_DEV_KIT_DEFAULT_DIR}/scripts/init-ai.sh" "$@"
  }
  return 0
fi
unset _ai_is_sourced

_init_ai_copy_tree() {
  local src_root="$1"
  local force="$2"
  local dest_root="${3:-.}"
  local skip_pattern="${4:-}"
  local rel
  local dest

  while IFS= read -r rel; do
    rel="${rel#./}"
    if [ -n "$skip_pattern" ]; then
      case "$rel" in
        BRAIN.md|PROJECT-LOGS.md|ROADMAP.md)
          continue
          ;;
      esac
    fi
    dest="$dest_root/$rel"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      if [ "$force" = true ]; then
        cp -p "$src_root/$rel" "$dest" || return 1
      else
        echo "Preserved existing ${dest#./}"
      fi
    else
      cp -p "$src_root/$rel" "$dest" || return 1
    fi
  done < <(cd "$src_root" && find . -type f | sort)
}

_init_ai_link_items_into_dir() {
  local src_dir="$1"
  local dest_dir="$2"
  local rel_prefix="$3"
  local force="$4"
  local entry
  local name
  local dest_item

  [ -d "$src_dir" ] || return 0
  for entry in "$src_dir"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    dest_item="$dest_dir/$name"
    if [ -L "$dest_item" ]; then
      if [ "$(readlink "$dest_item")" = "$rel_prefix/$name" ]; then
        continue
      fi
      if [ "$force" = false ]; then
        echo "Preserved existing symlink $dest_item"
        continue
      fi
    elif [ -e "$dest_item" ]; then
      if [ "$force" = false ]; then
        echo "Preserved existing $dest_item"
        continue
      fi
      rm -rf "$dest_item"
    fi
    ln -sfn "$rel_prefix/$name" "$dest_item"
  done
}

_init_ai_link_bridge() {
  local target="$1"
  local link_path="$2"
  local src_dir="$3"
  local force="$4"

  mkdir -p "$(dirname "$link_path")"
  if [ -d "$link_path" ] && [ ! -L "$link_path" ]; then
    _init_ai_link_items_into_dir "$src_dir" "$link_path" "../$target" "$force"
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
  elif [ -e "$link_path" ]; then
    if [ "$force" = false ]; then
      echo "Preserved existing $link_path"
      return 0
    fi
  fi
  ln -sfn "$target" "$link_path"
}

_init_ai_print_entry() {
  local name="$1"
  local desc="$2"

  desc="${desc#\"}"
  desc="${desc%\"}"
  desc="${desc#\'}"
  desc="${desc%\'}"

  if [ "${#desc}" -gt 105 ]; then
    desc="$(printf '%s' "$desc" | awk '{
      if (length($0) > 105) {
        s = substr($0, 1, 102)
        sub(/[^ ]*$/, "", s)
        sub(/[ ,;:.]+$/, "", s)
        print s "..."
      } else {
        print $0
      }
    }')"
  fi

  if [ -t 1 ]; then
    printf '  \033[1;36m%s\033[0m\n' "- $name"
  else
    printf '  - %s\n' "$name"
  fi
  if [ -n "$desc" ]; then
    printf '    %s\n' "$desc"
  fi
}

_init_ai_list() {
  local kit_dir="$1"
  local dir
  local name
  local desc

  echo "Stacks (init-ai <stack ...>):"
  if [ -d "$kit_dir/stacks" ]; then
    for dir in "$kit_dir"/stacks/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      desc="$(sed -n 's/^description: //p' "$dir/.agents/rules/stack-$name.md" 2>/dev/null | head -n 1)"
      _init_ai_print_entry "$name" "$desc"
    done
  fi

  echo ""
  echo "Optional Rules (init-ai -r <name ...>):"
  if [ -d "$kit_dir/rules" ]; then
    for dir in "$kit_dir"/rules/*.md; do
      [ -f "$dir" ] || continue
      name="$(basename "$dir" .md)"
      desc="$(sed -n 's/^description: //p' "$dir" 2>/dev/null | head -n 1)"
      _init_ai_print_entry "$name" "$desc"
    done
  fi

  echo ""
  echo "Skill Packs (init-ai -s <pack>):"
  _init_ai_print_entry "expo" "Core Expo app pack (overview, project-structure, router, native-ui, ui, design-system, data-fetching, animation, dev-client)"
  _init_ai_print_entry "eas" "All EAS skills (app-stores, hosting, observe, simulator, update, update-insights, workflows)"
  _init_ai_print_entry "expo-all" "All Expo + EAS skills (expo-* and eas-*)"

  echo ""
  echo "Optional Skills (init-ai -s <name ...>):"
  if [ -d "$kit_dir/skills" ]; then
    for dir in "$kit_dir"/skills/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      desc="$(sed -n 's/^description: //p' "$dir/SKILL.md" 2>/dev/null | head -n 1)"
      _init_ai_print_entry "$name" "$desc"
    done
  fi
}

_init_ai_has_item() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [ "$item" = "$needle" ] && return 0
  done
  return 1
}

_init_ai_detect() {
  local kit_dir="$1"
  _DETECTED_STACKS=()
  _DETECTED_RULES=()
  _DETECTED_SKILLS=()

  if [ -f tsconfig.json ] || { [ -f package.json ] && grep -q '"typescript"' package.json 2>/dev/null; }; then
    [ -f "$kit_dir/rules/typescript-strict.md" ] && _DETECTED_RULES+=("typescript-strict")
  fi

  if [ -f package.json ]; then
    if grep -q '"next"' package.json 2>/dev/null || [ -f next.config.js ] || [ -f next.config.mjs ] || [ -f next.config.ts ]; then
      [ -d "$kit_dir/stacks/nextjs" ] && _DETECTED_STACKS+=("nextjs")
    elif grep -q '"react"' package.json 2>/dev/null && { grep -q '"vite"' package.json 2>/dev/null || [ -f vite.config.ts ] || [ -f vite.config.js ] || [ -f vite.config.mts ] || [ -f vite.config.mjs ]; }; then
      [ -d "$kit_dir/stacks/react-vite" ] && _DETECTED_STACKS+=("react-vite")
    fi
    if grep -q '"express"' package.json 2>/dev/null; then
      [ -d "$kit_dir/stacks/express" ] && _DETECTED_STACKS+=("express")
    fi
    if grep -q '"react"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/component-architecture.md" ] && _DETECTED_RULES+=("component-architecture")
    fi
    if grep -qE '"(@supabase/|supabase)' package.json 2>/dev/null || [ -d supabase ]; then
      [ -d "$kit_dir/skills/supabase" ] && _DETECTED_SKILLS+=("supabase")
      [ -f "$kit_dir/rules/supabase-rls.md" ] && _DETECTED_RULES+=("supabase-rls")
    fi
    if grep -q '"zod"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/zod-validation.md" ] && _DETECTED_RULES+=("zod-validation")
      [ -d "$kit_dir/skills/zod-validation" ] && _DETECTED_SKILLS+=("zod-validation")
    fi
    if grep -q '"react-hook-form"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/react-hook-form.md" ] && _DETECTED_RULES+=("react-hook-form")
    fi
    if grep -q '"vitest"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/vitest.md" ] && _DETECTED_RULES+=("vitest")
    fi
    if grep -q '"@testing-library/react"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/react-testing-library.md" ] && _DETECTED_RULES+=("react-testing-library")
    fi
    if grep -qE '"(@prisma/client|prisma)"' package.json 2>/dev/null || [ -f prisma/schema.prisma ]; then
      [ -d "$kit_dir/skills/prisma" ] && _DETECTED_SKILLS+=("prisma")
    fi
    if grep -q '"stripe"' package.json 2>/dev/null; then
      [ -d "$kit_dir/skills/stripe" ] && _DETECTED_SKILLS+=("stripe")
    fi
    if grep -q '"@tanstack/react-query"' package.json 2>/dev/null; then
      [ -d "$kit_dir/skills/tanstack-query" ] && _DETECTED_SKILLS+=("tanstack-query")
    fi
    if grep -qE '"(electron|electron-vite|@electron-forge/cli)"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/electron-renderer.md" ] && _DETECTED_RULES+=("electron-renderer")
      [ -f "$kit_dir/rules/electron-ipc-security.md" ] && _DETECTED_RULES+=("electron-ipc-security")
      [ -d "$kit_dir/skills/electron-ipc-bridge" ] && _DETECTED_SKILLS+=("electron-ipc-bridge")
      [ -d "$kit_dir/skills/electron-packaging-hardening" ] && _DETECTED_SKILLS+=("electron-packaging-hardening")
    fi
  fi

  if [ -f src-tauri/tauri.conf.json ] || [ -f src-tauri/Cargo.toml ] || { [ -f package.json ] && grep -q '"@tauri-apps/' package.json 2>/dev/null; }; then
    [ -f "$kit_dir/rules/tauri-frontend.md" ] && _DETECTED_RULES+=("tauri-frontend")
    [ -f "$kit_dir/rules/tauri-rust-security.md" ] && _DETECTED_RULES+=("tauri-rust-security")
    [ -d "$kit_dir/skills/tauri-ipc-command" ] && _DETECTED_SKILLS+=("tauri-ipc-command")
    [ -d "$kit_dir/skills/tauri-capabilities-release" ] && _DETECTED_SKILLS+=("tauri-capabilities-release")
  fi

  if [ -f drizzle.config.ts ] || [ -f drizzle.config.js ] || [ -f drizzle.config.mjs ] || { [ -f package.json ] && grep -qE '"(drizzle-orm|drizzle-kit)"' package.json 2>/dev/null; }; then
    [ -f "$kit_dir/rules/drizzle-orm.md" ] && _DETECTED_RULES+=("drizzle-orm")
    [ -d "$kit_dir/skills/drizzle-orm" ] && _DETECTED_SKILLS+=("drizzle-orm")
  fi

  if { [ -f package.json ] && grep -q '"expo"' package.json 2>/dev/null; } || { [ -f app.json ] && grep -q '"expo"' app.json 2>/dev/null; }; then
    [ -d "$kit_dir/stacks/expo" ] && _DETECTED_STACKS+=("expo")
    [ -d "$kit_dir/skills/expo-overview" ] && _DETECTED_SKILLS+=("expo")
    if [ -f eas.json ] && [ -d "$kit_dir/skills/eas-app-stores" ]; then
      _DETECTED_SKILLS+=("eas")
    fi
  fi

  if [ -f pyproject.toml ] || [ -f requirements.txt ]; then
    if grep -qi 'fastapi' pyproject.toml requirements.txt 2>/dev/null; then
      [ -d "$kit_dir/stacks/fastapi" ] && _DETECTED_STACKS+=("fastapi")
    fi
    if grep -qi 'stripe' pyproject.toml requirements.txt 2>/dev/null; then
      if [ -d "$kit_dir/skills/stripe" ] && ! _init_ai_has_item "stripe" "${_DETECTED_SKILLS[@]}"; then
        _DETECTED_SKILLS+=("stripe")
      fi
    fi
  fi
}

_init_ai_update_file() {
  local src="$1"
  local dest="$2"
  local label="$3"

  [ -f "$src" ] || return 0
  if [ ! -e "$dest" ]; then
    return 0
  fi
  if cmp -s "$src" "$dest"; then
    echo "Up to date: $label"
  else
    cp -p "$src" "$dest" || return 1
    echo "Updated: $label"
  fi
}

_init_ai_update() {
  local kit_dir="$1"
  local dir
  local name
  local file
  local rel

  echo "Updating kit-managed files (project docs AGENTS.md, CLAUDE.md, BRAIN.md, PROJECT-LOGS.md, ROADMAP.md are untouched)..."

  for rel in \
    ".agents/rules/git-conventions.md" \
    ".agents/rules/vibe-guardrails.md" \
    ".agents/rules/modular-files.md" \
    ".agents/rules/security-baseline.md" \
    ".agents/rules/ui-copy.md" \
    ".agents/rules/ui-states.md" \
    ".agents/workflows/bootstrap-docs.md" \
    ".agents/workflows/feature-plan.md"; do
    _init_ai_update_file "$kit_dir/base/$rel" "./$rel" "$rel" || return 1
  done

  if [ -d "$kit_dir/rules" ]; then
    for file in "$kit_dir"/rules/*.md; do
      [ -f "$file" ] || continue
      name="$(basename "$file")"
      rel=".agents/rules/$name"
      _init_ai_update_file "$file" "./$rel" "$rel" || return 1
    done
  fi

  if [ -d "$kit_dir/stacks" ]; then
    for dir in "$kit_dir"/stacks/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      rel=".agents/rules/stack-$name.md"
      _init_ai_update_file "$dir/$rel" "./$rel" "$rel" || return 1
    done
  fi

  if [ -d ".agents/skills" ] && [ -d "$kit_dir/skills" ]; then
    for dir in ".agents/skills"/*/; do
      [ -d "$dir" ] || continue
      name="$(basename "$dir")"
      if [ -d "$kit_dir/skills/$name" ]; then
        while IFS= read -r file; do
          file="${file#./}"
          mkdir -p ".agents/skills/$name/$(dirname "$file")"
          if [ -e ".agents/skills/$name/$file" ]; then
            _init_ai_update_file "$kit_dir/skills/$name/$file" ".agents/skills/$name/$file" ".agents/skills/$name/$file" || return 1
          else
            cp -p "$kit_dir/skills/$name/$file" ".agents/skills/$name/$file" || return 1
            echo "Added: .agents/skills/$name/$file"
          fi
        done < <(cd "$kit_dir/skills/$name" && find . -type f | sort)
      fi
    done
  fi
}

_init_ai_status() {
  local f
  local found=0
  local git_dir

  echo "AI Dev Kit Status ($(pwd)):"
  echo ""
  echo "Project docs:"
  for f in "AGENTS.md" "CLAUDE.md" "BRAIN.md" "PROJECT-LOGS.md" "ROADMAP.md"; do
    if [ -e "$f" ]; then
      echo "  [present] $f"
    else
      echo "  [missing] $f"
    fi
  done

  echo ""
  echo "Rules (.agents/rules/):"
  found=0
  for f in .agents/rules/*.md; do
    [ -e "$f" ] || continue
    echo "  - $(basename "$f")"
    found=1
  done
  [ "$found" -eq 0 ] && echo "  (none)"

  echo ""
  echo "Workflows (.agents/workflows/):"
  found=0
  for f in .agents/workflows/*.md; do
    [ -e "$f" ] || continue
    echo "  - $(basename "$f")"
    found=1
  done
  [ "$found" -eq 0 ] && echo "  (none)"

  echo ""
  echo "Project skills (.agents/skills/):"
  found=0
  for f in .agents/skills/*/; do
    [ -d "$f" ] || continue
    echo "  - $(basename "$f")"
    found=1
  done
  [ "$found" -eq 0 ] && echo "  (none)"

  echo ""
  echo "Claude Code bridges:"
  for f in ".claude/commands" ".claude/skills"; do
    if [ -L "$f" ]; then
      echo "  [symlink] $f -> $(readlink "$f")"
    elif [ -d "$f" ]; then
      echo "  [dir]     $f (per-item links supported)"
    else
      echo "  [missing] $f"
    fi
  done

  git_dir=$(git rev-parse --git-dir 2>/dev/null || true)
  if [ -n "$git_dir" ]; then
    echo ""
    if [ -f "$git_dir/info/exclude" ] && grep -qxF ".agents/" "$git_dir/info/exclude" 2>/dev/null; then
      echo "Git stealth mode: active ($git_dir/info/exclude)"
    else
      echo "Git stealth mode: inactive"
    fi
  fi
}

_init_ai_strip_knowledge_path() {
  local target_file="$1"
  local tmp_file
  [ -f "$target_file" ] || return 0
  tmp_file="$(mktemp "${TMPDIR:-/tmp}/init-ai-agents.XXXXXX")" || return 1
  awk '
    /^## Knowledge Path$/ { skip=1; next }
    skip && /^## / { skip=0 }
    !skip { print }
  ' "$target_file" > "$tmp_file" && mv "$tmp_file" "$target_file"
}

_init_ai_parse_csv_list() {
  local raw="$1"
  local rest="$raw"
  local item

  _PARSED_ITEMS=()
  _EXPECT_MORE_ITEMS=false
  case "$raw" in
    *,) _EXPECT_MORE_ITEMS=true ;;
  esac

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
    [ -n "$item" ] && _PARSED_ITEMS+=("$item")
  done
}

_init_ai_is_skill_token() {
  local kit_dir="$1"
  local token="$2"
  case "$token" in
    expo|eas|expo-all) return 0 ;;
  esac
  [ -d "$kit_dir/skills/$token" ]
}

_init_ai_expand_skills() {
  local kit_dir="$1"
  local expanded=()
  local token
  local member
  local dir

  for token in "${skills[@]}"; do
    case "$token" in
      expo)
        for member in \
          expo-overview \
          expo-project-structure \
          expo-router \
          expo-native-ui \
          expo-ui \
          expo-design-system \
          expo-data-fetching \
          expo-animation \
          expo-dev-client; do
          if [ -d "$kit_dir/skills/$member" ]; then
            _init_ai_has_item "$member" "${expanded[@]}" || expanded+=("$member")
          fi
        done
        ;;
      eas)
        for dir in "$kit_dir"/skills/eas-*/; do
          [ -d "$dir" ] || continue
          member="$(basename "$dir")"
          _init_ai_has_item "$member" "${expanded[@]}" || expanded+=("$member")
        done
        ;;
      expo-all)
        for dir in "$kit_dir"/skills/expo-*/ "$kit_dir"/skills/eas-*/; do
          [ -d "$dir" ] || continue
          member="$(basename "$dir")"
          _init_ai_has_item "$member" "${expanded[@]}" || expanded+=("$member")
        done
        ;;
      *)
        _init_ai_has_item "$token" "${expanded[@]}" || expanded+=("$token")
        ;;
    esac
  done

  skills=("${expanded[@]}")
}

_init_ai_main() {
  local kit_dir="${AI_DEV_KIT_DIR:-$_AI_DEV_KIT_DEFAULT_DIR}"
  local local_only=false
  local force=false
  local force_base=false
  local no_memory=false
  local auto_detect=false
  local mode="init"
  local stacks=()
  local rules=()
  local skills=()
  local _PARSED_ITEMS=()
  local _EXPECT_MORE_ITEMS=false
  local list_context=""
  local item

  if [ $# -gt 0 ]; then
    case "$1" in
      list|status|update)
        mode="$1"
        shift
        ;;
    esac
  fi

  while [ $# -gt 0 ]; do
    if [ "$_EXPECT_MORE_ITEMS" = true ]; then
      case "$1" in
        -*)
          echo "Error: Trailing comma in --$list_context requires another name before '$1'." >&2
          return 1
          ;;
      esac
      _init_ai_parse_csv_list "$1"
      if [ "$list_context" = "rules" ]; then
        rules+=("${_PARSED_ITEMS[@]}")
      else
        skills+=("${_PARSED_ITEMS[@]}")
      fi
      shift
      continue
    fi

    case "$1" in
      -h|--help)
        cat <<'EOF'
Usage: init-ai [--base] [--local] [--no-memory] [--auto] [--force] [-r|--rule <name>] [--rules <a,b>] [-s|--skill <name>] [--skills <a,b>] [stack ...]
       init-ai list | --list
       init-ai status | --status
       init-ai update

Commands:
  list, --list      List available stacks, optional rules, and optional skills
  status, --status  Show installed docs, rules, workflows, skills, and Claude bridges
  update            Update kit-managed rules, workflows, and skills without touching project docs

Options:
  --base            Include base docs, rules, and workflows even when only passing -r / -s
  --local           Add untracked AI config paths to .git/info/exclude (stealth mode)
  --no-memory       Skip creating BRAIN.md, PROJECT-LOGS.md, and ROADMAP.md
  --auto            Auto-detect stacks, optional rules, and optional skills from project manifests
  --force           Overwrite existing AI kit files instead of preserving them
  --rule, -r NAME   Install an optional rule from rules/ into .agents/rules/ (repeatable)
  --rules NAMES     Install comma-separated optional rules
  --skill, -s NAME  Install an optional project skill from skills/ (repeatable)
  --skills NAMES    Install comma-separated optional project skills
  -h, --help        Show this help message

Stacks:
  Defaults to "nextjs" when no stacks, no rules, no skills, and no --auto are specified.
EOF
        return 0
        ;;
      -l|--list)
        mode="list"
        list_context=""
        ;;
      --status)
        mode="status"
        list_context=""
        ;;
      --base)
        force_base=true
        list_context=""
        ;;
      --local)
        local_only=true
        list_context=""
        ;;
      --no-memory)
        no_memory=true
        list_context=""
        ;;
      --auto)
        auto_detect=true
        list_context=""
        ;;
      --force)
        force=true
        list_context=""
        ;;
      -r|--rule|--rules)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          echo "Error: '$1' requires a rule name or comma-separated list." >&2
          return 1
        fi
        shift
        _init_ai_parse_csv_list "$1"
        rules+=("${_PARSED_ITEMS[@]}")
        list_context="rules"
        ;;
      --rule=*|--rules=*)
        if [ -z "${1#*=}" ]; then
          echo "Error: '${1%%=*}=' requires a rule name." >&2
          return 1
        fi
        _init_ai_parse_csv_list "${1#*=}"
        rules+=("${_PARSED_ITEMS[@]}")
        list_context="rules"
        ;;
      -s|--skill|--skills)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          echo "Error: '$1' requires a skill name or comma-separated list." >&2
          return 1
        fi
        shift
        _init_ai_parse_csv_list "$1"
        skills+=("${_PARSED_ITEMS[@]}")
        list_context="skills"
        ;;
      --skill=*|--skills=*)
        if [ -z "${1#*=}" ]; then
          echo "Error: '${1%%=*}=' requires a skill name." >&2
          return 1
        fi
        _init_ai_parse_csv_list "${1#*=}"
        skills+=("${_PARSED_ITEMS[@]}")
        list_context="skills"
        ;;
      -*)
        echo "Error: Unknown option '$1'. Run 'init-ai --help' for usage." >&2
        return 1
        ;;
      *)
        if [ "$list_context" = "skills" ] && _init_ai_is_skill_token "$kit_dir" "$1"; then
          skills+=("$1")
        elif [ "$list_context" = "rules" ] && [ ! -d "$kit_dir/stacks/$1" ] && [ -f "$kit_dir/rules/${1%.md}.md" ]; then
          rules+=("${1%.md}")
        else
          list_context=""
          stacks+=("$1")
        fi
        ;;
    esac
    shift
  done

  if [ "$_EXPECT_MORE_ITEMS" = true ]; then
    echo "Error: Trailing comma in --$list_context requires another name." >&2
    return 1
  fi

  if [ ! -d "$kit_dir/base" ]; then
    echo "Error: ai-dev-kit base directory not found at '$kit_dir/base'." >&2
    echo "Set AI_DEV_KIT_DIR to your ai-dev-kit repository path." >&2
    return 1
  fi

  case "$mode" in
    list)
      _init_ai_list "$kit_dir"
      return 0
      ;;
    status)
      _init_ai_status
      return 0
      ;;
    update)
      _init_ai_update "$kit_dir"
      return $?
      ;;
  esac

  if [ "$auto_detect" = true ]; then
    local _DETECTED_STACKS=()
    local _DETECTED_RULES=()
    local _DETECTED_SKILLS=()
    _init_ai_detect "$kit_dir"
    for item in "${_DETECTED_STACKS[@]}"; do
      _init_ai_has_item "$item" "${stacks[@]}" || stacks+=("$item")
    done
    for item in "${_DETECTED_RULES[@]}"; do
      _init_ai_has_item "$item" "${rules[@]}" || rules+=("$item")
    done
    for item in "${_DETECTED_SKILLS[@]}"; do
      _init_ai_has_item "$item" "${skills[@]}" || skills+=("$item")
    done
    if [ ${#stacks[@]} -eq 0 ] && [ ${#rules[@]} -eq 0 ] && [ ${#skills[@]} -eq 0 ]; then
      echo "Auto-detect found no matching manifest dependencies; defaulting to stack: nextjs"
      stacks=("nextjs")
    else
      echo "Auto-detected stacks: ${stacks[*]:-(none)} | rules: ${rules[*]:-(none)} | skills: ${skills[*]:-(none)}"
    fi
  elif [ ${#stacks[@]} -eq 0 ] && [ ${#rules[@]} -eq 0 ] && [ ${#skills[@]} -eq 0 ] && [ "$force_base" = false ]; then
    stacks=("nextjs")
  fi

  local include_base=false
  if [ ${#stacks[@]} -gt 0 ] || [ "$force_base" = true ] || [ "$auto_detect" = true ]; then
    include_base=true
  fi

  local claude_existed=false
  if [ -e CLAUDE.md ] || [ -L CLAUDE.md ]; then
    claude_existed=true
  fi

  local agents_existed=false
  if [ -e AGENTS.md ] || [ -L AGENTS.md ]; then
    agents_existed=true
  fi

  # 1. Copy base configuration only when initializing stacks (skip in skills-only mode)
  if [ "$include_base" = true ]; then
    local skip_memory=""
    [ "$no_memory" = true ] && skip_memory="no-memory"
    _init_ai_copy_tree "$kit_dir/base" "$force" "." "$skip_memory" || return 1
    if [ "$no_memory" = true ] && { [ "$agents_existed" = false ] || [ "$force" = true ]; }; then
      _init_ai_strip_knowledge_path "AGENTS.md" || return 1
    fi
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

  # 3. Install requested optional rules (skip any existing rule unless --force)
  local rule
  local installed_rules=()
  for rule in "${rules[@]}"; do
    rule="${rule%.md}"
    if [ ! -f "$kit_dir/rules/$rule.md" ]; then
      echo "Warning: Rule '$rule' not found in '$kit_dir/rules/'. Run 'init-ai --list' to see available rules." >&2
      continue
    fi
    if [ "$force" = false ] && { [ -e ".agents/rules/$rule.md" ] || [ -L ".agents/rules/$rule.md" ]; }; then
      echo "Preserved existing .agents/rules/$rule.md"
    else
      mkdir -p .agents/rules
      cp "$kit_dir/rules/$rule.md" ".agents/rules/$rule.md" || return 1
      installed_rules+=("$rule")
    fi
    import_line="@.agents/rules/$rule.md"
    if [ -f CLAUDE.md ] && { [ "$claude_existed" = false ] || [ "$force" = true ]; }; then
      grep -qxF "$import_line" CLAUDE.md 2>/dev/null || printf '%s\n' "$import_line" >> CLAUDE.md
    fi
  done

  # 4. Install requested optional project skills (skip any existing skill unless --force)
  if [ ${#skills[@]} -gt 0 ]; then
    _init_ai_expand_skills "$kit_dir"
  fi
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

  # 4. Bridge workflows and optional skills to Claude Code (with per-item fallback for existing dirs)
  if [ "$include_base" = true ]; then
    _init_ai_link_bridge "../.agents/workflows" ".claude/commands" ".agents/workflows" "$force"
  fi
  if [ -d .agents/skills ]; then
    _init_ai_link_bridge "../.agents/skills" ".claude/skills" ".agents/skills" "$force"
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
        if [ "$no_memory" = true ]; then
          exclude_items=("AGENTS.md" "CLAUDE.md" ".agents/" ".claude/")
        else
          exclude_items=("AGENTS.md" "CLAUDE.md" "BRAIN.md" "PROJECT-LOGS.md" "ROADMAP.md" ".agents/" ".claude/")
        fi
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

  if [ ${#stacks[@]} -gt 0 ] || [ "$include_base" = true ] || [ ${#installed_rules[@]} -gt 0 ] || [ ${#installed_skills[@]} -gt 0 ]; then
    if [ ${#stacks[@]} -gt 0 ]; then
      echo "AI Dev Kit initialized with stacks: ${stacks[*]}${installed_rules:+ | rules: ${installed_rules[*]}}${installed_skills:+ | skills: ${installed_skills[*]}}"
    elif [ "$include_base" = true ]; then
      echo "AI Dev Kit initialized with base${installed_rules:+ | rules: ${installed_rules[*]}}${installed_skills:+ | skills: ${installed_skills[*]}}"
    else
      echo "AI Dev Kit updated with${installed_rules:+ rules: ${installed_rules[*]}}${installed_rules:+${installed_skills:+ |}}${installed_skills:+ skills: ${installed_skills[*]}}"
    fi
  else
    echo "AI Dev Kit initialized."
  fi
}

_init_ai_main "$@"
