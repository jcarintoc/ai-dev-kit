---
trigger: always_on
description: Domain-scoped file organization preventing monolithic catch-all files like service.ts or utils.ts
---

# Modular File Separation

## Core Constraints

1. **One domain per file:** Separate services, API clients, hooks, schemas, types, and repositories by domain or feature (e.g., `services/auth.service.ts`, `services/billing.service.ts` or `features/orders/orders.service.ts`). Never dump unrelated domains into a single catch-all `service.ts`, `api.ts`, `hooks.ts`, `types.ts`, or `utils.ts`.
2. **Split before adding a second domain:** Even when a file is small (<100 lines), create a new domain-specific file when introducing logic for a different resource or module rather than appending to an existing file.
3. **Keep shared utilities generic and focused:** Place only truly cross-cutting, domain-agnostic helpers in shared folders (e.g., `lib/http.ts`, `lib/format-date.ts`, `lib/env.ts`)—never a single `utils.ts` junk drawer.
4. **Keep `index.ts` files thin:** Use `index.ts` only for intentional public re-exports; never put business logic inside barrel files or create circular re-exports.
5. **Decompose growing single-domain files:** When a single-domain file approaches ~250–300 lines, split it by sub-responsibility (e.g., `billing.queries.ts`, `billing.mutations.ts`, `billing.schemas.ts`).

## Bad vs. Good

```text
// BAD: Multiple unrelated domains in one catch-all file
src/
└── services/
    └── service.ts          # login(), createInvoice(), updateProfile(), sendEmail()

// GOOD: One focused file per domain (or co-located per feature)
src/
└── services/
    ├── auth.service.ts     # login(), logout(), refreshSession()
    ├── billing.service.ts  # createInvoice(), cancelSubscription()
    └── profile.service.ts  # getProfile(), updateProfile()
```

## Exceptions

- Tiny single-domain scripts, prototypes, or config files do not need artificial sub-folders.
- When working in an existing codebase, match its established domain naming style (e.g., `services/auth.ts` vs. `services/auth.service.ts` vs. `features/auth/service.ts`) rather than renaming unrelated files.
