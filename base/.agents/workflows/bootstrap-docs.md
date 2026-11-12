---
description: Scan the repository and populate AGENTS.md with actual stack, scripts, and folder map
---

1. Inspect `package.json`, `pyproject.toml`, `requirements.txt`, and root configuration files to identify frameworks, state libraries, ORM, and test runners.
2. Scan the top two directory levels (`src/`, `app/`, `server/`, `api/`, `components/`) to determine architectural boundaries.
3. Rewrite the `Tech Stack`, `Commands`, and `Architecture Map` sections in `AGENTS.md` with exact findings.
4. Keep `AGENTS.md` strictly under 60 lines. Do not modify `.agents/rules/` files.
