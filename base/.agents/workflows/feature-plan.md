---
description: Create a focused implementation plan before modifying code
---

1. Read `AGENTS.md` and relevant `.agents/rules/` files to understand project conventions, commands, and architectural boundaries.
2. Inspect the files and callers directly involved in the requested feature or fix; avoid speculative broad scans.
3. Outline the implementation plan concisely:
   - **Goal & Scope:** What changes and what explicitly stays untouched.
   - **Files to Modify / Create:** Exact paths and responsibilities.
   - **Edge Cases & Risks:** Validation, error paths, backwards compatibility, or data migration concerns.
   - **Verification Plan:** Exact test, typecheck, lint, or manual checks to run after implementation.
4. Confirm open design questions with the user if requirements are ambiguous before writing code.
