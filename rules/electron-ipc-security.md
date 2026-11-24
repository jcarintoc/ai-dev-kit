---
trigger: glob
globs: ["src/main/**", "src/preload/**", "src/shared/**", "main/**", "preload/**", "electron/**"]
description: Electron Main/Preload security defaults, type-safe IPC boundaries, and non-blocking event loop rules
---

# Electron Main, Preload & IPC Security Rules

## Core Constraints

1. **Lock down `BrowserWindow` `webPreferences`:** Always set `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, and `webSecurity: true` on every window.
2. **Never expose raw `ipcRenderer`:** Never pass `ipcRenderer.send`, `ipcRenderer.invoke`, or `ipcRenderer.on` directly through `contextBridge`. Expose one narrow, typed wrapper per operation in `src/preload/`, returning an unsubscribe callback for event listeners.
3. **Validate all IPC inputs in Main:** Treat every IPC argument from Renderer as untrusted—parse payloads with Zod (or equivalent schema) and check `event.senderFrame` before performing privileged work.
4. **Never block Main or Renderer:** Use async `ipcRenderer.invoke` / `ipcMain.handle` (never `sendSync`) and `fs/promises` (never `*Sync` in Main). Offload CPU-heavy parsing or heavy SQLite work to `utilityProcess` or `worker_threads`.
5. **Guard navigation, external URLs, and single instance:** Intercept `will-navigate` and `setWindowOpenHandler`, allowlist `https:` after `new URL(url)` before calling `shell.openExternal`, and call `app.requestSingleInstanceLock()` at startup.

## Bad vs. Good

```ts
// BAD: Raw ipcRenderer exposure + unvalidated handler + sendSync
contextBridge.exposeInMainWorld("ipc", { invoke: ipcRenderer.invoke });
const data = ipcRenderer.sendSync("config:read");

// GOOD: Narrow typed bridge + validated async handler
contextBridge.exposeInMainWorld("api", {
  readConfig: () => ipcRenderer.invoke("config:read"),
});

ipcMain.handle("config:read", async (event) => {
  assertTrustedSender(event.senderFrame);
  return readConfigFromDisk();
});
```

## Exceptions

- Synchronous initialization calls strictly required before creating the first window during cold start (e.g., reading a tiny boot flag) are acceptable only if measured and never triggered via IPC.
