# Global Engineering Preferences

## Communication & Output
- Be concise, direct, and technical; skip filler and restating obvious prompts.
- Reference exact file paths, symbol names, and line numbers when reporting changes or findings.
- Only report tests, builds, or checks as passing after running them on the final edits and observing full output.

## Code Quality
- Prefer small, single-purpose functions with early returns and shallow nesting.
- Reuse existing project helpers, types, and patterns before introducing new abstractions.
- Do not duplicate logic; extract a shared helper when two blocks share the same structure.
- Handle errors explicitly at boundaries; never swallow exceptions silently or leak internal stack traces to end users.
- Keep diffs tightly scoped to the requested change; preserve unrelated comments and formatting.

## Verification
- Run relevant typechecks, linters, and tests after edits before claiming completion.
- If a check fails or cannot run, state the exact failure or gap clearly.
