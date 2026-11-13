---
name: supabase
description: Guides Supabase integration across Auth, Postgres Row Level Security (RLS), migrations, Storage, and server/client separation. Use when working with Supabase clients, RLS policies, auth middleware, Supabase SQL migrations, or Edge Functions.
---

# Supabase

Follow security-first patterns for Supabase Auth, Postgres RLS, and client separation.

## Client & Key Boundaries

- **Never expose `SUPABASE_SERVICE_ROLE_KEY` to client code** (`"use client"`, browser bundles, or `NEXT_PUBLIC_*` env vars). Use the anon/publishable key in browsers and SSR user-scoped clients.
- Use separate client helpers for browser, server components/routes (cookie-backed `@supabase/ssr`), and admin/service-role jobs.
- Always validate user identity on the server with `supabase.auth.getUser()` rather than trusting `getSession()` alone in server auth checks.

## Database & Row Level Security (RLS)

- Enable RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`) on every table in exposed schemas (`public`).
- Write explicit `SELECT`, `INSERT`, `UPDATE`, and `DELETE` policies scoped to `(select auth.uid())` (wrapped in `select` for query planner caching) and index policy filter columns.
- Put schema changes and RLS policies in versioned SQL migrations (`supabase/migrations/`) rather than ad-hoc dashboard edits.

## Queries & Storage

- Select only needed columns (`.select("id, name")`) instead of `.select("*")` on hot paths.
- Handle `{ data, error }` explicitly on every query and map Postgres/Auth errors to safe user-facing messages.
- Restrict Storage buckets with RLS policies on `storage.objects`; use signed URLs for private files.
