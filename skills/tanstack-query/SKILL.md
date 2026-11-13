---
name: tanstack-query
description: Guides TanStack Query data fetching, query key factories, mutations, cache invalidation, and SSR hydration. Use when writing useQuery, useMutation, queryOptions, or React Query cache updates.
---

# TanStack Query

Keep server state predictable with centralized query keys, typed fetchers, and explicit invalidation.

## Query Keys & Options

- Define centralized `queryOptions` / query key factories per feature (e.g., `userKeys.detail(id)`) instead of scattering inline string arrays.
- Include every variable used inside `queryFn` (filters, pagination, IDs) in the `queryKey` so cache entries stay isolated.
- Keep `queryFn` strictly typed and throw on non-OK HTTP responses so TanStack Query transitions into `error` state properly.

## Mutations & Cache Updates

- Always invalidate affected queries (`queryClient.invalidateQueries({ queryKey })`) or update cache deterministically in `onSuccess` / `onSettled`.
- For optimistic updates (`onMutate`), cancel in-flight queries, snapshot previous cache data, return context, and roll back cleanly in `onError`.

## Server & UX Integration

- Configure a sensible default `staleTime` on the `QueryClient` and create a fresh `QueryClient` per request on the server (never share a module-level `QueryClient` across SSR requests).
- Handle `isPending`, `isError`, and empty data states explicitly in UI components.
