# FinGrow Desktop — AI Handoff & Setup Prompt

You are helping a developer set up and run **FinGrow Desktop** (Tauri v2 + Next.js 16 + React 19 + TypeScript) from this extracted folder, or merge these updated source files into an existing older backup of `desktop/`.

## 1. If Merging Into an Existing `desktop/` Folder
Replace all source, config, and test files from this archive into the target `desktop/` directory, **preserving** only local `.env` / `node_modules/` if present, and **removing** any stale `src/lib/` or `CloudLinkModal` remnants if older files exist.

## 2. Fresh Setup & Run Commands
```powershell
cd desktop
pnpm install
pnpm typecheck
pnpm test
pnpm build:desktop
```

- `pnpm typecheck`: runs `tsc --noEmit --incremental false`
- `pnpm test`: runs the 12 portfolio assessment scenarios, 14 UI regression tests, and unit tests (including `../backend/sync-test-vectors.json` if `backend/` is present alongside `desktop/`)
- `pnpm build:desktop`: builds the static desktop bundle (`out/`)

## 3. Key Architecture & Recent Changes
- **Zero-Knowledge Encrypted Vault** (`src/lib/desktop-store.ts`): AES-256-GCM + PBKDF2-SHA-256 (`600,000` rounds) in IndexedDB. Stores `cloudSession`, `syncState` (`baseline`, `revision`, `tombstones`), and `valuationSnapshots` inside the encrypted vault.
- **Sync Protocol** (`src/lib/sync/sync-protocol.ts`, `src/lib/backend-client.ts`): 3-way merge with `__deleted` tombstones, metadata-only `documents` in snapshots, and out-of-snapshot encrypted document envelopes (`/v1/profiles/:id/documents`).
- **Auto-Lock**: 3-minute default (`['1', '3', '5', '10', '30']`).
- **UI & Auth** (`src/app/(frontend)/FinGrowApp.tsx`, `src/app/(frontend)/styles.css`, `src/app/(frontend)/desktop-actions.ts`): Subtle blue theme, 2FA login enforcement, Recovery Key + Email OTP reset, active device sessions, consent withdrawal, `/v1/auth/export`, and sync errors surfaced as minimal notifications.
