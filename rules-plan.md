# Vibe-Coding Rules & Opt-In Rules Catalog Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add 3 universal vibe-coding rules to `base/.agents/rules/`, create an opt-in `rules/` catalog with 7 tech-stack/library rules (`typescript-strict`, `supabase-rls`, `zod-validation`, `react-hook-form`, `vitest`, `react-testing-library`, `component-architecture`), and extend `scripts/init-ai.sh` with `-r` / `--rule` / `--rules` support.

**Architecture:** Base rules live in `base/.agents/rules/` and are automatically copied when initializing a stack (and referenced in `base/CLAUDE.md`). Optional rules live in `rules/<name>.md` at the repository root and are only copied into a project's `.agents/rules/<name>.md` when explicitly requested via `init-ai -r <name...>` (or auto-detected via `init-ai --auto`), without generating `BRAIN.md`, `ROADMAP.md`, `PROJECT-LOGS.md`, or `AGENTS.md` when run in rules-only mode.

**Tech Stack:** POSIX/Bash/Zsh shell scripts (`scripts/init-ai.sh`), Markdown with YAML frontmatter (`trigger`, `globs`, `description`).

## Global Constraints

- Do not modify files in `~/` (`~/.zshrc`, `~/.claude`, `~/.agents`).
- Every rule file must stay concise (under 40 lines) with valid YAML frontmatter (`trigger: always_on` or `trigger: glob` with `globs` + `description`).
- Never overwrite existing files in target projects unless `--force` is passed.
- Running `init-ai -r <rules...>` without stack arguments must **only** install `.agents/rules/<rule>.md` (and `.git/info/exclude` if `--local` is passed) — it must **not** create `AGENTS.md`, `CLAUDE.md`, `BRAIN.md`, `PROJECT-LOGS.md`, `ROADMAP.md`, `.agents/workflows/`, or `.claude/commands`.
- Support all 3 argument styles for `-r` / `--rule` / `--rules`:
  - Comma-separated: `init-ai -r typescript-strict,zod-validation`
  - Comma with space: `init-ai -r typescript-strict, zod-validation`
  - Space-separated: `init-ai -r typescript-strict zod-validation`
- Keep `scripts/init-ai.sh` compatible with both `zsh` and macOS `/bin/bash` (Bash 3.2 — no associative arrays or `${var,,}`).

---

### Task 1: Add Global/Base Vibe-Coding Rules to `base/`

**Files:**
- Create: `base/.agents/rules/vibe-guardrails.md`
- Create: `base/.agents/rules/security-baseline.md`
- Create: `base/.agents/rules/ui-states.md`
- Modify: `base/CLAUDE.md`

**Interfaces:**
- Produces: 3 base rule files in `base/.agents/rules/` and `@` imports in `base/CLAUDE.md`.

- [ ] **Step 1: Create `base/.agents/rules/vibe-guardrails.md`**

```markdown
---
trigger: always_on
description: Surgical edits, anti-scope-creep, and anti-slop guardrails for vibe coding
---

# Vibe-Coding Guardrails

- **Surgical diffs only:** Touch only the files and functions required for the current request. Never refactor unrelated logic, rename working exports, or delete existing features unless asked.
- **No dead UI or fake stubs:** Never add buttons, links, or forms with no-op handlers, or return hardcoded mock data that hides an unimplemented path.
- **Reuse before adding:** Check existing helpers, components, and `package.json` / `pyproject.toml` dependencies before creating new utilities or installing packages.
- **Keep files modular:** Split components or modules before they exceed ~250–300 lines so responsibilities stay isolated and easy to reason about.
- **Verify before claiming done:** Run the project's typecheck, lint, or test command on the final diff and report actual output.
```

- [ ] **Step 2: Create `base/.agents/rules/security-baseline.md`**

