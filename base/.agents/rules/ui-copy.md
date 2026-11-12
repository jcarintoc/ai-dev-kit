---
trigger: glob
globs: ["**/*.tsx", "**/*.jsx", "**/*.html"]
description: Human-centered UI microcopy and user-facing text standards
---

# UI Copy & User-Facing Text

Write all UI labels, empty states, alerts, notifications, and error messages from the end user's perspective.

- **Avoid engineering jargon:** Never expose internal terms like `hash`, `checksum`, `payload`, `endpoint`, `DB`, `database`, `thread`, `parsed`, `serialized`, `local instance`, or raw HTTP codes in user-facing copy.
- **Describe outcomes, not mechanics:** State what happened and what the user can do next rather than how the backend, network, or database processed the request.
- **Keep hierarchy crisp:**
  - **Badge (1–3 words):** Current state (e.g., `Saved`, `Offline`, `Ready`).
  - **Title (3–6 words):** Primary event or subject.
  - **Subtitle (1–2 sentences):** Helpful next step without repeating the title.
  - **Action (2–4 words):** Verb-first CTA focused on the outcome (e.g., `Download PDF`, `Retry sync`).
- **Use a calm, neutral tone:** Avoid dramatic guarantees or alarming system phrasing.
