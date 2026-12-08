---
name: drizzle-orm
description: Guides Drizzle ORM schema architecture, serverless DB clients, typed queries, transactions, drizzle-zod validation, and safe Drizzle Kit migrations across PostgreSQL and SQLite. Use when designing Drizzle tables or relations, configuring drizzle.config.ts, writing complex queries/upserts/transactions, generating or applying drizzle-kit migrations, or debugging connection pools and schema drift. Do not use for Prisma or Python SQLAlchemy/Alembic tasks.
---

# Drizzle ORM & Drizzle Kit Workflow

Design modular, strictly typed Drizzle schemas and safe, versioned database migrations without connection leaks or query bugs.

Before authoring schemas, DB clients, or migrations, consult `references/drizzle-patterns.md` for `drizzle.config.ts`, `globalThis` singleton, domain schema, `drizzle-zod`, transaction/upsert, and Drizzle Kit CLI templates.

## Step 1: Inspect Dialect, Driver & Config

1. Check `package.json` and `drizzle.config.*` to identify the dialect (`postgresql` vs. `sqlite`), driver (`postgres`, `pg`, `@neondatabase/serverless`, `better-sqlite3`, `@libsql/client`), and schema directory path.
2. Confirm runtime queries use a singleton DB client (`globalThis` guard in dev/serverless) and pooled `DATABASE_URL`, while migrations use a direct connection URL when required by the host (e.g., Supabase/Neon poolers).

## Step 2: Structure Modular Schemas & Relations

1. Create one schema file per domain (`src/db/schema/users.ts`, `src/db/schema/orders.ts`) and re-export from a thin `src/db/schema/index.ts`.
2. Define explicit foreign keys (`references(() => ...)`), `notNull()` constraints, timestamps (`defaultNow()`), and B-tree indexes on foreign keys and frequent filter/sort columns.
3. Export inferred types (`typeof table.$inferSelect` / `$inferInsert`) and derive API/form input schemas with `drizzle-zod` (`createInsertSchema` / `createSelectSchema`) rather than duplicating interfaces.

## Step 3: Write Safe Queries, Upserts & Transactions

1. Select explicit columns on user-facing endpoints so sensitive fields (`passwordHash`, secret tokens) are never returned.
2. Use Drizzle operators (`eq`, `and`, `inArray`, `desc`) or parameterized `sql\`...\`` templates—never interpolate user input into `sql.raw()`.
3. Prevent N+1 queries by using relational queries (`db.query.*` with explicit `columns` and `with`) or batched `inArray(...)` joins.
4. Wrap multi-write invariants in `await db.transaction(async (tx) => ...)` and execute every statement inside the callback on `tx`.
5. Use `.onConflictDoUpdate(...)` / `.onConflictDoNothing(...)` for idempotent upserts and cursor/keyset pagination on large tables.

## Step 4: Run Safe Drizzle Kit Migrations

1. Generate versioned SQL files with `npx drizzle-kit generate` and inspect the generated SQL in `drizzle/` before applying—watch for destructive `DROP` statements or unintended renames.
2. For breaking column drops or renames in production, follow expand-and-contract across separate releases.
3. Apply migrations with `npx drizzle-kit migrate` (or Drizzle's runtime `migrate()`), never `drizzle-kit push` in production, and never edit an already-applied migration SQL file.
4. Run `npx drizzle-kit check` in CI to verify migration snapshot consistency.

## Troubleshooting

- **Error: Too many database connections in dev (`next dev` / Vite HMR)**
  - **Cause:** Each hot reload creates a new `pg.Pool` or `postgres()` client instance.
  - **Solution:** Cache the client on `globalThis` in non-production environments (see `references/drizzle-patterns.md`).
- **Error: `drizzle-kit generate` misses new tables or generates empty migrations**
  - **Cause:** `schema` in `drizzle.config.ts` points to a single file instead of `./src/db/schema` (or the new table was not re-exported from `src/db/schema/index.ts`).
  - **Solution:** Point `schema: "./src/db/schema"` in `drizzle.config.ts` and ensure every domain schema file is exported.