```markdown
---
trigger: always_on
description: Baseline security rules for secrets, auth, and input validation
---

# Security Baseline

- **Never leak secrets to clients:** Never place private API keys, database URLs, or service-role tokens in `NEXT_PUBLIC_*`, `VITE_*`, or client-bundled code.
- **Never trust client identity or pricing:** Derive `userId`, roles, permissions, and prices on the server from verified session tokens or database records—never from `req.body`, query params, or headers.
- **Enforce auth on every mutation:** Verify authentication and resource ownership at the start of every mutating API route, controller, or Server Action.
- **Validate all external inputs:** Parse request bodies, query params, webhook payloads, and environment variables with schema validation (`Zod` / `Pydantic`) at the boundary.
```

- [ ] **Step 3: Create `base/.agents/rules/ui-states.md`**

```markdown
---
trigger: glob
globs: ["**/*.tsx", "**/*.jsx", "**/*.vue", "**/*.svelte"]
description: Frontend state completeness, async submission guards, and theme token rules
---

# UI States & Interaction Completeness

- **Handle all 4 view states:** Every data-driven view or component must handle **Loading** (skeleton/spinner), **Empty** (clear message + next action), **Error** (calm retry option), and **Success**.
- **Guard async actions:** Disable submit/action buttons while a mutation is in flight and show a pending indicator to prevent duplicate requests.
- **Use semantic theme tokens:** Use design system / CSS variable tokens (e.g., `bg-background`, `text-foreground`, `text-muted-foreground`, `border-border`) instead of hardcoded hex/RGB colors so light and dark modes stay consistent.
- **Keep controls accessible:** Use semantic `<button>` and `<a>` elements, maintain visible `:focus-visible` rings, and add `aria-label` to icon-only buttons.
```

- [ ] **Step 4: Update `base/CLAUDE.md` to import the new base rules**

Replace `base/CLAUDE.md` with:

```markdown
@AGENTS.md
@.agents/rules/git-conventions.md
@.agents/rules/vibe-guardrails.md
@.agents/rules/security-baseline.md
@.agents/rules/ui-copy.md
@.agents/rules/ui-states.md
```

- [ ] **Step 5: Verify base rule files and line counts**

Run: `wc -l base/.agents/rules/*.md base/CLAUDE.md`
Expected: Each rule file exists and is under 40 lines; `base/CLAUDE.md` has 6 `@` import lines.

---

### Task 2: Create the Opt-In `rules/` Catalog (7 Rules)

**Files:**
- Create: `rules/typescript-strict.md`
- Create: `rules/supabase-rls.md`
- Create: `rules/zod-validation.md`
- Create: `rules/react-hook-form.md`
- Create: `rules/vitest.md`
- Create: `rules/react-testing-library.md`
- Create: `rules/component-architecture.md`

**Interfaces:**
- Produces: `rules/<name>.md` files consumed by `scripts/init-ai.sh` (`-r` / `--rule` / `--rules`, `--list`, `--auto`, `update`).

- [ ] **Step 1: Create `rules/typescript-strict.md`**

```markdown
---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
description: Strict TypeScript typing, discriminated unions, and zero-any discipline
---

# TypeScript Strict Standards

- **Never use `any`:** Use `unknown` at untrusted boundaries and narrow with type guards or Zod schemas. Avoid unsafe `as SomeType` assertions unless backed by a runtime check.
- **Model state with discriminated unions:** Prefer `{ status: "loading" } | { status: "success"; data: T } | { status: "error"; error: string }` over multiple optional boolean flags.
- **Derive types, do not duplicate:** Infer types from schemas (`z.infer<typeof Schema>`), ORM models, or function returns (`ReturnType<typeof fn>`) rather than maintaining parallel interfaces.
- **Explicit module contracts:** Annotate parameter and return types on exported functions, hooks, and API handlers.
- **Respect `strictNullChecks`:** Handle `null` and `undefined` explicitly instead of using non-null assertions (`!`).
```

- [ ] **Step 2: Create `rules/supabase-rls.md`**

