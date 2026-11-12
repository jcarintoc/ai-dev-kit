---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
description: Next.js App Router, React, TypeScript, TanStack Query, Tailwind, and shadcn/ui standards
---

# Next.js & React Standards

- Default to React Server Components in `app/`; add `"use client"` only at the smallest leaf components that need browser APIs, hooks, or event handlers.
- Keep TypeScript strict: avoid `any`, type component props and API responses explicitly, and validate external inputs with Zod.
- Use TanStack Query for client-side server state caching, mutations, and invalidation instead of manual `useEffect` fetch boilerplate.
- Style with Tailwind CSS utility classes and reuse existing `shadcn/ui` primitives (`components/ui/`) before building custom controls.
- Co-locate loading (`loading.tsx`), error (`error.tsx`), and empty states with App Router segments; use Next.js `Image` and `Link` for media and internal navigation.
