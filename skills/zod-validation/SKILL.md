---
name: zod-validation
description: Designs reusable, domain-scoped Zod validation schemas, safe query/form coercion, discriminated unions, cross-field refinements, and boundary error handling across Zod v3 and v4. Use when building shared validation schemas across forms and APIs, validating URL search params or env vars, writing superRefine or discriminatedUnion rules, or fixing Zod coercion bugs. Do not use for non-TypeScript Python/Pydantic validation.
---

# Zod Validation & Schema Design

Build composable, single-source-of-truth validation modules that prevent schema drift and eliminate common coercion and refinement bugs.

Before writing complex schemas, consult `references/zod-patterns.md` for copy-ready composition, coercion, `superRefine`, `env.ts`, and Zod v3 vs. v4 examples.

## Step 1: Check Zod Version & Domain Placement

1. Inspect `package.json` to check whether the project uses **Zod v3** (`^3.x`) or **Zod v4** (`^4.x`):
   - Zod v4 prefers top-level format validators (`z.email()`, `z.uuid()`, `z.url()`), `z.stringbool()`, and `z.flattenError(err)`.
   - Zod v3 uses `.email()`, `.uuid()`, `.url()`, and `err.flatten()`.
2. Place schemas in domain-scoped files (e.g., `schemas/auth.schema.ts`, `features/billing/billing.schemas.ts`) rather than one giant `schemas.ts` catch-all. Place shared primitive atoms (`UuidSchema`, `PaginationQuerySchema`) in `schemas/common.schema.ts`.

## Step 2: Compose Reusable Domain Schemas

1. Define shared primitive atoms once (`EmailSchema`, `NonEmptyText`, `PositiveInt`) so constraints never drift between frontend forms and backend endpoints.
2. Define one canonical base entity schema (e.g., `UserBaseSchema`), then derive:
   - `CreateUserSchema = UserBaseSchema.pick({ ... })` (or `.omit({ id: true, createdAt: true })`)
   - `UpdateUserSchema = CreateUserSchema.partial()`
   - `UserResponseSchema = UserBaseSchema.omit({ passwordHash: true })`
3. Export `z.infer<typeof Schema>` (and `z.input<typeof Schema>` when transforms/defaults differ from output) instead of parallel hand-written interfaces.

## Step 3: Guard Coercion, Optionals & Polymorphic Payloads

1. **Never use `z.coerce.boolean()` on strings/query params:** `"false"` and `"0"` are truthy in JS and coerce to `true`. Parse explicit `"true"`/`"false"` enums or `z.stringbool()` (Zod v4).
2. **Guard `z.coerce.number()` against empty strings:** `Number("")` is `0`, so optional numeric form fields or `?limit=` need preprocessing (`""` -> `undefined`) before numeric checks.
3. **Handle optional empty form inputs cleanly:** Convert `""` to `undefined` for optional URLs/fields rather than failing `.url()` on untouched inputs.
4. **Use `z.discriminatedUnion("type", [...])`** for polymorphic payloads, webhooks, or form modes instead of bags of optional properties.
5. **Control unknown keys intentionally:** Keep default stripping for external payloads; use `.strict()` on config/env schemas so typos fail loudly.

## Step 4: Cross-Field Refinements & Boundary Errors

1. On `.refine()` or `.superRefine()`, always pass `path: ["fieldName"]` so errors bind to the target field in React Hook Form and `fieldErrors`.
2. Validate once at system boundaries (`safeParse`) and pass strongly typed `parsed.data` inward—never scatter redundant `safeParse` calls inside internal pure helpers.
3. Return structured field errors (`flatten()` / `z.flattenError()`) for `400` responses without exposing internal stack traces.

## Step 5: Verify Edge Cases

Write unit tests covering:
- Valid input normalization (`.trim()`, defaults, coercion)
- Empty strings (`""`), `"false"` query booleans, out-of-range numbers, and unknown/extra keys
- Cross-field failures asserting the error binds to the expected `path`
