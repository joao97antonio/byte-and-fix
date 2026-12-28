# Byte & Fix — Web rewrite

The browser-native rewrite of Byte & Fix. The original Godot project remains at the repository root and is intentionally untouched.

## Stack

- TypeScript, Vite and semantic HTML/CSS
- Zod for runtime validation of external content
- IndexedDB via idb for local save data
- Vitest for automated tests
- ESLint and Prettier for code quality

## Requirements

- Node.js 22 or newer
- npm

## Development

```bash
cd web
npm install
npm run dev
```

## Quality checks

```bash
npm test
npm run lint
npm run format:check
npm run build
```

## Architecture rules

- Domain and application code must not depend on the DOM or browser storage.
- Presentation code sends user intent to application use cases; it does not implement gameplay rules.
- Infrastructure implements persistence and content-loading details behind application-facing contracts.
- Static game content is validated at runtime before it enters the application.
- Keep the Godot implementation as the historical reference until the web rewrite reaches feature parity.

## Current scope

This is the foundation scaffold. It establishes the application shell, typed event bus, small observable store, session creation use case, content validation, and IndexedDB save repository. Gameplay systems will be rebuilt incrementally in subsequent milestones.
