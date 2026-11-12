---
trigger: glob
globs: ["**/*.ts", "**/*.js"]
description: Node.js and Express API architecture, validation, and error handling
---

# Node.js & Express Standards

- Structure routes using Router -> Controller -> Service layers; keep business logic out of route handlers.
- Validate all incoming `req.body`, `req.query`, and `req.params` using Zod schemas via middleware.
- Pass async errors to centralized error-handling middleware (`next(err)`) or use an async wrapper.
- Never return raw stack traces or database driver errors in HTTP responses.
