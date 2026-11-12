---
trigger: glob
globs: ["**/*.py"]
description: Python, FastAPI async routes, Pydantic v2, dependency injection, and pytest standards
---

# Python & FastAPI Standards

- Define request/response schemas with Pydantic v2 (`BaseModel`, `ConfigDict`, `Field`) and explicit `response_model` annotations on routes.
- Use `Depends()` for database sessions, authentication, and shared request-scoped dependencies; keep business logic in service modules rather than route functions.
- Prefer `async def` endpoints with async I/O drivers; never block the event loop with synchronous network or heavy disk calls (offload sync dependencies via `def` routes or threadpool).
- Return structured `HTTPException` responses with explicit status codes; never leak raw tracebacks or database errors.
- Write `pytest` tests using `httpx.AsyncClient` / `TestClient` covering happy paths, validation failures, and auth boundaries.
