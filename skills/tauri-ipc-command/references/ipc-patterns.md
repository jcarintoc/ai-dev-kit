# Tauri v2 IPC Patterns, Tests & Hard Checks

## 1. Unified Serializable Error (`src-tauri/src/error.rs`)

```rust
use serde::Serialize;
use specta::Type;
use thiserror::Error;

#[derive(Debug, Error, Serialize, Type)]
#[serde(tag = "type", content = "message")]
pub enum AppError {
    #[error("Record not found: {0}")]
    NotFound(String),
    #[error("Invalid input: {0}")]
    Validation(String),
    #[error("IO failure: {0}")]
    Io(String),
}
```

## 2. Non-Blocking Command with `tauri-specta` (`src-tauri/src/commands/files.rs`)

```rust
use crate::error::AppError;

#[tauri::command]
#[specta::specta]
pub async fn hash_large_file(path: String) -> Result<String, AppError> {
    let safe_path = crate::core::paths::canonicalize_in_app_dir(&path)?;
    tokio::task::spawn_blocking(move || crate::core::hash::compute_sha256(&safe_path))
        .await
        .map_err(|e| AppError::Io(e.to_string()))?
}
```

For large binary payloads, return `tauri::ipc::Response` instead of serializing `Vec<u8>` as JSON:

```rust
#[tauri::command]
pub async fn read_pdf_bytes(path: String) -> Result<tauri::ipc::Response, AppError> {
    let safe_path = crate::core::paths::canonicalize_in_app_dir(&path)?;
    let bytes = tokio::task::spawn_blocking(move || std::fs::read(&safe_path))
        .await
        .map_err(|e| AppError::Io(e.to_string()))?
        .map_err(|e| AppError::Io(e.to_string()))?;
    Ok(tauri::ipc::Response::new(bytes))
}
```

## 3. Strict-Mode-Safe Event Hook (`src/hooks/useTauriEvent.ts`)

```tsx
import { useEffect } from "react";
import { listen, type UnlistenFn } from "@tauri-apps/api/event";

export function useTauriEvent<T>(event: string, handler: (payload: T) => void) {
  useEffect(() => {
    let active = true;
    let unlisten: UnlistenFn | undefined;

    listen<T>(event, (e) => {
      if (active) handler(e.payload);
    }).then((fn) => {
      if (!active) {
        fn();
      } else {
        unlisten = fn;
      }
    });

    return () => {
      active = false;
      unlisten?.();
    };
  }, [event, handler]);
}
```

## 4. Mocking Tauri IPC in Vitest (`src/services/*.test.ts`)

```ts
import { afterEach, describe, expect, it } from "vitest";
import { clearMocks, mockIPC } from "@tauri-apps/api/mocks";
import { loadProfile } from "./profileService";

describe("profileService", () => {
  afterEach(() => {
    clearMocks();
  });

  it("loads user profile from Rust command", async () => {
    mockIPC((cmd) => {
      if (cmd === "load_profile") return { id: "1", name: "Ada" };
    });

    const profile = await loadProfile("1");
    expect(profile.name).toBe("Ada");
  });
});
```

## 5. Hard Check: ESLint Component Boundary Guard (`eslint.config.mjs`)

Prevent React components from bypassing `src/services/` and `src/bindings.ts`:

```js
export default [
  {
    files: ["src/components/**/*.{ts,tsx}"],
    rules: {
      "no-restricted-imports": [
        "error",
        {
          patterns: [
            {
              group: ["@tauri-apps/*"],
              message: "Import Tauri APIs in src/services/ or src/hooks/, not inside src/components/.",
            },
          ],
        },
      ],
    },
  },
];
```
