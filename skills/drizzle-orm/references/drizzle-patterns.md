# Drizzle ORM & Drizzle Kit Patterns (PostgreSQL & SQLite)

## 1. `drizzle.config.ts`

PostgreSQL (`pg` / `postgres` / Supabase / Neon):

```ts
import { defineConfig } from "drizzle-kit";

export default defineConfig({
  dialect: "postgresql",
  schema: "./src/db/schema",
  out: "./drizzle",
  dbCredentials: {
    url: process.env.DIRECT_URL ?? process.env.DATABASE_URL!,
  },
  strict: true,
  verbose: true,
});
```

SQLite (`better-sqlite3` / local Electron or Tauri backend):

```ts
import { defineConfig } from "drizzle-kit";

export default defineConfig({
  dialect: "sqlite",
  schema: "./src/db/schema",
  out: "./drizzle",
  dbCredentials: {
    url: process.env.DATABASE_URL ?? "./data/app.db",
  },
});
```

## 2. Dev/Serverless-Safe DB Singleton (`src/db/index.ts`)

```ts
import { drizzle } from "drizzle-orm/postgres-js";
import postgres from "postgres";
import * as schema from "./schema";

const globalForDb = globalThis as unknown as {
  pgClient?: ReturnType<typeof postgres>;
};

const client =
  globalForDb.pgClient ??
  postgres(process.env.DATABASE_URL!, { prepare: false }); // prepare: false for PgBouncer/Supabase Transaction Pooler

if (process.env.NODE_ENV !== "production") {
  globalForDb.pgClient = client;
}

export const db = drizzle(client, { schema });
```

## 3. Modular Domain Schemas (`src/db/schema/`)

`src/db/schema/users.ts`:

```ts
import { pgTable, text, timestamp, uuid } from "drizzle-orm/pg-core";

export const users = pgTable("users", {
  id: uuid("id").defaultRandom().primaryKey(),
  email: text("email").notNull().unique(),
  displayName: text("display_name").notNull(),
  passwordHash: text("password_hash").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
});

export type User = typeof users.$inferSelect;
export type NewUser = typeof users.$inferInsert;
```

`src/db/schema/orders.ts` (indexed FK + Drizzle relations):

```ts
import { index, integer, pgTable, text, timestamp, uuid } from "drizzle-orm/pg-core";
import { relations } from "drizzle-orm";
import { users } from "./users";

export const orders = pgTable(
  "orders",
  {
    id: uuid("id").defaultRandom().primaryKey(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    status: text("status", { enum: ["pending", "paid", "canceled"] })
      .notNull()
      .default("pending"),
    totalCents: integer("total_cents").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => [
    index("orders_user_id_idx").on(table.userId),
    index("orders_created_at_idx").on(table.createdAt),
  ],
);

export const ordersRelations = relations(orders, ({ one }) => ({
  user: one(users, { fields: [orders.userId], references: [users.id] }),
}));

export type Order = typeof orders.$inferSelect;
```

`src/db/schema/index.ts` (thin barrel only):

```ts
export * from "./users";
export * from "./orders";
```

*(For SQLite, use `sqliteTable`, `text`, `integer` from `drizzle-orm/sqlite-core` with `integer("created_at", { mode: "timestamp_ms" })`.)*

## 4. Boundary Validation with `drizzle-zod`

```ts
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod";
import { orders } from "../db/schema/orders";

export const CreateOrderInputSchema = createInsertSchema(orders, {
  totalCents: (schema) => schema.int().positive(),
}).pick({
  totalCents: true,
});

export type CreateOrderInput = z.infer<typeof CreateOrderInputSchema>;
```

## 5. Transactions, Idempotent Upserts & Cursor Pagination

```ts
import { and, desc, eq, lt, sql } from "drizzle-orm";
import { db } from "../db";
import { orders, users } from "../db/schema";

// Explicit safe columns (omits passwordHash)
export async function getPublicUser(userId: string) {
  const [user] = await db
    .select({ id: users.id, email: users.email, displayName: users.displayName })
    .from(users)
    .where(eq(users.id, userId))
    .limit(1);
  return user ?? null;
}

// Cursor pagination
export async function listUserOrders(userId: string, cursorDate?: Date, limit = 20) {
  const conditions = cursorDate
    ? and(eq(orders.userId, userId), lt(orders.createdAt, cursorDate))
    : eq(orders.userId, userId);

  return db
    .select()
    .from(orders)
    .where(conditions)
    .orderBy(desc(orders.createdAt))
    .limit(limit);
}

// Idempotent upsert
export async function upsertUserEmail(id: string, email: string, displayName: string, passwordHash: string) {
  return db
    .insert(users)
    .values({ id, email, displayName, passwordHash })
    .onConflictDoUpdate({
      target: users.id,
      set: { email, displayName, createdAt: sql`${users.createdAt}` },
    })
    .returning({ id: users.id, email: users.email, displayName: users.displayName });
}
```

## 6. Drizzle Kit CLI Cheatsheet

| Command | When to Use |
| :--- | :--- |
| `npx drizzle-kit generate` | Generate a new versioned SQL migration after editing `src/db/schema/*` |
| `npx drizzle-kit migrate` | Apply pending versioned migrations (staging, CI, production) |
| `npx drizzle-kit check` | Verify migration journal & snapshot consistency in CI |
| `npx drizzle-kit studio` | Inspect local database tables in the browser |
| `npx drizzle-kit push` | **Local disposable dev DBs only** — never run against production |
