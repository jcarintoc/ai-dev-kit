# Zod Reusability & Correctness Patterns

## 1. Reusable Base -> Create / Update / Query Composition

```ts
import { z } from "zod";

// Shared primitive atoms (schemas/common.schema.ts)
export const NonEmptyNameSchema = z.string().trim().min(2).max(80);
export const OptionalUrlSchema = z.preprocess(
  (v) => (typeof v === "string" && v.trim() === "" ? undefined : v),
  z.string().trim().url().optional(),
);

// Domain schemas (schemas/project.schema.ts)
export const ProjectBaseSchema = z.object({
  id: z.string().uuid(),
  name: NonEmptyNameSchema,
  homepageUrl: OptionalUrlSchema,
  visibility: z.enum(["private", "public"]),
  createdAt: z.string().datetime(),
});

export const CreateProjectSchema = ProjectBaseSchema.pick({
  name: true,
  homepageUrl: true,
  visibility: true,
});

export const UpdateProjectSchema = CreateProjectSchema.partial().refine(
  (data) => Object.keys(data).length > 0,
  { message: "Provide at least one field to update" },
);

export type CreateProjectInput = z.infer<typeof CreateProjectSchema>;
export type UpdateProjectInput = z.infer<typeof UpdateProjectSchema>;
```

## 2. Safe Query-Param & Form Coercion (Avoiding `"" -> 0` and `"false" -> true`)

```ts
// BAD: z.coerce.number() turns "" into 0; z.coerce.boolean() turns "false" into true
const BadQuery = z.object({
  page: z.coerce.number().int().min(1).default(1),
  active: z.coerce.boolean().optional(),
});

// GOOD: Empty string stays undefined (triggers .default(1)); explicit string-to-boolean
const optionalPositiveInt = (fallback: number) =>
  z.preprocess(
    (v) => (v === "" || v === null || v === undefined ? undefined : v),
    z.coerce.number().int().min(1).max(100).default(fallback),
  );

export const StringBooleanSchema = z
  .enum(["true", "false"])
  .transform((v) => v === "true");

export const ListQuerySchema = z.object({
  page: optionalPositiveInt(1),
  limit: optionalPositiveInt(20),
  active: StringBooleanSchema.optional(),
});
```

## 3. Cross-Field `superRefine` with Explicit `path`

```ts
export const DateRangeSchema = z
  .object({
    startDate: z.coerce.date(),
    endDate: z.coerce.date(),
  })
  .superRefine((data, ctx) => {
    if (data.endDate < data.startDate) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom, // Use "custom" in Zod v4
        path: ["endDate"],
        message: "End date must be on or after start date",
      });
    }
  });
```

## 4. Discriminated Union Instead of Optional Bags

```ts
export const NotificationChannelSchema = z.discriminatedUnion("type", [
  z.object({ type: z.literal("email"), email: z.string().trim().email() }),
  z.object({ type: z.literal("webhook"), url: z.string().trim().url() }),
]);
```

## 5. Environment Validation (`src/lib/env.ts`)

```ts
const EnvSchema = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  DATABASE_URL: z.string().min(1),
});

export const env = EnvSchema.parse(process.env);
```

## 6. Zod v3 vs. Zod v4 Quick Differences

| Feature | Zod v3 | Zod v4 |
| :--- | :--- | :--- |
| String formats | `z.string().email()`, `.url()`, `.uuid()` | `z.email()`, `z.url()`, `z.uuid()` |
| Flatten error | `parsed.error.flatten()` | `z.flattenError(parsed.error)` |
| String boolean | `z.enum(["true", "false"]).transform(...)` | `z.stringbool()` |
| Custom issue code | `z.ZodIssueCode.custom` | `"custom"` |
