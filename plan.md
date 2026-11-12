This architectural plan eliminates manual setup across both **Antigravity/Gemini** and **Claude Code** by separating universal tools from project files, bridging both agents to read from a single source of truth, and using a CLI injector that supports both greenfield repositories and existing team codebases.

---

## 1. Dual-Agent Architecture (Zero Duplication)

The root cause of multi-hour setup is maintaining parallel files for different agents (`AGENTS.md` vs. `CLAUDE.md`, `.agents/workflows/` vs. `.claude/commands/`). Solve this by making **`.agents/` and `AGENTS.md` the single source of truth**, and bridging Claude Code to them via `@` imports and symlinks.

| Artifact                                          | Where It Lives       | How Antigravity / Gemini Reads It         | How Claude Code Reads It                               |
| ------------------------------------------------- | -------------------- | ----------------------------------------- | ------------------------------------------------------ |
| **Universal Coding Style & Preferences**          | Global (`~`)         | Global Antigravity User Rules             | `~/.claude/CLAUDE.md`                                  |
| **Reusable Skills** (PR review, commit, UI audit) | Global (`~`)         | `~/.agents/skills/<name>/SKILL.md`        | Symlinked to `~/.claude/skills/`                       |
| **Project Architecture & Commands**               | Repo Root            | `AGENTS.md` (Native)                      | `CLAUDE.md` via `@AGENTS.md` import                    |
| **Tech Stack & Glob Rules**                       | `.agents/rules/`     | `.agents/rules/*.md` (Native frontmatter) | `CLAUDE.md` via `@.agents/rules/*.md`                  |
| **Slash Workflows** (`/bootstrap-docs`, `/plan`)  | `.agents/workflows/` | `.agents/workflows/*.md` (Native)         | Symlinked `.claude/commands` -> `../.agents/workflows` |

---

## 2. `ai-dev-kit` Repository Blueprint

Create a single GitHub repository named `ai-dev-kit` with three folders: **`global/`** (installed once on your machine), **`base/`** (injected into every project), and **`stacks/`** (layered on demand).

```text
ai-dev-kit/
├── global/                              # Installed ONCE to your home directory (~)
│   ├── CLAUDE.md                        # Personal coding style, concise output rules
│   └── skills/                          # Universal skills (never copy per-project again)
│       ├── code-review/SKILL.md
│       ├── db-migration/SKILL.md
│       └── ui-polish/SKILL.md
│
├── base/                                # Injected into EVERY project
│   ├── AGENTS.md                        # 40-line project skeleton
│   ├── CLAUDE.md                        # @imports pointing to AGENTS.md and .agents/rules/
│   └── .agents/
│       ├── rules/
│       │   ├── ui-copy.md               # Trigger: glob (*.tsx, *.jsx, *.html)
│       │   └── git-conventions.md       # Trigger: always_on
│       └── workflows/
│           ├── bootstrap-docs.md        # Auto-maps new or existing codebases
│           └── feature-plan.md          # Standard implementation spec workflow
│
└── stacks/                              # Mixed and matched per project
    ├── nextjs/
    │   └── .agents/rules/stack-nextjs.md    # React, App Router, TS, Tailwind, shadcn/ui
    ├── fastapi/
    │   └── .agents/rules/stack-fastapi.md   # Python, Pydantic v2, async endpoints, pytest
    └── express/
        └── .agents/rules/stack-express.md   # Node, Express, TypeScript, Zod, middleware

```

---

## 3. Step-by-Step Rollout Plan

1. **Move Skills and Universal Rules to Global Config:** One-time setup (10 minutes) - eliminates 60% of per-repo file creation.
   Stop copying skills and personal coding habits into every repository. Install them once in your home directory and symlink Claude Code and Antigravity together:

```bash
# 1. Create global agent directories
mkdir -p ~/.agents/skills ~/.claude

# 2. Clone your kit locally to ~/ai-dev-kit for instant offline access
git clone https://github.com/your-username/ai-dev-kit.git ~/ai-dev-kit

# 3. Symlink global skills and global CLAUDE.md so edits sync everywhere
ln -sfn ~/ai-dev-kit/global/skills ~/.agents/skills
ln -sfn ~/ai-dev-kit/global/skills ~/.claude/skills
ln -sfn ~/ai-dev-kit/global/CLAUDE.md ~/.claude/CLAUDE.md

```

Any skill you add to `~/ai-dev-kit/global/skills/` is now immediately available in every project across both Claude Code and Antigravity without touching project repositories.

2. **Create the Base Bridge Files (AGENTS.md and CLAUDE.md):** Stored in ~/ai-dev-kit/base/.
   Keep `base/AGENTS.md` as a lightweight stub (under 50 lines) so it consumes minimal context tokens:

```markdown
# Project Context

## Tech Stack

- **Frontend:** [Run /bootstrap-docs to populate]
- **Backend / Database:** [Run /bootstrap-docs to populate]

## Commands

- **Dev:** `npm run dev`
- **Test:** `npm test`
- **Typecheck / Lint:** `npm run typecheck && npm run lint`

## Architecture Map

- [Run /bootstrap-docs to map directories]

## Core Engineering Rules

- Keep changes modular and strictly typed; verify types before completing tasks.
- Follow stack-specific rules inside `.agents/rules/`.
```

