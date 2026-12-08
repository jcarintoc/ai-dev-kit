# ai-dev-kit

Shared configuration kit for **Antigravity / Gemini** and **Claude Code** using `.agents/` and `AGENTS.md` as the single source of truth.

## Repository Structure

```text
ai-dev-kit/
├── global/
│   ├── CLAUDE.md
│   └── skills/
│       ├── db-migration/SKILL.md
│       ├── project-logs/SKILL.md
│       └── roadmap/SKILL.md
├── base/
│   ├── AGENTS.md
│   ├── BRAIN.md
│   ├── CLAUDE.md
│   ├── PROJECT-LOGS.md
│   ├── ROADMAP.md
│   └── .agents/
│       ├── rules/
│       │   ├── git-conventions.md
│       │   ├── modular-files.md
│       │   ├── security-baseline.md
│       │   ├── ui-copy.md
│       │   ├── ui-states.md
│       │   └── vibe-guardrails.md
│       └── workflows/
│           ├── bootstrap-docs.md
│           └── feature-plan.md
├── rules/                               # Optional per-project rules (install via -r / --rules)
│   ├── component-architecture.md
│   ├── drizzle-orm.md
│   ├── electron-ipc-security.md
│   ├── electron-renderer.md
│   ├── react-hook-form.md
│   ├── react-testing-library.md
│   ├── supabase-rls.md
│   ├── tauri-frontend.md
│   ├── tauri-rust-security.md
│   ├── typescript-strict.md
│   ├── vitest.md
│   └── zod-validation.md
├── stacks/
│   ├── expo/.agents/rules/stack-expo.md
│   ├── express/.agents/rules/stack-express.md
│   ├── fastapi/.agents/rules/stack-fastapi.md
│   ├── nextjs/.agents/rules/stack-nextjs.md
│   └── react-vite/.agents/rules/stack-react-vite.md
├── skills/                              # Optional per-project skills (not installed by default)
│   ├── drizzle-orm/SKILL.md
│   ├── eas-*/SKILL.md                   # EAS Build, Update, Hosting, Observe, Simulator, Workflows (pack: eas)
│   ├── expo-*/SKILL.md                  # Official Expo skills (core pack: expo, full pack: expo-all)
│   ├── electron-ipc-bridge/SKILL.md
│   ├── electron-packaging-hardening/SKILL.md
│   ├── supabase/SKILL.md
│   ├── supabase-postgres-best-practices/SKILL.md
│   ├── tanstack-integration-best-practices/SKILL.md
│   ├── tanstack-query-best-practices/SKILL.md
│   ├── tanstack-router-best-practices/SKILL.md
│   ├── tanstack-start-best-practices/SKILL.md
│   ├── tauri-capabilities-release/SKILL.md
│   ├── tauri-ipc-command/SKILL.md
│   └── zod-validation/SKILL.md
└── scripts/
    ├── init-ai.sh
    └── setup-global.sh
```

## One-Time Global Setup

Link global skills and `CLAUDE.md` into `~/.agents` and `~/.claude`:

```bash
./scripts/setup-global.sh

# If you already have skills or a CLAUDE.md in ~/.agents or ~/.claude:
./scripts/setup-global.sh --merge
```

Add `init-ai` to `~/.zshrc` (or `~/.bashrc`):

```bash
source "/path/to/ai-dev-kit/scripts/init-ai.sh"
```

(Optional: set `export AI_DEV_KIT_DIR="/custom/path"` only if you need to override the auto-detected repo location.)

## Project Initialization (`init-ai`)

Run inside any project root:

```bash
# List available stacks, optional rules, and optional skills
init-ai list

# Auto-detect stacks, optional rules, and optional skills from package.json / pyproject.toml / requirements.txt
init-ai --auto

# Default (base + nextjs, no optional rules or skills)
init-ai

# Skip creating BRAIN.md, PROJECT-LOGS.md, and ROADMAP.md
init-ai --no-memory nextjs

# Multiple stacks + optional rules + optional library skills
init-ai nextjs -r typescript-strict supabase-rls -s supabase

# Install only optional rules (no AGENTS.md, BRAIN.md, ROADMAP.md, or workflows)
init-ai -r typescript-strict, zod-validation

# Install only optional skills (no AGENTS.md, BRAIN.md, ROADMAP.md, rules, or workflows)
init-ai --skills supabase,prisma

# Full Expo project setup (base docs, rules, workflows + stack-expo + all Expo/EAS skills)
init-ai expo -s expo-all

# Include base docs/rules/workflows with skills-only or rules-only mode
init-ai --base -s expo-all

# Install only the core Expo skill pack (no base files)
init-ai -s expo eas

# Stealth mode for existing team repositories (preserves existing files, hides new ones in .git/info/exclude)
init-ai --local nextjs express --skill supabase

# Inspect installed docs, rules, workflows, skills, and bridges
init-ai status

# Update kit-managed rules, workflows, and skills without touching AGENTS.md / BRAIN.md / ROADMAP.md / PROJECT-LOGS.md
init-ai update

# Force overwrite existing kit files if needed
init-ai --force
```

Existing `AGENTS.md`, `CLAUDE.md`, `BRAIN.md`, `PROJECT-LOGS.md`, `ROADMAP.md`, and `.agents/` files are preserved by default unless `--force` is passed. If `.claude/commands` or `.claude/skills` is already a real directory, `init-ai` links individual items into it instead of overwriting the folder.

After initializing a repository, run `/bootstrap-docs` to inspect the codebase and populate `AGENTS.md`.
