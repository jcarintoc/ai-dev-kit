---
trigger: glob
globs: ["**/*.test.tsx", "**/*.spec.tsx"]
description: React Testing Library accessible queries, userEvent interactions, and async assertions
---

# React Testing Library Rules

## Core Constraints

1. **Query by accessibility role first:** Follow RTL query priority—prefer `getByRole`, `getByLabelText`, `getByPlaceholderText`, and `getByText` (how real users and assistive tech find controls). Use `getByTestId` only as a last resort when no accessible role or label exists.
2. **Use `userEvent` over `fireEvent`:** Initialize `const user = userEvent.setup()` per test and drive interactions with `await user.click(...)`, `await user.type(...)`, or `await user.keyboard(...)` so realistic focus, blur, and keyboard events fire.
3. **Await async UI changes with `findBy*`:** Use `await screen.findByRole(...)` or `waitFor(...)` for asynchronous rendering instead of `setTimeout` sleeps or manual `act()` wrappers.
4. **Use `queryBy*` only for absence assertions:** Use `expect(screen.queryByRole("alert")).not.toBeInTheDocument()` when asserting an element is absent; use `getBy*` / `findBy*` whenever the element should exist.

## Bad vs. Good

```tsx
// BAD: Fragile testid + fireEvent + manual sleep/act
const { getByTestId } = render(<LoginForm />);
fireEvent.change(getByTestId("email-input"), { target: { value: "a@b.com" } });
fireEvent.click(getByTestId("submit-btn"));

// GOOD: Semantic role/label queries, userEvent, and async findBy*
const user = userEvent.setup();
render(<LoginForm />);
await user.type(screen.getByLabelText(/email/i), "a@b.com");
await user.click(screen.getByRole("button", { name: /sign in/i }));
expect(await screen.findByRole("status")).toHaveTextContent(/welcome/i);
expect(screen.queryByRole("alert")).not.toBeInTheDocument();
```

## Exceptions

- When testing `disabled` states or complex third-party portals that do not expose standard labels, inspect the rendered ARIA tree (`screen.logTestingPlaygroundURL()` or `debug()`) before falling back to `getByTestId`.
