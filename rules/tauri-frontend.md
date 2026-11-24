---
trigger: glob
globs: ["src/**", "vite.config.*", "index.html"]
description: Tauri v2 React frontend boundary, event listener cleanup, routing, and WebView UX rules
---

# Tauri React Frontend Rules

## Core Constraints

1. **Keep React components Tauri-agnostic:** Never import `@tauri-apps/*` inside `src/components/`. Route all Rust commands and Tauri plugins through `src/services/` (wrapping auto-generated `src/bindings.ts` from `tauri-specta`) and consume them via TanStack Query hooks in `src/hooks/`. Keep Zustand for client-only UI state.
2. **Enforce the boundary with ESLint:** Back up the component import ban with ESLint `no-restricted-imports` on `src/components/**` blocking `@tauri-apps/*` so boundary leaks fail deterministically.
3. **Use Vite + React SPA (not SSR frameworks):** Tauri serves static assets to system WebViews (`WKWebView`, `WebView2`, `WebKitGTK`). Use `HashRouter` or memory routing rather than browser history routing that breaks on deep reloads.
4. **Guard `listen()` against React Strict Mode leaks:** `listen()` returns `Promise<UnlistenFn>`. Always track an `active` flag in `useEffect` and invoke `unlisten()` if the component unmounts before the promise resolves.
5. **Adapt desktop UX & startup polish:** Respect platform differences (`Cmd` vs `Ctrl`, Finder vs Explorer via `@tauri-apps/plugin-os`), test CSS across WebKit and Chromium early, and call `getCurrentWindow().show()` after initial render when `visible: false` is set.

## Bad vs. Good

```tsx
// BAD: Direct Tauri import in UI component + leaked async listener
import { invoke } from "@tauri-apps/api/core";
import { listen } from "@tauri-apps/api/event";

useEffect(() => {
  listen("sync:done", onDone);
}, []);

// GOOD: Service/hook abstraction + Strict-Mode-safe event cleanup
useTauriEvent("sync:done", onDone); // checks active flag and calls fn() if unmounted
```

## Exceptions

- `src/services/` and dedicated bridge modules (`src/hooks/useTauriEvent.ts`) may import `@tauri-apps/*` and `src/bindings.ts`.