```markdown
---
trigger: glob
globs: ["**/*.sql", "**/supabase/**", "**/*.ts", "**/*.tsx"]
description: Supabase Row Level Security (RLS), SSR auth checks, and key separation rules
---

# Supabase & RLS Rules

- **Enable RLS on every public table:** Every migration creating a table in `public` must include `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` and explicit `SELECT`, `INSERT`, `UPDATE`, and `DELETE` policies.
- **Optimize `auth.uid()` in policies:** Wrap `auth.uid()` and `auth.jwt()` in `(select auth.uid())` inside RLS expressions so Postgres caches the result per statement instead of re-evaluating per row, and index policy filter columns.
- **Verify users with `getUser()` on the server:** In server actions, route handlers, and middleware, always call `supabase.auth.getUser()`—never rely on `getSession()` for server-side authorization.
- **Strict key separation:** Never reference `SUPABASE_SERVICE_ROLE_KEY` in client components or `NEXT_PUBLIC_*` / `VITE_*` variables; restrict service-role clients to trusted server-only modules.
```

- [ ] **Step 3: Create `rules/zod-validation.md`**

```markdown
---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
description: Zod schema design, boundary parsing, and inferred TypeScript types
---

# Zod Validation Rules

- **Parse, don't cast:** Use `Schema.safeParse(input)` at API routes, Server Actions, form handlers, and external fetch boundaries instead of `input as MyType`.
- **Single source of truth for types:** Export both the runtime schema (`UserSchema`) and inferred type (`export type User = z.infer<typeof UserSchema>`); never hand-write a duplicate `interface User`.
- **Constrain strings and numbers:** Add `.trim()`, `.min(1)`, `.max(...)`, `.email()`, `.url()`, or `.int().positive()` instead of bare `z.string()` / `z.number()` on user inputs.
- **Return field-level errors cleanly:** Use `result.error.flatten()` or structured issue mapping so forms and API callers receive clear per-field validation messages.
```

- [ ] **Step 4: Create `rules/react-hook-form.md`**

```markdown
---
trigger: glob
globs: ["**/*.tsx", "**/*.ts"]
description: React Hook Form with zodResolver, controlled inputs, and submission state rules
---

# React Hook Form Rules

- **Pair with `zodResolver`:** Define a Zod schema for every form, infer form values via `z.infer<typeof FormSchema>`, and pass `resolver: zodResolver(FormSchema)` to `useForm<FormValues>()`.
- **Always provide `defaultValues`:** Initialize every field in `defaultValues` (never `undefined` for text inputs) so React never warns about uncontrolled-to-controlled switches.
- **Use `register` for native inputs, `Controller` for custom primitives:** Use `{...register("field")}` on standard HTML inputs and `Controller` / `FormField` on Radix / `shadcn/ui` Select, Switch, Checkbox, and DatePicker components.
- **Surface validation & server errors:** Render field errors with `aria-invalid` and `aria-describedby`, map server-side errors via `form.setError("field" | "root", { message })`, and disable submit while `formState.isSubmitting` is true.
```

- [ ] **Step 5: Create `rules/vitest.md`**

```markdown
---
trigger: glob
globs: ["**/*.test.ts", "**/*.test.tsx", "**/*.spec.ts", "**/*.spec.tsx", "**/vitest.config.*"]
description: Vitest unit/integration test structure, mocking discipline, and assertion standards
---

# Vitest Testing Rules

- **Test behavior and contracts, not implementation details:** Assert on returned values, state transitions, and observable side effects rather than internal private helper calls.
- **Mock only external boundaries:** Only mock network calls, third-party SDKs, timers, or filesystem/database boundaries (`vi.mock`, `vi.spyOn`). Never mock the module or function under test.
- **Isolate test state:** Call `vi.restoreAllMocks()` / `vi.clearAllMocks()` in `beforeEach` or `afterEach` (or enable `restoreMocks: true` in `vitest.config`) so mocks never leak across tests.
- **Cover edge and failure paths:** Every test suite must cover happy path, invalid/empty input, and error handling—not just a single happy-path snapshot.
```

