---
name: stripe
description: Guides Stripe checkout, subscriptions, webhook signature verification, and idempotent billing workflows. Use when implementing Stripe payments, webhooks, customer portals, or subscription state sync.
---

# Stripe

Build reliable, tamper-proof billing flows with verified webhooks and idempotent state updates.

## Checkout & Server Authority

- Derive prices, plans, quantities, and discounts on the server from trusted product/price IDs; never trust client-submitted amounts or plan status.
- Never grant entitlements solely from a client redirect (`success_url`); treat webhooks (or verified server-side retrieval + webhook reconciliation) as the source of truth.
- Pass `idempotencyKey` on payment/checkout/subscription creation requests when retries are possible.

## Webhooks & State Sync

- Verify every incoming webhook with `stripe.webhooks.constructEvent(rawBody, signature, webhookSecret)` using the **raw request body** (not pre-parsed JSON).
- Handle duplicate deliveries idempotently: store processed `event.id` values or use upsert/state-machine guards so replayed webhooks do not double-provision.
- Return `2xx` promptly after verification/enqueuing; log and alert on unhandled failures without exposing internal secrets.

## Security & Testing

- Keep `STRIPE_SECRET_KEY` and `STRIPE_WEBHOOK_SECRET` strictly server-side.
- Test webhook flows locally with Stripe CLI (`stripe listen --forward-to ...`) and cover signature failure, duplicate event delivery, and cancellation/past-due states.
