---
trigger: glob
globs: ["**/*.ts", "**/*.tsx", "app.json", "app.config.*"]
description: Expo + React Native architecture, Expo Router, native SDK compatibility, and TypeScript standards
---

# Expo & React Native Standards

- **Use Expo Router & thin screens:** Keep route files in `app/` focused on navigation/layout; move business logic, API clients, and state into `src/` or `features/`.
- **Keep native dependencies aligned:** Install Expo and React Native packages with `npx expo install` (never mismatched raw `npm install` versions) and prefer official Expo SDK modules over unmaintained community packages.
- **No browser-only DOM APIs in native code:** Never use `document`, `window.localStorage`, or HTML tags (`<div>`, `<span>`) in native components; use React Native primitives (`View`, `Text`, `Pressable`), `expo-secure-store` / `expo-sqlite`, and `.web.tsx` / `.native.tsx` or `Platform.select` for platform differences.
- **Keep TypeScript strict & validate boundaries:** Avoid `any`, validate API payloads and `EXPO_PUBLIC_*` env vars with Zod, and never put private secrets in `EXPO_PUBLIC_*` variables.
- **Handle native UX properly:** Respect safe areas (`SafeAreaView` / `useSafeAreaInsets`), keyboard avoidance, and list virtualization (`FlashList` / `FlatList`) for dynamic collections.
