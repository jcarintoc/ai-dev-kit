# ai-dev-kit

Shared configuration kit for **Antigravity / Gemini** and **Claude Code** using `.agents/` and `AGENTS.md` as the single source of truth.

## Repository Structure

```text
ai-dev-kit/
├── global/
│   ├── CLAUDE.md
│   └── skills/
│       ├── code-review/SKILL.md
│       ├── db-migration/SKILL.md
│       └── ui-polish/SKILL.md
├── base/
│   ├── AGENTS.md
│   ├── CLAUDE.md
│   └── .agents/
│       ├── rules/
│       │   ├── git-conventions.md
│       │   └── ui-copy.md
│       └── workflows/
│           ├── bootstrap-docs.md
│           └── feature-plan.md
├── stacks/
│   ├── express/.agents/rules/stack-express.md
│   ├── fastapi/.agents/rules/stack-fastapi.md
│   └── nextjs/.agents/rules/stack-nextjs.md
└── scripts/
    ├── init-ai.sh
    └── setup-global.sh
```

## One-Time Global Setup

Link global skills and `CLAUDE.md` into `~/.agents` and `~/.claude`:

```bash
./scripts/setup-global.sh
```

Add `init-ai` to `~/.zshrc` (or `~/.bashrc`):

```bash
source "/path/to/ai-dev-kit/scripts/init-ai.sh"
```

(Optional: set `export AI_DEV_KIT_DIR="/custom/path"` only if you need to override the auto-detected repo location.)

## Project Initialization (`init-ai`)

Run inside any project root:

```bash
# Default (base + nextjs)
init-ai

# Multiple stacks
init-ai nextjs fastapi

# Stealth mode for existing team repositories (writes to .git/info/exclude)
init-ai --local nextjs express
```

After initializing a repository, run `/bootstrap-docs` to inspect the codebase and populate `AGENTS.md`.
