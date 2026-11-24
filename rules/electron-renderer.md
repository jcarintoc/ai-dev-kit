---
trigger: glob
globs: ["src/renderer/**", "renderer/**", "**/vite.renderer.config.*", "**/vite.config.*"]
description: Electron renderer isolation, routing over file://, local asset bundling, and IPC cleanup rules
---

# Electron Renderer Rules

## Core Constraints

1. **Keep React Electron-agnostic:** Treat `src/renderer/` like an untrusted browser tab. Never import `electron` or Node built-ins (`fs`, `path`, `child_process`, `os`, `node:*`) in renderer code—communicate solely through `window.api.*`.
2. **Enforce the boundary with ESLint:** Back up the import ban with an ESLint `no-restricted-imports` rule on `src/renderer/**` blocking `electron` and Node core modules so violations fail deterministically.
3. **Avoid `BrowserRouter` over `file://`:** Production Electron builds load static HTML from disk; use `HashRouter` (or a custom `app://` protocol handler with SPA fallback) so deep route refreshes do not 404.
4. **Bundle all assets locally:** Set `base: './'` in the renderer Vite config, import images/fonts through the bundler instead of `/public/...` root paths, and never depend on external CDNs for first paint.
5. **Clean up IPC event listeners:** Every `window.api.on*` subscription inside `useEffect` must invoke and return the unsubscribe callback on unmount to prevent listener leaks.

## Bad vs. Good

```tsx
// BAD: Node import in React + BrowserRouter + leaked IPC listener
import fs from "node:fs";
import { BrowserRouter } from "react-router-dom";

useEffect(() => {
  window.api.onSyncStatus(setStatus);
}, []);

// GOOD: Pure renderer via typed preload API + HashRouter + cleanup
import { HashRouter } from "react-router-dom";

useEffect(() => {
  return window.api.onSyncStatus(setStatus);
}, []);
```

## Exceptions

- `src/main/`, `src/preload/`, and Electron Forge/Vite build config files (`electron.vite.config.*`, `forge.config.*`) may import `electron` and Node modules.