- [ ] **Step 6: Create `rules/react-testing-library.md`**

```markdown
---
trigger: glob
globs: ["**/*.test.tsx", "**/*.spec.tsx"]
description: React Testing Library accessible queries, userEvent interactions, and async assertions
---

# React Testing Library Rules

- **Query by accessibility role first:** Prefer `getByRole`, `getByLabelText`, and `getByText` (as a real user or screen reader finds elements). Use `getByTestId` only as a last resort when no semantic role exists.
- **Use `userEvent` over `fireEvent`:** Set up `const user = userEvent.setup()` and `await user.click(...)` / `await user.type(...)` so focus, keyboard, and pointer events fire realistically.
- **Await async UI changes with `findBy*`:** Use `await screen.findByRole(...)` or `waitFor(...)` for async state updates instead of manual timeouts or `act()` wrappers.
- **Use `queryBy*` only for absence checks:** Assert `expect(screen.queryByRole(...)).not.toBeInTheDocument()` when verifying an element is hidden or removed.
```

- [ ] **Step 7: Create `rules/component-architecture.md`**

```markdown
---
trigger: glob
globs: ["**/*.tsx", "**/*.jsx"]
description: React component decomposition, colocation, prop design, and state placement rules
---

# Component Architecture Rules

- **Separate UI primitives from feature components:** Keep reusable, stateless design-system primitives in `components/ui/` and domain/feature components co-located with their route or feature folder.
- **Lift state only as high as needed:** Keep form/UI state local to the smallest leaf component that needs it; use URL search params for shareable filter/tab/pagination state and TanStack Query for server state.
- **Avoid boolean prop explosion:** Prefer composition (`children`, slots, compound components) or a single `variant` prop over 5+ boolean flags (`isCompact`, `isPrimary`, `hideHeader`, etc.).
- **No data fetching or heavy transforms inside JSX:** Extract complex derived state into pure helper functions and keep render bodies declarative and scannable.
- **Keep components focused:** When a component file exceeds ~200–250 lines or mixes data orchestration with complex sub-views, extract focused child components or a custom hook.
```

- [ ] **Step 8: Verify all 7 rule files exist**

Run: `ls -1 rules/*.md && wc -l rules/*.md`
Expected: All 7 `.md` files exist in `rules/` and each is under 30 lines.

---

### Task 3: Extend `scripts/init-ai.sh` & `README.md` with `-r` / `--rules` Support

**Files:**
- Modify: `scripts/init-ai.sh`
- Modify: `README.md`

**Interfaces:**
- Consumes: `rules/*.md` and `base/.agents/rules/*.md` from Tasks 1 & 2.
- Produces:
  - `init-ai -r <rule>` / `--rule <rule>` / `--rules <a,b>` (supports comma-separated, comma-space, and space-separated rule names).
  - Rules-only mode (`init-ai -r ...` with no stack args) installs only `.agents/rules/<rule>.md` without creating `BRAIN.md`, `ROADMAP.md`, `PROJECT-LOGS.md`, `AGENTS.md`, or `.agents/workflows/`.
  - Updated `init-ai list` / `-l` showing stacks, optional rules, and optional skills.
  - Updated `init-ai --auto` detecting matching optional rules (`typescript-strict`, `supabase-rls`, `zod-validation`, `react-hook-form`, `vitest`, `react-testing-library`, `component-architecture`).
  - Updated `init-ai update` refreshing the 3 new base rules and any installed optional rules from `rules/*.md`.

- [ ] **Step 1: Write a verification test script in `/tmp` to confirm `-r` / `--rules` fails before implementation**

Run:
```bash
./scripts/init-ai.sh -r typescript-strict
```
Expected: Fails with `Error: Unknown option '-r'. Run 'init-ai --help' for usage.`

