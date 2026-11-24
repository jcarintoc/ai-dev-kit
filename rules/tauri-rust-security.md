---
trigger: glob
globs: ["src-tauri/**/*.rs", "src-tauri/capabilities/**", "src-tauri/tauri.conf.json", "src-tauri/Cargo.toml", "src-tauri/build.rs"]
description: Tauri v2 Rust backend architecture, async/mutex safety, IPC primitives, and capability security rules
---

# Tauri v2 Rust & Security Rules

## Core Constraints

1. **Keep `main.rs` minimal and isolate `core/`:** Put app setup in `src-tauri/src/lib.rs` (`#[cfg_attr(mobile, tauri::mobile_entry_point)]`), keep `commands/` thin, and keep pure business logic in `core/` decoupled from `tauri::AppHandle` so `cargo test` runs fast.
2. **Return structured errors and choose the right IPC primitive:** Return `Result<T, AppError>` (`thiserror` + `serde::Serialize`, never `Result<T, String>`). Use `tauri::ipc::Channel` for streaming progress, `tauri::ipc::Response` (or `convertFileSrc()`) for binary blobs—never JSON `Vec<u8>`.
3. **Never block the main or Tokio thread:** Mark I/O or slow commands `async fn`, wrap blocking work (`std::fs`, `rusqlite`, heavy CPU) in `tokio::task::spawn_blocking`, and never hold a `std::sync::MutexGuard` across `.await`.
4. **Enforce Tauri v2 Capabilities & path safety:** Split capabilities by window label in `src-tauri/capabilities/`, never grant `fs:allow-read` on `**` (use `$APPDATA/**` or `$DOCUMENT/**`), and resolve/canonicalize any frontend path arguments in Rust.
5. **Keep CSP strict & handle CORS in Rust:** Define a strict `csp` in `tauri.conf.json`; route third-party or local daemon calls through `tauri-plugin-http` or a Rust command instead of weakening web security.

## Bad vs. Good

```rust
// BAD: Blocks Tokio worker, holds std::sync::Mutex across await, returns String
#[tauri::command]
pub async fn load(path: String, state: State<'_, Mutex<AppState>>) -> Result<Vec<u8>, String> {
    let guard = state.lock().unwrap();
    let bytes = std::fs::read(&path).map_err(|e| e.to_string())?;
    some_async_call(&guard).await;
    Ok(bytes)
}

// GOOD: spawn_blocking + drop lock before await + AppError + Response
#[tauri::command]
pub async fn load(path: String) -> Result<tauri::ipc::Response, AppError> {
    let safe_path = resolve_allowed_path(&path)?;
    let bytes = tokio::task::spawn_blocking(move || std::fs::read(safe_path))
        .await
        .map_err(|e| AppError::Io(e.to_string()))??;
    Ok(tauri::ipc::Response::new(bytes))
}
```

## Exceptions

- Trivial, in-memory synchronous commands that perform zero disk/network I/O and no heavy CPU work may omit `async`.
