---
trigger: always_on
description: Git commit, branch, and pull request hygiene
---

# Git Conventions

- Keep commits atomic and scoped to a single logical change.
- Use Conventional Commits: `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:` (with optional scope, e.g., `fix(auth): handle expired refresh token`).
- Write imperative, concise commit subjects under 72 characters; explain *why* in the body when non-obvious.
- Never commit secrets, `.env` files, build artifacts, or unrelated formatting changes.
- Verify `git status` and `git diff` before staging or committing; do not amend or force-push shared branches unless explicitly asked.