In `base/CLAUDE.md`, use `@` imports so Claude Code dynamically loads `AGENTS.md` and your modular rules:

```markdown
@AGENTS.md
@.agents/rules/git-conventions.md
@.agents/rules/ui-copy.md
```

3. **Build Glob-Scoped Stack Rules:** Stored in ~/ai-dev-kit/stacks/<stack.
   /.agents/rules/">
   Give each stack rule frontmatter so Antigravity only activates it when relevant files are open, while `init-ai` automatically appends the matching `@` import to `CLAUDE.md`.

**Example `stacks/express/.agents/rules/stack-express.md`:**

```markdown
---
trigger: glob
globs: ["**/*.ts", "**/*.js"]
description: Node.js and Express API architecture, validation, and error handling
---

# Node.js & Express Standards

- Structure routes using Router -> Controller -> Service layers; keep business logic out of route handlers.
- Validate all incoming `req.body`, `req.query`, and `req.params` using Zod schemas via middleware.
- Pass async errors to centralized error-handling middleware (`next(err)`) or use an async wrapper.
- Never return raw stack traces or database driver errors in HTTP responses.
```

Create `stack-nextjs.md` (covering Server Components, TanStack Query, Tailwind, `shadcn/ui`) and `stack-fastapi.md` (covering Pydantic v2, `Depends()`, async routes) using the same structure.

4. **Add the /bootstrap-docs Workflow for Existing and New Repos:** Stored in ~/ai-dev-kit/base/.agents/workflows/bootstrap-docs.md.
   Instead of manually documenting a project's folders, let the agent inspect the repo and write `AGENTS.md` for you:

```markdown
---
description: Scan the repository and populate AGENTS.md with actual stack, scripts, and folder map
---

1. Inspect `package.json`, `pyproject.toml`, `requirements.txt`, and root configuration files to identify frameworks, state libraries, ORM, and test runners.
2. Scan the top two directory levels (`src/`, `app/`, `server/`, `api/`, `components/`) to determine architectural boundaries.
3. Rewrite the `Tech Stack`, `Commands`, and `Architecture Map` sections in `AGENTS.md` with exact findings.
4. Keep `AGENTS.md` strictly under 60 lines. Do not modify `.agents/rules/` files.
```

5. **Add the init-ai Shell Injector (With Team-Repo Stealth Mode):** Add to ~/.zshrc or ~/.bashrc.
   This script copies your base files and requested stacks from `~/ai-dev-kit`, links `.claude/commands` to `.agents/workflows`, wires up `CLAUDE.md` imports, and includes a `--local` flag for existing team repositories where you don't want your personal AI setup committed to Git.

```bash
init-ai() {
  local local_only=false
  local stacks=()

  # Parse flags and stack names
  for arg in "$@"; do
    if [ "$arg" = "--local" ]; then
      local_only=true
    else
      stacks+=("$arg")
    fi
  done

  # Default to nextjs if no stack specified
  if [ ${#stacks[@]} -eq 0 ]; then
    stacks=("nextjs")
  fi

  # 1. Copy base configuration from local clone (instant, works offline)
  cp -R ~/ai-dev-kit/base/. .

  # 2. Layer requested stacks and append @imports to CLAUDE.md
  for stack in "${stacks[@]}"; do
    if [ -d "$HOME/ai-dev-kit/stacks/$stack" ]; then
      cp -R "$HOME/ai-dev-kit/stacks/$stack/." .
      echo "@.agents/rules/stack-$stack.md" >> CLAUDE.md
    else
      echo "Warning: Stack '$stack' not found in ~/ai-dev-kit/stacks/"
    fi
  done

  # 3. Bridge workflows to Claude Code slash commands
  mkdir -p .claude
  ln -sfn ../.agents/workflows .claude/commands

  # 4. Stealth mode for existing team repos (hides files from git status)
  if [ "$local_only" = true ] && [ -d .git ]; then
    for item in "AGENTS.md" "CLAUDE.md" ".agents/" ".claude/"; do
      grep -qxF "$item" .git/info/exclude || echo "$item" >> .git/info/exclude
    done
    echo "Stealth mode enabled: AI files added to .git/info/exclude"
  fi

  echo "AI Dev Kit initialized with stacks: ${stacks[*]}"
}

```

---

## 4. How Your Workflow Looks in Practice

| Scenario                                            | Command to Run                   | What Happens (Under 15 Seconds)                                                                                                                                             |
| --------------------------------------------------- | -------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **New Solo Next.js Project**                        | `init-ai`                        | Injects `base` + `nextjs` rules, bridges Claude & Antigravity workflows. After initial scaffolding, run `/bootstrap-docs`.                                                  |
| **New Next.js + FastAPI Project**                   | `init-ai nextjs fastapi`         | Injects `base` + both stack rule files and links both into `CLAUDE.md`.                                                                                                     |
| **Joining an Existing Team Repo (Express + React)** | `init-ai --local nextjs express` | Injects all rules and workflows, hides them via `.git/info/exclude` so your `git status` stays clean for the team lead, then `/bootstrap-docs` maps their codebase for you. |
