---
trigger: always_on
description: Surgical edits, anti-scope-creep, and anti-slop guardrails for vibe coding
---

# Vibe-Coding Guardrails

## Core Constraints

1. **Surgical diffs only:** Touch only the files, functions, and lines required for the current request. Never refactor unrelated logic, rename working exports, reformat untouched files, or delete existing features unless asked.
2. **No dead UI or fake stubs:** Never ship buttons, links, menu items, or forms with `() => {}` no-op handlers, `TODO` alerts, or hardcoded mock arrays that masquerade as live data.
3. **Reuse before adding:** Search existing utilities, components, and `package.json` / `pyproject.toml` dependencies before creating new helpers or installing packages.
4. **Keep modules cohesive:** Split components or modules once they grow past ~250–300 lines or mix unrelated responsibilities (e.g., data fetching, validation, and complex rendering).
5. **Verify before claiming done:** Run the project's typecheck, lint, or test command after your final edit and report only observed results.

## Bad vs. Good

```ts
// BAD: Unrequested drive-by refactor + dead stub
export function SaveButton({ onClick }: { onClick?: () => void }) {
  return <button onClick={() => console.log("TODO: save")}>Save</button>;
}

// GOOD: Wired to real behavior, minimal diff
export function SaveButton({ onSave, isSaving }: { onSave: () => void; isSaving: boolean }) {
  return (
    <button type="button" onClick={onSave} disabled={isSaving}>
      {isSaving ? "Saving..." : "Save"}
    </button>
  );
}
```

## Exceptions

- When a requested fix uncovers a genuine bug in a directly called helper, fix the helper or call it out explicitly instead of silently leaving a broken path.
- If a user explicitly asks for a UI prototype with mock data, label the mock source clearly and keep it isolated so it is easy to swap out.
