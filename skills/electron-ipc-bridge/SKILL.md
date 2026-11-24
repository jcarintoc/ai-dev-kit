---
name: electron-ipc-bridge
description: Scaffolds and updates type-safe Electron IPC channels across src/shared/, src/main/, src/preload/, and React hooks in src/renderer/ with Zod validation, senderFrame checks, and unsubscribe cleanups. Use when adding a new Electron IPC endpoint, exposing native OS/filesystem/SQLite capabilities to React, wiring Main-to-Renderer push events, or enforcing ESLint renderer boundary checks. Do not use for standard web-only React API calls or Electron packaging/fuses/code-signing tasks.
---

# Electron IPC Bridge Workflow

Add or modify an Electron desktop capability end to end while preserving the three-layer security boundary (`src/main/`, `src/preload/`, `src/renderer/`, `src/shared/`).

Before writing code, consult `references/ipc-templates.md` for copy-ready TypeScript contracts, `senderFrame` validation helpers, and the ESLint boundary rule.

## Step 1: Define the Shared Contract & Schema (`src/shared/`)

1. Add the channel constant and Zod payload/response schema in `src/shared/` (never import `electron` or Node modules in `src/shared/`).
2. Add the narrow method signature to the `DesktopApi` interface.
3. For Main-to-Renderer events, declare the callback parameter types and ensure the method returns an unsubscribe function `() => void`.

## Step 2: Implement the Validated Main Handler (`src/main/`)

1. Register an async `ipcMain.handle(channel, ...)` handler—never `ipcMain.on` with `sendSync`.
2. At the top of the handler, verify `event.senderFrame` belongs to an allowed app origin (local dev server URL in dev, `file:` or `app:` scheme in production).
3. Parse incoming arguments with `Schema.safeParse(...)` and return/throw structured errors without leaking raw internal paths or stack traces.
4. Use `fs/promises` for file access; offload CPU-heavy work or heavy local DB queries to `utilityProcess` or `worker_threads`.
5. If multiple windows can open, keep durable state in Main and broadcast change events to active `BrowserWindow` instances.

## Step 3: Expose the Narrow Preload Bridge (`src/preload/`)

1. Add one explicit wrapper method per operation on the object passed to `contextBridge.exposeInMainWorld("api", api)`.
2. Never expose raw `ipcRenderer.send`, `ipcRenderer.invoke`, or `ipcRenderer.on`.
3. For push events, bind a named listener function and return `() => ipcRenderer.removeListener(channel, handler)`.

## Step 4: Wire Types & React Consumption (`src/renderer/`)

1. Ensure `src/renderer/global.d.ts` augments `Window` with `api: DesktopApi`.
2. Wrap `window.api.*` calls in TanStack Query (`useQuery` / `useMutation`) instead of manual `useEffect` fetch state.
3. For `window.api.on*` subscriptions, return the unsubscribe callback directly from `useEffect`.

## Step 5: Verify Deterministically

1. Run TypeScript typecheck across Main, Preload, Shared, and Renderer (`npm run typecheck` or `tsc --noEmit`).
2. Run ESLint to confirm `src/renderer/**` has zero `electron` or Node core imports (see the `no-restricted-imports` snippet in `references/ipc-templates.md`).
3. Run Vitest unit tests on React components by mocking `window.api`—no Electron runtime needed to test UI behavior.

## Troubleshooting

- **Error: `window.api` is `undefined` in Renderer**
  - **Cause:** `preload` script path is wrong in `BrowserWindow` `webPreferences.preload`, `contextIsolation` is false, or the preload bundle failed to compile.
  - **Solution:** Verify `webPreferences.preload` points to the built `.js`/`.mjs` preload file and check Main startup logs for preload load errors.
- **Error: IPC channel fails after hot reload or duplicate events fire**
  - **Cause:** `ipcMain.handle` registered twice without `ipcMain.removeHandler`, or React `useEffect` did not return the preload unsubscribe callback.
  - **Solution:** Register Main IPC handlers once during app bootstrap (not per window unless cleaned up) and always return the cleanup function from `on*` bridge methods.
