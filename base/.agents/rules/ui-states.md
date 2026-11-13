---
trigger: glob
globs: ["**/*.tsx", "**/*.jsx", "**/*.vue", "**/*.svelte"]
description: Frontend state completeness, async submission guards, and theme token rules
---

# UI States & Interaction Completeness

## Core Constraints

1. **Handle all 4 view states:** Every data-driven view must handle **Loading** (skeleton/spinner), **Empty** (clear message + next action), **Error** (calm retry option), and **Success**.
2. **Guard async actions:** Disable submit/action buttons while a mutation is in flight (`disabled={isPending}`) and show a pending state to prevent duplicate requests.
3. **Use semantic theme tokens:** Use design-system or CSS variable tokens (`bg-background`, `text-foreground`, `text-muted-foreground`, `border-border`) instead of hardcoded hex/RGB colors (`#fff`, `bg-gray-900`) so light and dark themes stay consistent.
4. **Keep controls accessible:** Use native `<button type="button|submit">` and `<a>` elements instead of clickable `<div>`s, preserve visible `:focus-visible` rings, and add `aria-label` to icon-only buttons.

## Bad vs. Good

```tsx
// BAD: Crashes or flashes blank on loading/error/empty; clickable div; hardcoded color
export function ProjectList({ data }: { data?: Project[] }) {
  return (
    <div className="bg-[#ffffff]">
      {data?.map((p) => <div key={p.id} onClick={() => open(p.id)}>{p.name}</div>)}
    </div>
  );
}

// GOOD: Explicit 4-state handling, semantic tokens, native interactive elements
export function ProjectList({ status, projects, onRetry }: ProjectListProps) {
  if (status === "loading") return <ProjectListSkeleton />;
  if (status === "error") return <ErrorState message="Could not load projects." onRetry={onRetry} />;
  if (projects.length === 0) return <EmptyState title="No projects yet" actionLabel="Create project" />;

  return (
    <ul className="divide-y divide-border bg-background text-foreground">
      {projects.map((p) => (
        <li key={p.id}>
          <Link href={`/projects/${p.id}`} className="block py-2 focus-visible:outline-2">
            {p.name}
          </Link>
        </li>
      ))}
    </ul>
  );
}
```
