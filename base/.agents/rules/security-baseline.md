---
trigger: always_on
description: Baseline security rules for secrets, auth, and input validation
---

# Security Baseline

## Core Constraints

1. **Never leak secrets to clients:** Never expose private API keys, database connection strings, webhook secrets, or service-role keys in `NEXT_PUBLIC_*`, `VITE_*`, or client-imported modules.
2. **Never trust client identity or pricing:** Derive `userId`, roles, permissions, and prices on the server from verified session tokens or database records—never from `req.body`, query params, or custom headers.
3. **Enforce auth on every mutation:** Verify authentication and resource ownership at the start of every mutating API route, controller, or Server Action before touching data.
4. **Validate all external inputs:** Parse request bodies, query params, route params, webhook payloads, and environment variables with schema validation (`Zod` / `Pydantic`) at the boundary.
5. **Prevent injection & unsafe HTML:** Use parameterized queries/ORM bindings rather than string-interpolated SQL, and never pass unsanitized user content to `dangerouslySetInnerHTML`.

## Bad vs. Good

```ts
// BAD: Trusts client-supplied userId and price without auth or validation
export async function POST(req: Request) {
  const { userId, planPrice } = await req.json();
  await db.orders.create({ data: { userId, amount: planPrice } });
}

// GOOD: Verifies session, parses input, looks up authoritative price on server
export async function POST(req: Request) {
  const user = await getAuthenticatedUser();
  if (!user) return Response.json({ error: "Unauthorized" }, { status: 401 });

  const parsed = CreateOrderSchema.safeParse(await req.json());
  if (!parsed.success) return Response.json({ error: "Invalid input" }, { status: 400 });

  const plan = await db.plans.findUniqueOrThrow({ where: { id: parsed.data.planId } });
  await db.orders.create({ data: { userId: user.id, amount: plan.priceCents } });
}
```

## Exceptions

- Public webhooks (e.g., Stripe) do not have a user session; verify their cryptographic signature header against the raw request body using the server-only webhook secret instead.