- [ ] **Step 2: Update `scripts/init-ai.sh` to support optional `rules/` (`-r` / `--rule` / `--rules`), `--list`, `--auto`, and `update`**

In `scripts/init-ai.sh`:

1. Rename `_init_ai_parse_skill_list` to a reusable `_init_ai_parse_csv_list`:
```bash
_init_ai_parse_csv_list() {
  local raw="$1"
  local rest="$raw"
  local item

  _PARSED_ITEMS=()
  _EXPECT_MORE_ITEMS=false
  case "$raw" in
    *,) _EXPECT_MORE_ITEMS=true ;;
  esac

  while [ -n "$rest" ]; do
    case "$rest" in
      *,*)
        item="${rest%%,*}"
        rest="${rest#*,}"
        ;;
      *)
        item="$rest"
        rest=""
        ;;
    esac
    [ -n "$item" ] && _PARSED_ITEMS+=("$item")
  done
}
```

2. In `_init_ai_list()`, add an **Available optional rules** section between stacks and optional skills:
```bash
  echo ""
  echo "Available optional rules (use: init-ai -r <name> or --rules a,b):"
  if [ -d "$kit_dir/rules" ]; then
    for file in "$kit_dir"/rules/*.md; do
      [ -f "$file" ] || continue
      name="$(basename "$file" .md)"
      desc="$(sed -n 's/^description: //p' "$file" 2>/dev/null | head -n 1)"
      if [ -n "$desc" ]; then
        printf '  %-24s %s\n' "$name" "$desc"
      else
        printf '  %s\n' "$name"
      fi
    done
  fi
```

3. In `_init_ai_detect()`, populate `_DETECTED_RULES=()` alongside `_DETECTED_STACKS` and `_DETECTED_SKILLS`:
```bash
  _DETECTED_STACKS=()
  _DETECTED_RULES=()
  _DETECTED_SKILLS=()

  if [ -f tsconfig.json ] || { [ -f package.json ] && grep -q '"typescript"' package.json 2>/dev/null; }; then
    [ -f "$kit_dir/rules/typescript-strict.md" ] && _DETECTED_RULES+=("typescript-strict")
  fi

  if [ -f package.json ]; then
    if grep -q '"next"' package.json 2>/dev/null || [ -f next.config.js ] || [ -f next.config.mjs ] || [ -f next.config.ts ]; then
      [ -d "$kit_dir/stacks/nextjs" ] && _DETECTED_STACKS+=("nextjs")
    fi
    if grep -q '"express"' package.json 2>/dev/null; then
      [ -d "$kit_dir/stacks/express" ] && _DETECTED_STACKS+=("express")
    fi
    if grep -q '"react"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/component-architecture.md" ] && _DETECTED_RULES+=("component-architecture")
    fi
    if grep -qE '"(@supabase/|supabase)' package.json 2>/dev/null || [ -d supabase ]; then
      [ -d "$kit_dir/skills/supabase" ] && _DETECTED_SKILLS+=("supabase")
      [ -f "$kit_dir/rules/supabase-rls.md" ] && _DETECTED_RULES+=("supabase-rls")
    fi
    if grep -q '"zod"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/zod-validation.md" ] && _DETECTED_RULES+=("zod-validation")
    fi
    if grep -q '"react-hook-form"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/react-hook-form.md" ] && _DETECTED_RULES+=("react-hook-form")
    fi
    if grep -q '"vitest"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/vitest.md" ] && _DETECTED_RULES+=("vitest")
    fi
    if grep -q '"@testing-library/react"' package.json 2>/dev/null; then
      [ -f "$kit_dir/rules/react-testing-library.md" ] && _DETECTED_RULES+=("react-testing-library")
    fi
    if grep -qE '"(@prisma/client|prisma)"' package.json 2>/dev/null || [ -f prisma/schema.prisma ]; then
      [ -d "$kit_dir/skills/prisma" ] && _DETECTED_SKILLS+=("prisma")
    fi
    if grep -q '"stripe"' package.json 2>/dev/null; then
      [ -d "$kit_dir/skills/stripe" ] && _DETECTED_SKILLS+=("stripe")
    fi
    if grep -q '"@tanstack/react-query"' package.json 2>/dev/null; then
      [ -d "$kit_dir/skills/tanstack-query" ] && _DETECTED_SKILLS+=("tanstack-query")
    fi
  fi
```

