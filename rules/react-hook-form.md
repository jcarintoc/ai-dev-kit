---
trigger: glob
globs: ["**/*.tsx", "**/*.ts"]
description: React Hook Form with zodResolver, controlled inputs, and submission state rules
---

# React Hook Form Rules

## Core Constraints

1. **Pair with `zodResolver`:** Define a Zod schema for every form, infer the form type with `z.infer<typeof FormSchema>`, and pass `resolver: zodResolver(FormSchema)` to `useForm<FormValues>()`.
2. **Always initialize `defaultValues`:** Provide explicit defaults for every field (`""`, `false`, `[]`) so inputs never switch from uncontrolled to controlled and `reset()` behaves predictably.
3. **Use `register` for native inputs, `Controller` for custom UI primitives:** Use `{...form.register("email")}` on native `<input>` / `<textarea>`, and `<Controller>` (or `shadcn/ui` `<FormField>`) for Radix / custom Select, Switch, Checkbox, and DatePicker components.
4. **Surface validation & server errors accessibly:** Bind `aria-invalid={Boolean(error)}` and `aria-describedby`, route server-side failures via `form.setError("field" | "root", { message })`, and disable submit while `form.formState.isSubmitting` is true.

## Bad vs. Good

```tsx
// BAD: Missing defaultValues, untyped values, no pending guard or server error handling
const form = useForm();
return <button type="submit">Save</button>;

// GOOD: Schema-typed form, explicit defaultValues, accessible error + pending guard
const ProfileSchema = z.object({ name: z.string().trim().min(1, "Name is required") });
type ProfileValues = z.infer<typeof ProfileSchema>;

const form = useForm<ProfileValues>({
  resolver: zodResolver(ProfileSchema),
  defaultValues: { name: initialName ?? "" },
});

async function onSubmit(values: ProfileValues) {
  const res = await updateProfile(values);
  if (!res.ok) form.setError("root", { message: res.error });
}
```

## Exceptions

- Simple single-input search bars or filter toggles that immediately update URL query params do not need `react-hook-form`; reserve it for stateful multi-field or validated forms.
