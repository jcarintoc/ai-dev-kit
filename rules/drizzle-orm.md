---
trigger: glob
globs: ["**/db/**", "**/schema/**", "**/drizzle/**", "**/*.schema.ts", "drizzle.config.*"]
description: Drizzle ORM schema modularity, inferred types, safe queries, transactions, and Drizzle Kit migration rules
---

# Drizzle ORM & Drizzle Kit Rules

## Core Constraints

1. **Split schemas by domain:** Place tables in domain-scoped files (`db/schema/users.ts`, `db/schema/orders.ts`) and re-export them from a thin `db/schema/index.ts`—never dump all tables into one monolithic `schema.ts`.
2. **Infer types from schema:** Use `typeof table.$inferSelect` and `typeof table.$inferInsert` (or `drizzle-zod` schemas for boundary input validation) instead of duplicating hand-written TypeScript interfaces.
3. **Select explicitly & parameterize all SQL:** Use Drizzle operators (`eq`, `and`, `inArray`) or `sql` tagged templates—never interpolate user input into `sql.raw()`. Select explicit columns on user-facing queries so secrets (`passwordHash`, tokens) are never leaked, and index every foreign key and frequent filter column.
4. **Use `tx` inside `db.transaction(...)`:** Wrap multi-step writes in `await db.transaction(async (tx) => ...)` and run every query inside the callback against `tx`, never the outer `db` client.
5. **Never `drizzle-kit push` to production:** Generate versioned SQL migrations (`drizzle-kit generate`), review the generated SQL, and apply via `drizzle-kit migrate`. Never edit already-applied migration files.

## Bad vs. Good

```ts
// BAD: Uses outer `db` inside transaction, selects all columns, interpolates raw SQL
await db.transaction(async () => {
  await db.insert(orders).values(input);
  await db.execute(sql.raw(`UPDATE accounts SET balance = balance - ${amount}`));
});

// GOOD: Uses `tx`, parameterized sql template, explicit returning columns
await db.transaction(async (tx) => {
  const [order] = await tx
    .insert(orders)
    .values(input)
    .returning({ id: orders.id, totalCents: orders.totalCents });
  await tx
    .update(accounts)
    .set({ balanceCents: sql`${accounts.balanceCents} - ${order.totalCents}` })
    .where(eq(accounts.userId, userId));
});
```

## Exceptions

- `drizzle-kit push` is acceptable only against disposable local dev databases during rapid prototyping before the first production migration is cut.
