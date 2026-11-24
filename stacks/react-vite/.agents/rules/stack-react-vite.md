---
trigger: glob
globs: ["**/*.ts", "**/*.tsx", "**/vite.config.*"]
description: React + Vite SPA architecture, routing, env handling, TanStack Query, Tailwind, and shadcn/ui standards
---

# React + Vite Standards

- **Pure client SPA (no Next.js/SSR idioms):** Do not add `"use client"` / `"use server"` directives or `process.env` reads; access public client config via `import.meta.env.VITE_*` (validated at startup with Zod) and never put secrets in `VITE_*` variables.
- **Code-split routes & isolate API clients:** Use React Router or TanStack Router with `React.lazy()` + `Suspense` for secondary routes, and keep `fetch`/API clients in `src/lib/` or `src/services/` rather than inside components.
- **Keep TypeScript strict & validate boundaries:** Avoid `any`, type component props and API responses explicitly, and parse untrusted API payloads with Zod.
- **Use TanStack Query for server state:** Manage fetching, caching, loading/error states, and invalidation with TanStack Query instead of manual `useEffect` fetch boilerplate; keep ephemeral UI state local or in Zustand.
- **Style with Tailwind & `shadcn/ui`:** Reuse `components/ui/` primitives and semantic theme tokens before building custom UI controls.
- **Configure Vite cleanly:** Use Vite `server.proxy` in `vite.config.*` for local API development instead of hardcoding `localhost` ports in frontend code, and import static assets through ES imports when bundler hashing is needed.
