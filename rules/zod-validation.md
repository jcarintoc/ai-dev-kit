---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
description: Zod schema design, boundary parsing, and inferred TypeScript types
---

# Zod Validation Rules

## Core Constraints

1. **Parse, don't cast:** Validate every untrusted payload (API route bodies, Server Action inputs, URL search params, external `fetch` JSON, `process.env`) with `Schema.safeParse(input)` instead of `input as MyType`.
2. **Reuse & compose schemas:** Derive `Create*`, `Update*`, and response schemas from a shared domain base schema via `.pick()`, `.omit()`, `.partial()`, and `.extend()`, and share primitive atoms (`EmailSchema`, `PaginationQuerySchema`) per domain rather than duplicating field rules.
3. **Single source of truth for types:** Co-locate and export the runtime schema and inferred type (`export type CreateUserInput = z.infer<typeof CreateUserSchema>`); never maintain a parallel hand-written `interface`.
4. **Constrain primitives & guard coercion:** Add `.trim()`, `.min(1)`, `.max(...)`, `.email()`, or `.int().positive()` instead of bare `z.string()` / `z.number()`. Never use `z.coerce.boolean()` on query strings (`"false"` -> `true`) or raw `z.coerce.number()` on empty-string inputs (`""` -> `0`).
5. **Attach error paths & return field errors:** Pass `path: [...]` on `.refine()` / `.superRefine()` cross-field checks, and return `result.error.flatten()` (or `z.flattenError(result.error)` in Zod v4) without leaking stack traces.

## Bad vs. Good

```ts
// BAD: Casts untrusted JSON, duplicates interface, bare string
interface UpdateProfileBody {
  displayName: string;
  website?: string;
}
export async function POST(req: Request) {
  const body = (await req.json()) as UpdateProfileBody;
  await saveProfile(body);
}

// GOOD: Constrained schema, single inferred type, safeParse boundary
export const UpdateProfileSchema = z.object({
  displayName: z.string().trim().min(2).max(80),
  website: z.string().trim().url().optional().or(z.literal("")),
});
export type UpdateProfileInput = z.infer<typeof UpdateProfileSchema>;

export async function POST(req: Request) {
  const parsed = UpdateProfileSchema.safeParse(await req.json());
  if (!parsed.success) {
    return Response.json({ errors: parsed.error.flatten().fieldErrors }, { status: 400 });
  }
  await saveProfile(parsed.data);
}
```

## Exceptions

- Internal pure helper functions called only with already-parsed domain types do not need redundant `safeParse` calls; validate once at the system boundary.
