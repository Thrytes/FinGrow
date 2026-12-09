# FinGrow Desktop

FinGrow Desktop is a privacy-focused, local-first personal finance workspace built with Tauri v2, Next.js 16, React 19, TypeScript, and WebCrypto AES-256-GCM.

## Vault & Zero-Knowledge Sync Architecture

- **Encrypted Local Vault**: Account records, financial transactions, investments, valuation snapshots, sync session metadata, merge baselines/tombstones, and document bytes are encrypted in IndexedDB using a PBKDF2-SHA-256 (`600,000` rounds) derived AES-256-GCM key. Raw master passwords are never persisted to disk or sent to servers in cloud sync payloads.
- **Auto-Lock**: Defaults to **3 minutes** of inactivity (`[1, 3, 5, 10, 30]` min selectable in Settings) and drops in-memory vault keys immediately on lock.
- **Zero-Knowledge Multi-Device Sync**: Syncs via `../backend/SYNC_PROTOCOL.md` using persisted encrypted baselines and `__deleted` tombstones, optimistic revision checks (`409` merge retries), and visible topbar sync error reporting.
- **Out-of-Snapshot Document Storage**: Snapshots carry document metadata only; document payloads are encrypted individually (`encryptedEnvelope`) and stored via `/v1/profiles/:id/documents`.
- **Auth, 2FA & Recovery**: Enforces 2FA (TOTP, Email OTP, 10 backup codes) at login, supports token rotation and per-device session revocation (`GET /v1/auth/sessions`, `DELETE /v1/auth/sessions/:id`), consent withdrawal (`POST /v1/auth/consent/withdraw`), full account export (`GET /v1/auth/export`), and Recovery Key + Email OTP password reset that preserves prior encrypted snapshots.

## Development & Verification

```powershell
pnpm install
pnpm typecheck
pnpm test
pnpm build:desktop
```

`pnpm test` executes the 12 portfolio assessment scenarios, 14 UI regression checks, and unit tests including the shared `../backend/sync-test-vectors.json` sync vectors.