4. In `_init_ai_update()`, include the 3 new base rules (`vibe-guardrails.md`, `security-baseline.md`, `ui-states.md`) and any installed optional rules from `$kit_dir/rules/*.md`:
```bash
  for rel in \
    ".agents/rules/git-conventions.md" \
    ".agents/rules/vibe-guardrails.md" \
    ".agents/rules/security-baseline.md" \
    ".agents/rules/ui-copy.md" \
    ".agents/rules/ui-states.md" \
    ".agents/workflows/bootstrap-docs.md" \
    ".agents/workflows/feature-plan.md"; do
    _init_ai_update_file "$kit_dir/base/$rel" "./$rel" "$rel" || return 1
  done

  if [ -d "$kit_dir/rules" ]; then
    for file in "$kit_dir"/rules/*.md; do
      [ -f "$file" ] || continue
      name="$(basename "$file")"
      rel=".agents/rules/$name"
      _init_ai_update_file "$file" "./$rel" "$rel" || return 1
    done
  fi
```

5. In `_init_ai_main()`, parse `-r|--rule|--rules` and `--rule=*|--rules=*` symmetrically with `-s|--skill|--skills`:
   - Track `rules=()` and `list_context=""` (`"skills"` or `"rules"`).
   - If `_EXPECT_MORE_ITEMS=true`, append to `skills` when `list_context="skills"` or `rules` when `list_context="rules"`.
   - For bare positional tokens:
     - If `list_context="skills"` and `[ ! -d "$kit_dir/stacks/$1" ] && [ -d "$kit_dir/skills/$1" ]`, append to `skills`.
     - Else if `list_context="rules"` and `[ ! -d "$kit_dir/stacks/$1" ] && [ -f "$kit_dir/rules/$1.md" ]`, append to `rules`.
     - Else set `list_context=""` and append to `stacks`.
   - Only default `stacks=("nextjs")` when `[ ${#stacks[@]} -eq 0 ] && [ ${#skills[@]} -eq 0 ] && [ ${#rules[@]} -eq 0 ]`.
   - Copy each requested rule in `rules`:
     - Check `[ -f "$kit_dir/rules/$rule.md" ]` (strip optional `.md` suffix if user passed `typescript-strict.md`: `rule="${rule%.md}"`).
     - If `[ -e ".agents/rules/$rule.md" ] || [ -L ".agents/rules/$rule.md" ]` and `force=false`, print `Preserved existing .agents/rules/$rule.md` and skip.
     - Otherwise `mkdir -p .agents/rules && cp "$kit_dir/rules/$rule.md" ".agents/rules/$rule.md"`.
     - If `CLAUDE.md` was created in this run (or `force=true` and `[ -f CLAUDE.md ]`), append `@.agents/rules/$rule.md` idempotently.

- [ ] **Step 3: Update `README.md` with the new rules tree and `-r` / `--rules` examples**

Update the repository tree and usage examples in `README.md` to show:
- `base/.agents/rules/{git-conventions,security-baseline,ui-copy,ui-states,vibe-guardrails}.md`
- `rules/{component-architecture,react-hook-form,react-testing-library,supabase-rls,typescript-strict,vitest,zod-validation}.md`
- `init-ai -r typescript-strict, zod-validation` and `init-ai nextjs -r typescript-strict supabase-rls -s supabase`

