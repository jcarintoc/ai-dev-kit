---
name: tauri-capabilities-release
description: Configures and audits Tauri v2 per-window capabilities, filesystem/HTTP scopes, strict CSP, official plugins, updater signing, release Cargo profile, startup polish, and unified Rust + TypeScript quality checks. Use when configuring src-tauri/capabilities/, restricting commands per window, fixing CORS or updater signing, optimizing Cargo.toml release builds, preventing startup white flash, or preparing a Tauri v2 app for production. Do not use for routine React UI styling or adding individual IPC commands.
---

# Tauri v2 Capabilities, Hardening & Release Workflow

Lock down Tauri v2 permissions per window, replace custom OS boilerplate with official plugins, optimize release builds, and run the unified Rust + TypeScript quality gate.

Before editing capabilities or build files, consult `references/capabilities-and-release.md` for capability templates, plugin recommendations, `[profile.release]` settings, and the unified check script.

## Step 1: Lock Down Capabilities & Scopes (`src-tauri/capabilities/`)

1. Split capability JSON/TOML files by window label (e.g., `main.json`, `settings.json`)—never grant broad permissions across all windows, remembering that matching capabilities merge as a union.
2. If you have secondary/lower-privilege or remote-content windows, restrict which custom `#[tauri::command]` handlers each window can invoke via `AppManifest` in `build.rs`.
3. Scope filesystem permissions strictly to `$APPDATA/**` or `$DOCUMENT/**` (never `**`), and add explicit deny rules for sensitive directories like WebView data folders.
4. Set an explicit `csp` in `tauri.conf.json` and avoid `dangerousRemoteDomainIpcAccess`.
5. Solve CORS errors from `tauri://localhost` or `http://tauri.localhost` by routing calls through `tauri-plugin-http` or a Rust `reqwest` command—never weaken web security.

## Step 2: Adopt Official Tauri v2 Plugins & Startup Polish

1. Check `@tauri-apps/plugin-*` before writing custom Rust glue (`store`, `fs`, `dialog`, `opener`, `window-state`, `single-instance`, `notification`, `updater`, `os`).
2. Prevent startup white flash by setting `"visible": false` on the main window in `tauri.conf.json` and calling `getCurrentWindow().show()` from React once initial theme/hydration finishes.

## Step 3: Optimize Release Profile & Updater Signing (`src-tauri/`)

1. Configure `[profile.release]` in `src-tauri/Cargo.toml` (`panic = "abort"`, `codegen-units = 1`, `lto = true`, `opt-level = "s"`, `strip = true`).
2. Keep the updater private signing key strictly in CI/environment secrets (never committed to git) and store only the public key in `tauri.conf.json`.

## Step 4: Run the Unified Quality Gate

Run the combined frontend + Rust gate before commits or release tags:
`tsc --noEmit && eslint . && vitest run && cargo fmt --check && cargo clippy -- -D warnings && cargo test`

## Troubleshooting

- **Error: Production requests fail with CORS errors under `tauri://localhost`**
  - **Cause:** WebView enforces browser CORS against external APIs or local daemons from `tauri://localhost` / `http://tauri.localhost`.
  - **Solution:** Move the request into `tauri-plugin-http` or a Rust `reqwest` command rather than disabling web security.
- **Error: Window flashes white before dark theme renders**
  - **Cause:** Tauri displays the native window before React mounts and applies the theme class.
  - **Solution:** Set `"visible": false` on the window in `tauri.conf.json` and call `await getCurrentWindow().show()` after initial render.
