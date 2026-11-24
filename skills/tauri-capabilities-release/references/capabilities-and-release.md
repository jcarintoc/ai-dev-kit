# Tauri v2 Capabilities, Plugins & Release Reference

## 1. Per-Window Capability Example (`src-tauri/capabilities/main.json`)

```json
{
  "$schema": "../gen/schemas/desktop-schema.json",
  "identifier": "main-capability",
  "description": "Least-privilege capabilities for the main window",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "opener:default",
    {
      "identifier": "fs:allow-read-file",
      "allow": [{ "path": "$APPDATA/**" }],
      "deny": [{ "path": "$APPDATA/EBWebView/**" }]
    }
  ]
}
```

Notes:
- Window capabilities merge when a window matches multiple capability files.
- Deny rules always override allow rules.
- Restrict custom `#[tauri::command]` access for secondary/untrusted windows via `AppManifest` in `src-tauri/build.rs`.

## 2. Official Tauri v2 Plugins to Prefer Over Custom Rust Glue

| Need | Official Plugin |
| :--- | :--- |
| Key-value settings | `@tauri-apps/plugin-store` |
| Scoped file access | `@tauri-apps/plugin-fs` |
| Native file/save dialogs | `@tauri-apps/plugin-dialog` |
| Safe URL/file opening | `@tauri-apps/plugin-opener` |
| Save/restore window bounds | `@tauri-apps/plugin-window-state` |
| Single-instance lock | `@tauri-apps/plugin-single-instance` |
| OS notifications | `@tauri-apps/plugin-notification` |
| Signed auto-updates | `@tauri-apps/plugin-updater` |
| OS detection (`Cmd` vs `Ctrl`) | `@tauri-apps/plugin-os` |

## 3. Release Build Optimization (`src-tauri/Cargo.toml`)

```toml
[profile.release]
panic = "abort"
codegen-units = 1
lto = true
opt-level = "s"   # Optimize for binary size (use 3 for max CPU throughput)
strip = true
```

## 4. Startup White-Flash Prevention

In `src-tauri/tauri.conf.json`:
```json
{
  "app": {
    "windows": [
      {
        "label": "main",
        "visible": false
      }
    ]
  }
}
```

In `src/main.tsx` (after theme/first mount):
```ts
import { getCurrentWindow } from "@tauri-apps/api/window";
void getCurrentWindow().show();
```

## 5. Unified Quality Gate (`package.json`)

```json
{
  "scripts": {
    "check:ts": "tsc --noEmit && eslint . && vitest run",
    "check:rust": "cargo fmt --manifest-path src-tauri/Cargo.toml -- --check && cargo clippy --manifest-path src-tauri/Cargo.toml -- -D warnings && cargo test --manifest-path src-tauri/Cargo.toml",
    "check": "npm run check:ts && npm run check:rust"
  }
}
```