- [ ] **Step 4: Run full verification suite in `/tmp` across `zsh` and `bash`**

Run:
```bash
zsh -c '
set -e
REPO="/Users/locar/Documents/jca-prog-files/personal/ai-dev-kit"
TMP=$(mktemp -d /tmp/ai-dev-kit-rules-test.XXXXXX)
trap "rm -rf $TMP" EXIT

source "$REPO/scripts/init-ai.sh"

# 1. init-ai -l lists stacks, optional rules, and optional skills
init-ai -l | grep -q "typescript-strict"
init-ai -l | grep -q "react-hook-form"
init-ai -l | grep -q "component-architecture"

# 2. Rules-only mode (comma-space and space-separated) creates ONLY .agents/rules/*.md
mkdir -p "$TMP/rules-only"
cd "$TMP/rules-only"
init-ai -r typescript-strict, zod-validation react-hook-form
test -f .agents/rules/typescript-strict.md
test -f .agents/rules/zod-validation.md
test -f .agents/rules/react-hook-form.md
for forbidden in AGENTS.md CLAUDE.md BRAIN.md PROJECT-LOGS.md ROADMAP.md .agents/workflows .agents/skills .claude; do
  test ! -e "$forbidden"
done

# 3. Collision protection on existing rule
echo "# Custom TS Rule" > .agents/rules/typescript-strict.md
init-ai -r typescript-strict vitest
[ "$(cat .agents/rules/typescript-strict.md)" = "# Custom TS Rule" ]
test -f .agents/rules/vitest.md

# 4. Full stack init includes the 3 new base vibe-coding rules
mkdir -p "$TMP/full"
cd "$TMP/full"
init-ai nextjs -r component-architecture -s supabase
test -f .agents/rules/vibe-guardrails.md
test -f .agents/rules/security-baseline.md
test -f .agents/rules/ui-states.md
test -f .agents/rules/component-architecture.md
test -f .agents/skills/supabase/SKILL.md
grep -qxF "@.agents/rules/vibe-guardrails.md" CLAUDE.md
grep -qxF "@.agents/rules/component-architecture.md" CLAUDE.md

# 5. --auto detects rules + skills + stack from package.json & tsconfig.json
mkdir -p "$TMP/auto"
cd "$TMP/auto"
echo "{}" > tsconfig.json
cat > package.json <<EOF
{
  "dependencies": {
    "next": "15.0.0",
    "react": "19.0.0",
    "zod": "^3.23.0",
    "react-hook-form": "^7.53.0",
    "@supabase/supabase-js": "^2.45.0"
  },
  "devDependencies": {
    "vitest": "^2.1.0",
    "@testing-library/react": "^16.0.0"
  }
}
EOF
init-ai --auto
for r in typescript-strict component-architecture zod-validation react-hook-form supabase-rls vitest react-testing-library; do
  test -f ".agents/rules/$r.md"
done

# 6. init-ai update refreshes modified optional rules and base rules without touching AGENTS.md
echo "# Stale" > .agents/rules/zod-validation.md
echo "# Stale Base" > .agents/rules/vibe-guardrails.md
echo "# Custom Project Doc" > AGENTS.md
init-ai update
grep -q "# Zod Validation Rules" .agents/rules/zod-validation.md
grep -q "# Vibe-Coding Guardrails" .agents/rules/vibe-guardrails.md
[ "$(cat AGENTS.md)" = "# Custom Project Doc" ]

# 7. Bash compatibility
bash -c "set -e; source $REPO/scripts/init-ai.sh; mkdir -p $TMP/bash; cd $TMP/bash; init-ai -r supabase-rls, vitest; test -f .agents/rules/supabase-rls.md; test -f .agents/rules/vitest.md; test ! -e BRAIN.md"

echo "ALL RULES PLAN CHECKS PASSED"
'
```
Expected: Outputs `ALL RULES PLAN CHECKS PASSED` and exits with code 0.
