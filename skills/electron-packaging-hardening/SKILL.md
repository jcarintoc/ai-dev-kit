---
name: electron-packaging-hardening
description: Audits and configures Electron production security, CSP splitting, Electron Fuses, native module ABI rebuilding, router/asset fixes, code signing, and auto-update setup. Use when preparing an Electron + React app for release, configuring Electron Forge or electron-builder, fixing packaged blank screens or BrowserRouter 404s, rebuilding native addons like better-sqlite3, or hardening BrowserWindow and CSP settings. Do not use for routine React UI edits or adding single IPC endpoints.
---

# Electron Packaging & Security Hardening Workflow

Prepare an Electron + React application for production distribution so it stays locked down, loads assets reliably offline, and passes OS security gates.

Before editing build or packaging configs, consult `references/hardening-checklist.md` for Forge vs. `electron-builder` trade-offs, CSP header templates, `@electron/fuses` flags, and verification scripts.

## Step 1: Audit Window, Navigation & Instance Defaults (`src/main/`)

1. Verify every `BrowserWindow` enforces `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, and `webSecurity: true`.
2. Register `app.requestSingleInstanceLock()` early in Main so launching a second instance (or deep link) focuses the existing window instead of corrupting local DB/config files.
3. Attach `will-navigate` and `setWindowOpenHandler` listeners on created WebContents to deny unexpected origins/popups.
4. Validate external URLs with `new URL(url)` and allowlist `https:` before calling `shell.openExternal(url)`.

## Step 2: Configure Split Dev/Prod CSP & Offline Asset Loading

1. Split Content Security Policy between development (allowing Vite HMR) and production (strict `default-src 'self'; script-src 'self'`, no `unsafe-eval`, no wildcard `connect-src`).
2. Confirm renderer Vite config sets `base: './'` and imports fonts/images through the bundler (no `/public/...` root paths or external CDNs for first paint).
3. Confirm React routing uses `HashRouter` or a custom `app://` protocol handler with SPA fallback—never `BrowserRouter` over `file://`.
4. Lazy-load heavy Main modules inside the handlers/services that need them and code-split secondary React routes for fast cold start.

## Step 3: Handle Native Modules & Electron Fuses

1. If using C++/Rust native addons (e.g., `better-sqlite3`), configure `@electron/rebuild` (or packager native hooks) against Electron's exact Node ABI and unpack `.node` binaries via `asarUnpack`.
2. Before code signing, configure `@electron/fuses` to:
   - Disable `RunAsNode` and `EnableNodeCliInspectArguments`
   - Enable `EnableEmbeddedAsarIntegrityValidation` and `OnlyLoadAppFromAsar`
3. Verify the Electron version is within the latest three supported stable major releases.

## Step 4: Configure Signing, Auto-Updates & Clean-Machine Verification

1. Ensure code signing credentials/entitlements are wired for macOS Gatekeeper / notarization and Windows SmartScreen.
2. Confirm auto-update feeds require HTTPS and signature verification before applying updates.
3. Build the actual distributable package and smoke-test the installed binary on a clean machine (or clean VM/user profile) rather than relying on `npm run dev`.

## Troubleshooting

- **Packaged app shows a blank white screen**
  - **Cause:** Absolute asset URLs (`/assets/...`) failed over `file://`, or `BrowserRouter` failed to match a deep route path.
  - **Solution:** Set `base: './'` in renderer Vite config, import static assets via ES imports, and switch to `HashRouter` or a custom `app://` protocol.
- **Native module error (`NODE_MODULE_VERSION` mismatch or `dlopen` failure in `.asar`)**
  - **Cause:** Native `.node` binary was compiled for system Node rather than Electron's ABI, or remains packed inside `app.asar`.
  - **Solution:** Rebuild against Electron with `@electron/rebuild` and add `**/*.node` (or the native module directory) to `asarUnpack`.
