# Electron IPC Bridge Templates & Hard Checks

## 1. Shared Contract & Zod Validation (`src/shared/ipc.ts`)

```ts
import { z } from "zod";

export const IPC_CHANNELS = {
  CONFIG_READ: "config:read",
  CONFIG_UPDATE: "config:update",
  SYNC_STATUS: "sync:status",
} as const;

export const AppConfigSchema = z.object({
  theme: z.enum(["light", "dark"]),
});

export type AppConfig = z.infer<typeof AppConfigSchema>;
export type SyncStatus = "idle" | "syncing";

export interface DesktopApi {
  readConfig: () => Promise<AppConfig>;
  updateConfig: (input: AppConfig) => Promise<AppConfig>;
  onSyncStatus: (cb: (status: SyncStatus) => void) => () => void;
}
```

## 2. Main Process Sender Check & Handler (`src/main/ipc/config.ts`)

```ts
import { ipcMain, type WebFrameMain } from "electron";
import { AppConfigSchema, IPC_CHANNELS } from "../../shared/ipc";

function assertTrustedSender(frame: WebFrameMain | null): void {
  if (!frame) throw new Error("Missing IPC sender frame");
  const url = new URL(frame.url);
  const isDev = Boolean(process.env.VITE_DEV_SERVER_URL);
  const allowed = isDev
    ? frame.url.startsWith(process.env.VITE_DEV_SERVER_URL!)
    : url.protocol === "file:" || url.protocol === "app:";

  if (!allowed) {
    throw new Error(`Blocked untrusted IPC origin: ${url.origin}`);
  }
}

export function registerConfigIpc(): void {
  ipcMain.handle(IPC_CHANNELS.CONFIG_READ, async (event) => {
    assertTrustedSender(event.senderFrame);
    return { theme: "dark" as const };
  });

  ipcMain.handle(IPC_CHANNELS.CONFIG_UPDATE, async (event, rawInput: unknown) => {
    assertTrustedSender(event.senderFrame);
    const parsed = AppConfigSchema.safeParse(rawInput);
    if (!parsed.success) {
      throw new Error("Invalid configuration payload");
    }
    return parsed.data;
  });
}
```

## 3. Preload Bridge (`src/preload/index.ts`)

```ts
import { contextBridge, ipcRenderer, type IpcRendererEvent } from "electron";
import {
  IPC_CHANNELS,
  type AppConfig,
  type DesktopApi,
  type SyncStatus,
} from "../shared/ipc";

const api: DesktopApi = {
  readConfig: () => ipcRenderer.invoke(IPC_CHANNELS.CONFIG_READ),
  updateConfig: (input: AppConfig) =>
    ipcRenderer.invoke(IPC_CHANNELS.CONFIG_UPDATE, input),
  onSyncStatus: (cb) => {
    const handler = (_event: IpcRendererEvent, status: SyncStatus) => cb(status);
    ipcRenderer.on(IPC_CHANNELS.SYNC_STATUS, handler);
    return () => ipcRenderer.removeListener(IPC_CHANNELS.SYNC_STATUS, handler);
  },
};

contextBridge.exposeInMainWorld("api", api);
```

## 4. Renderer Global Typing (`src/renderer/global.d.ts`)

```ts
import type { DesktopApi } from "../shared/ipc";

declare global {
  interface Window {
    api: DesktopApi;
  }
}

export {};
```

## 5. Hard Check: ESLint Renderer Import Guard (`eslint.config.mjs`)

Back up the Electron boundary deterministically so Node/Electron imports in React fail lint immediately:

```js
export default [
  {
    files: ["src/renderer/**/*.{ts,tsx,js,jsx}"],
    rules: {
      "no-restricted-imports": [
        "error",
        {
          patterns: [
            { group: ["electron", "electron/*"], message: "Use window.api.* via src/preload/ instead of importing electron in renderer." },
            { group: ["node:*", "fs", "fs/*", "path", "os", "child_process", "crypto", "net", "http", "https"], message: "Node modules are forbidden in src/renderer/." },
          ],
        },
      ],
    },
  },
];
```
