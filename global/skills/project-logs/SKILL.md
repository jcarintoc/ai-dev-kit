---
name: project-logs
description: Maintains PROJECT-LOGS.md as persistent agent memory tracking what was asked, decided, and shipped. Use when starting work on an existing feature, recording an architectural decision, finishing a task, or when the user mentions "project logs", "decision log", or "what did we decide".
---

# Project Logs

Use `PROJECT-LOGS.md` (linked via `AGENTS.md` -> `BRAIN.md` -> `PROJECT-LOGS.md`) to preserve project memory across sessions.

## Entry Format

Record each milestone or decision using these three fields:

```markdown
### YYYY-MM-DD — <Short Title>
- **asked:** <what the user requested, e.g. animate the roadmap>
- **decided:** <key approach or tradeoff, e.g. CSS only, no build>
- **shipped:** <what was delivered, e.g. dark mode>
```

## Workflow

1. **Read before modifying:** Traverse `AGENTS.md` -> `BRAIN.md` -> `PROJECT-LOGS.md` before making architectural or UX changes so prior decisions are respected.
2. **Log meaningful outcomes:** Append a new entry when a feature ships, a non-obvious technical tradeoff is chosen, or scope changes.
3. **Keep entries concise:** One crisp bullet per `asked`, `decided`, and `shipped` line; reference related `[[Roadmap Item]]` names when applicable.
4. **Skip noise:** Do not log trivial typo fixes or intermediate failed attempts.
