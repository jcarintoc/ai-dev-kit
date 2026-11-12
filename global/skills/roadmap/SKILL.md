---
name: roadmap
description: Reads and updates ROADMAP.md across Backlog, In Progress, and Done sections using wiki-links. Use when planning work, picking the next task, shipping a feature, or when the user mentions "roadmap", "backlog", or "what's next".
---

# Roadmap

Keep `ROADMAP.md` (linked via `AGENTS.md` -> `BRAIN.md` -> `ROADMAP.md`) up to date as the project's concise status board.

## Structure

```markdown
# Roadmap

## Backlog
- [[Share link]]

## In Progress
- [[Vault Sync]]

## Done
- [[Decision log]]
```

## Workflow

1. **Check status first:** Traverse `AGENTS.md` -> `BRAIN.md` -> `ROADMAP.md` to see active `In Progress` items and upcoming `Backlog` work.
2. **Start work:** Move the active item from `## Backlog` to `## In Progress` (or add a new `[[Item]]` if requested).
3. **Finish work:** Move verified items from `## In Progress` to `## Done`, and record what shipped in `PROJECT-LOGS.md`.
4. **Preserve link style:** Use `[[Wiki Link]]` syntax for items and keep titles short and scannable.
