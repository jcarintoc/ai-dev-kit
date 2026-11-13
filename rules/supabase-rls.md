---
trigger: glob
globs: ["**/*.sql", "**/supabase/**", "**/*.ts", "**/*.tsx"]
description: Supabase Row Level Security (RLS), SSR auth checks, and key separation rules
---

# Supabase & RLS Rules

## Core Constraints

1. **Enable RLS on every public table:** Every migration creating a table in `public` must immediately enable Row Level Security and define explicit `SELECT`, `INSERT`, `UPDATE`, and `DELETE` policies for the intended roles (`authenticated`, `anon`).
2. **Optimize `auth.uid()` and index policy columns:** Wrap `auth.uid()` and `auth.jwt()` in `(select auth.uid())` so Postgres evaluates it once per statement instead of per row, and add a B-tree index on columns referenced in `USING` / `WITH CHECK` (e.g., `user_id`, `org_id`).
3. **Verify users with `getUser()` on the server:** In Server Actions, Route Handlers, and middleware, always call `await supabase.auth.getUser()`—never trust `getSession()` for server-side authorization because session cookies are not revalidated against the Auth server.
4. **Strict key separation:** Never reference `SUPABASE_SERVICE_ROLE_KEY` in client components or `NEXT_PUBLIC_*` / `VITE_*` env vars; isolate service-role clients to server-only modules.

## Bad vs. Good

```sql
-- BAD: RLS missing or re-evaluates auth.uid() per row without an index
CREATE POLICY "read own notes" ON public.notes
  FOR SELECT USING (auth.uid() = user_id);

-- GOOD: RLS enabled, indexed filter column, initPlan-cached auth.uid()
ALTER TABLE public.notes ENABLE ROW LEVEL SECURITY;
CREATE INDEX IF NOT EXISTS notes_user_id_idx ON public.notes (user_id);

CREATE POLICY "read own notes" ON public.notes
  FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);
```

```ts
// BAD: Unverified cookie session on server
const { data: { session } } = await supabase.auth.getSession();

// GOOD: Server-verified user via Auth server
const { data: { user }, error } = await supabase.auth.getUser();
if (error || !user) return Response.json({ error: "Unauthorized" }, { status: 401 });
```

## Exceptions

- Intentionally public read tables (e.g., published catalog items) still need `ENABLE ROW LEVEL SECURITY` plus an explicit `FOR SELECT TO anon, authenticated USING (true)` policy so write operations remain locked down.
