---
name: db-migration
description: Plans and reviews database schema changes and migrations for zero-downtime safety, data integrity, and rollback readiness. Use when the user asks to "write a migration", "alter table", "change schema", "add column or index", or "review database migration".
---

# Safe Database Migrations

Design schema changes so existing application instances stay compatible during deployment and data is never corrupted or locked unexpectedly.

## Workflow

1. **Inspect current schema and migration tooling**
   - Locate existing migrations, ORM schema files (Prisma, Drizzle, Alembic, SQLAlchemy, raw SQL), and target database engine (Postgres, MySQL, SQLite).
   - Check how migrations run in CI/CD and whether old application code runs concurrently during rollout.

2. **Check safety & zero-downtime rules**
   - **Use expand-and-contract for breaking changes:**
     - Never rename or drop a column/table while running code still reads or writes it.
     - Instead: add new column/table -> backfill in batches -> deploy code reading/writing new shape -> drop old column/table in a later release.
   - **Avoid long table locks:**
     - Adding a nullable column without a volatile default is fast; adding `NOT NULL` with backfill or altering column types can lock writes.
     - In Postgres, create indexes with `CONCURRENTLY` (outside transactions) on large tables.
     - Add foreign keys or `CHECK` constraints as `NOT VALID`, then `VALIDATE CONSTRAINT` separately when safe.
   - **Backfills & data safety:**
     - Batch large updates (e.g., 1,000–10,000 rows per batch) instead of a single unbounded `UPDATE`.
     - Verify idempotency so a partially failed migration can be retried safely.

3. **Provide migration deliverables**
   - Forward migration (`up`) and explicit rollback strategy (`down` or corrective steps if data loss makes automatic `down` unsafe).
   - Pre-migration / post-migration verification queries (row counts, null checks, constraint checks).
   - Explicit deployment ordering notes when code + schema changes must ship in separate steps.
