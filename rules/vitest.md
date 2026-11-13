---
trigger: glob
globs: ["**/*.test.ts", "**/*.test.tsx", "**/*.spec.ts", "**/*.spec.tsx", "**/vitest.config.*"]
description: Vitest unit/integration test structure, mocking discipline, and assertion standards
---

# Vitest Testing Rules

## Core Constraints

1. **Test behavior and contracts, not implementation details:** Assert on return values, thrown errors, state transitions, and observable side effects rather than internal private helpers or exact call counts of internal functions.
2. **Mock only external boundaries:** Only mock network calls, third-party SDKs, clocks/timers (`vi.useFakeTimers()`), or filesystem/database boundaries (`vi.mock`, `vi.spyOn`). Never mock the unit under test.
3. **Isolate test state completely:** Call `vi.restoreAllMocks()` / `vi.clearAllMocks()` in `afterEach` (or enable `restoreMocks: true` in `vitest.config.*`) and pair `vi.useFakeTimers()` with `vi.useRealTimers()` so tests never leak state across files or orderings.
4. **Cover happy, edge, and failure paths:** Every test suite should verify normal success, empty/boundary inputs, and error handling—never just a single happy-path assertion.

## Bad vs. Good

```ts
// BAD: Mocks the function being tested and leaves spies/timers leaking
vi.spyOn(pricing, "calculateTotal").mockReturnValue(100);
it("returns total", () => {
  expect(pricing.calculateTotal([])).toBe(100);
});

// GOOD: Tests real logic, isolates mocks/timers, covers edge & failure cases
describe("calculateTotal", () => {
  afterEach(() => vi.restoreAllMocks());

  it("applies percentage discount and rounds to cents", () => {
    expect(calculateTotal([{ priceCents: 1999, qty: 2 }], { discountPct: 10 })).toBe(3598);
  });

  it("returns 0 for an empty cart", () => {
    expect(calculateTotal([])).toBe(0);
  });

  it("throws on negative quantity", () => {
    expect(() => calculateTotal([{ priceCents: 500, qty: -1 }])).toThrow(/quantity/i);
  });
});
```

## Exceptions

- Avoid `toMatchSnapshot()` on large objects or DOM trees where small unrelated changes cause blind snapshot updates; prefer explicit assertions or small `toMatchInlineSnapshot()`.
