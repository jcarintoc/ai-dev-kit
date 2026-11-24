# Electron Hardening & Packaging Reference

## 1. Build Stack Comparison

| Setup | Strengths | Trade-offs |
| :--- | :--- | :--- |
| **Electron Forge + Vite Plugin** | Official Electron toolchain (`--template=vite-typescript`), built-in `@electron/fuses`, signing, and makers. | Less opinionated React/Tailwind scaffolding; complex multi-target auto-update setups can feel verbose. |
| **electron-vite + electron-builder** | Fast Vite DX with `main`/`preload`/`renderer` targets, smooth Tailwind/`shadcn/ui` setup, flexible `electron-builder` updaters. | Smaller ecosystem than Forge; native addons and custom hooks need closer `electron-builder` config care. |

## 2. Split Dev vs. Production CSP (`src/main/`)

Apply strict CSP headers via `session.defaultSession.webRequest.onHeadersReceived` in production while relaxing only for Vite HMR during local development:

```ts
import { app, session } from "electron";

export function configureCsp(): void {
  const isDev = !app.isPackaged && Boolean(process.env.VITE_DEV_SERVER_URL);

  const csp = isDev
    ? "default-src 'self' 'unsafe-inline' http://localhost:* ws://localhost:*; img-src 'self' data: blob:;"
    : "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' https://api.example.com;";

  session.defaultSession.webRequest.onHeadersReceived((details, callback) => {
    callback({
      responseHeaders: {
        ...details.responseHeaders,
        "Content-Security-Policy": [csp],
      },
    });
  });
}
```

## 3. Navigation, Popup & External URL Guardrails

```ts
import { app, shell } from "electron";

app.on("web-contents-created", (_event, contents) => {
  contents.on("will-navigate", (event, targetUrl) => {
    const allowedDev = process.env.VITE_DEV_SERVER_URL;
    const isAllowed = allowedDev
      ? targetUrl.startsWith(allowedDev)
      : targetUrl.startsWith("file://") || targetUrl.startsWith("app://");
    if (!isAllowed) event.preventDefault();
  });

  contents.setWindowOpenHandler(({ url }) => {
    try {
      const parsed = new URL(url);
      if (parsed.protocol === "https:") {
        void shell.openExternal(parsed.toString());
      }
    } catch {
      // Ignore malformed URLs
    }
    return { action: "deny" };
  });
});
```

## 4. Electron Fuses Configuration (`@electron/fuses`)

Flip fuses before code signing (`@electron-forge/plugin-fuses` or `flipFuses` in an `afterPack` hook):

```ts
import { FuseV1Options, FuseVersion } from "@electron/fuses";

export const productionFuses = {
  version: FuseVersion.V1,
  [FuseV1Options.RunAsNode]: false,
  [FuseV1Options.EnableCookieEncryption]: true,
  [FuseV1Options.EnableNodeOptionsEnvironmentVariable]: false,
  [FuseV1Options.EnableNodeCliInspectArguments]: false,
  [FuseV1Options.EnableEmbeddedAsarIntegrityValidation]: true,
  [FuseV1Options.OnlyLoadAppFromAsar]: true,
};
```

## 5. Pre-Release Hard Checks

Run these checks before cutting a release:
- Verify `package.json` `electron` version is within the latest 3 stable major releases.
- Verify no `nodeIntegration: true`, `contextIsolation: false`, `sandbox: false`, or `webSecurity: false` exists in `src/main/`.
- Verify `base: './'` is present in renderer Vite config and `BrowserRouter` is not used over `file://`.
- Verify native addons (`*.node`) are configured in `asarUnpack` and rebuilt against Electron ABI.
- Build and launch the packaged app outside dev mode to verify cold start, routing refresh, IPC calls, and asset loading.
