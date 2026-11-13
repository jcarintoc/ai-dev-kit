---
trigger: glob
globs: ["**/*.tsx", "**/*.jsx"]
description: React component decomposition, colocation, prop design, and state placement rules
---

# Component Architecture Rules

## Core Constraints

1. **Separate UI primitives from feature components:** Keep reusable, domain-agnostic primitives in `components/ui/` and business/domain components co-located with their route or feature directory (`features/<name>/` or `app/<route>/_components/`).
2. **Lift state only as high as needed:** Keep ephemeral UI state (dropdown open, draft text) local; use URL search params for shareable filters/tabs/pagination; use TanStack Query (or Server Components) for server state.
3. **Avoid boolean prop explosion:** Prefer composition (`children`, slot props, compound components) or a single `variant` union over accumulating 5+ boolean flags (`isCompact`, `isPrimary`, `hideHeader`, `showFooter`).
4. **Keep render bodies declarative:** Move heavy filtering, sorting, and data transforms into pure helpers or hooks outside JSX so component return statements remain easy to scan.
5. **Split oversized components early:** When a component exceeds ~200–250 lines or mixes data orchestration with multiple sub-views, extract focused child components or a custom hook.

## Bad vs. Good

```tsx
// BAD: Boolean flag explosion + inline data transform inside JSX
<UserCard isCompact isHighlighted hideAvatar showActions />

// GOOD: Variant + explicit composition slots
<Card variant="compact" highlighted>
  <CardHeader>{user.name}</CardHeader>
  <CardActions onEdit={handleEdit} />
</Card>
```

## Exceptions

- Controlled form wrapper components that adapt a UI library primitive (`Input`, `Select`) may forward standard HTML/ARIA props (`disabled`, `required`, `readOnly`) without needing slot composition.
