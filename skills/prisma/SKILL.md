---
name: prisma
description: Guides Prisma ORM schema design, safe migrations, typed queries, and connection management. Use when editing schema.prisma, writing Prisma migrations, debugging N+1 queries, or configuring PrismaClient.
---

# Prisma

Write predictable, strictly typed Prisma schemas and queries with safe migration hygiene.

## Client & Connections

- Reuse a single `PrismaClient` instance in development (via `globalThis` singleton) so hot reloads do not exhaust database connections.
- Use pooled connection URLs (`DATABASE_URL`) for runtime queries and direct URLs (`DIRECT_URL`) for migrations in serverless environments.

## Schema & Migrations

- Keep `schema.prisma` explicit: define `@@index` on foreign keys and frequent filter/sort columns, use `@map` / `@@map` for snake_case SQL naming if needed.
- Never edit already-applied migration files; create a new migration (`prisma migrate dev` locally, `prisma migrate deploy` in CI/prod).
- Follow expand-and-contract steps before dropping or renaming columns used by running code.

## Query Safety & Performance

- Use `select` or tightly scoped `include` to avoid over-fetching sensitive fields (such as password hashes or tokens).
- Avoid N+1 loops: batch reads with `in`, `include`, or joins, and wrap multi-write invariants in `prisma.$transaction(...)`.
- Catch `Prisma.PrismaClientKnownRequestError` (e.g., `P2002` unique violation, `P2025` record not found) and translate to clean domain/HTTP errors.
