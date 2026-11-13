---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
description: Strict TypeScript typing, discriminated unions, and zero-any discipline
---

# TypeScript Strict Standards

## Core Constraints

1. **Never use `any`:** Use `unknown` at untrusted boundaries (JSON, `catch (err)`, third-party payloads) and narrow with type guards, `instanceof`, or Zod schemas. Avoid `as SomeType` casts unless backed by a runtime check.
2. **Model state with discriminated unions:** Represent mutually exclusive states as a tagged union instead of parallel optional booleans that allow impossible combinations.
3. **Derive types, do not duplicate:** Infer types from schemas (`z.infer<typeof Schema>`), ORM models, or function returns (`Awaited<ReturnType<typeof fn>>`) rather than maintaining parallel manual interfaces.
4. **Explicit module contracts:** Annotate parameter and return types on exported functions, custom hooks, and API handlers so inference drift cannot silently break callers.
5. **Respect `strictNullChecks`:** Handle `null` and `undefined` explicitly with narrowing or defaults instead of non-null assertions (`value!`).

## Bad vs. Good

```ts
// BAD: `any`, impossible boolean states, non-null assertion
interface FetchState {
  isLoading: boolean;
  isError: boolean;
  data?: any;
}
function getName(user?: { name: string }) {
  return user!.name;
}

// GOOD: Discriminated union, inferred schema type, explicit null handling
type FetchState<T> =
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "success"; data: T };

function getName(user: { name: string } | null | undefined): string {
  return user?.name ?? "Guest";
}
```

## Exceptions

- Low-level generic utilities or framework adapter wrappers may use constrained generics (`<T extends Record<string, unknown>>`) or `unknown`; only suppress with `// @ts-expect-error <reason>` (never `@ts-ignore`) when a third-party `.d.ts` file is demonstrably wrong.
