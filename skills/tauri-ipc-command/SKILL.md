---
name: tauri-ipc-command
description: Implements type-safe Tauri v2 IPC commands, tauri-specta bindings, streaming channels, binary responses, Strict-Mode-safe event hooks, and 3-tier tests across src-tauri/ and React. Use when adding a new Tauri command, automating Rust-to-TypeScript bindings with tauri-specta, streaming progress via Channel, returning binary data, wiring useTauriEvent, or mocking IPC in Vitest. Do not use for Electron IPC or Tauri capability/release packaging tasks.
---

# Tauri v2 IPC Command & Binding Workflow

Implement a Tauri v2 command, stream, or event end to end with compile-time Rust-to-TypeScript types (`tauri-specta`), non-blocking Rust execution, and isolated React integration.

Before writing code, consult `references/ipc-patterns.md` for `AppError`, `tauri-specta` command templates, `useTauriEvent`, `mockIPC` test patterns, and the ESLint boundary rule.

## Step 1: Model Business Logic & Errors in Rust (`src-tauri/src/`)

1. Put domain logic in `src-tauri/src/core/` with zero dependency on `tauri::AppHandle` so it can be unit tested directly with `cargo test`.
2. Define or reuse a tagged `AppError` enum in `src-tauri/src/error.rs` implementing `Debug`, `thiserror::Error`, `serde::Serialize`, and `specta::Type` (`#[serde(tag = "type", content = "message")]`).
3. Keep managed state in `state.rs` via `app.manage(Mutex::new(AppState::default()))` (Tauri wraps it in `Arc` internally). Never hold `std::sync::MutexGuard` across `.await`.

## Step 2: Implement the Command & Register Bindings (`commands/` & `lib.rs`)

1. Choose the right IPC primitive:
   - Request/response CRUD: `#[tauri::command]` + `#[specta::specta]` returning `Result<T, AppError>`
   - Ordered progress/stdout stream: `tauri::ipc::Channel<T>`
   - Large binary payload: `tauri::ipc::Response` (or `convertFileSrc()` via `asset://`)
   - Small lifecycle notices: `emit` / `listen`
2. Mark I/O or heavy commands `async fn` and wrap blocking calls (`std::fs`, `rusqlite`, hashing) in `tokio::task::spawn_blocking`.
3. Canonicalize and scope any file path inputs in Rust using `app.path()` helpers—never concatenate raw frontend strings into paths.
4. Register the command in `lib.rs` (and export `src/bindings.ts` via `tauri-specta` during debug builds).

## Step 3: Wrap & Consume Safely in React (`src/`)

1. Add a thin wrapper function in `src/services/` calling the generated `commands` from `src/bindings.ts` (never import `@tauri-apps/*` inside `src/components/`).
2. Expose data fetching and mutations to UI components through TanStack Query hooks in `src/hooks/`, invalidating affected queries on mutations or Rust events.
3. For Rust-to-React events, use a Strict-Mode-safe `useTauriEvent` hook (tracking `active` so unmounts before `listen()` resolves still call `fn()`).

## Step 4: Verify Across All 3 Tiers

1. Run `cargo test` in `src-tauri/` to verify `core/` logic and path/error validation.
2. Run `tsc --noEmit`, ESLint (enforcing `no-restricted-imports` on `src/components/**`), and `vitest run` using `@tauri-apps/api/mocks` (`mockIPC`, `clearMocks`).
3. Run `cargo clippy -- -D warnings` and `cargo fmt --check`.

## Troubleshooting

- **Error: Duplicate events or memory leak in `tauri dev`**
  - **Cause:** React 18/19 Strict Mode unmounts before the async `listen()` promise resolves, leaving the first listener registered.
  - **Solution:** Track `let active = true` inside `useEffect`, call `fn()` immediately inside `.then()` when `!active`, and call `unlisten?.()` in the cleanup return.
- **Error: `Send` compile error or deadlock in async Rust command**
  - **Cause:** A `std::sync::MutexGuard` is held across an `.await` point.
  - **Solution:** Clone the needed data and drop the guard inside an inner `{ ... }` scope before `.await`, or switch to `tokio::sync::Mutex`.
