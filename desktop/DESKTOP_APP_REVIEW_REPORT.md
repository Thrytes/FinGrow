# FinGrow Desktop App Review Report

Review date: 26 November 2026
Scope: `D:\codes\FinGrow\desktop` only. The managed web app, mobile app, and backend implementation were not audited. Backend endpoints are described only as dependencies called by the desktop client.

## Executive summary

FinGrow Desktop is a Tauri 2 shell around a statically bundled React application. It has a local-first encrypted vault: accounts, transactions, holdings, plans, split records, preferences, and document bytes are stored on the device in IndexedDB, encrypted with AES-256-GCM using a key derived from the user password via PBKDF2. The app opens locked on restart, initializes local storage before showing the application, and keeps much financial UI/calculation work in the desktop renderer.

Investment support is more than a placeholder UI: users can create holdings, record buy/sell/SIP/dividend transactions, import a broker/CAS report through a backend endpoint, refresh quotes through a backend endpoint, and see local cost/current value and P&L. However, the inspected code does not yet implement a durable dated valuation series or connect quote observations to the portfolio-health return/drawdown inputs. A separate Twelve Data adapter exists but has no call sites in the inspected desktop source. Thus it should not be represented as the live quote implementation.

There is a significant documentation/code mismatch around cloud sync. The Nov 19 verification note says cloud linking and remote sync are unavailable, but the current desktop source contains snapshot GET/PUT sync and the UI calls it on startup/reconnect/edits. At the same time, the desktop cloud-link action currently records a local linked flag after a health check, without authenticating the supplied password. This requires reconciliation and end-to-end verification before describing sync as production-ready.

## 1. Desktop build and runtime

- `src/desktop-entry.tsx` is the standalone application entry. It initializes the local store, shows a “Preparing encrypted storage” screen while that runs, handles initialization errors, then passes the stored snapshot into `FinGrowApp`.
- The desktop renderer listens for local store change events and network reconnection, and attempts background cloud sync at startup and every 30 seconds.
- `scripts/build-desktop.mjs` uses esbuild to bundle the React entry as a static IIFE, compiles the CSS, copies static assets, and writes `out/index.html`. It redirects the app’s `./actions` import to `desktop-actions.ts` and aliases Next navigation to a desktop router shim. This is the key isolation point between desktop actions and the managed web server actions.
- The build embeds the configured FinGrow backend base URL (defaulting to `https://fingrow-backend-thrytes.vercel.app`). The source has a Twelve Data API-key lookup but the builder does not define `TWELVEDATA_API_KEY`.
- `src-tauri/tauri.conf.json` configures a 1280×820 decorated-by-app window (native decorations disabled), a minimum size of 960×640, bundled installers, and a CSP allowing the FinGrow backend, Twelve Data, and local development endpoints. Tauri runs the static `out` bundle; it does not itself implement investment calculations or backend API behavior.

## 2. Local storage, privacy, and offline operation

`src/lib/desktop-store.ts` owns the local vault. It uses IndexedDB database `fingrow-desktop-vaults`, 600,000 PBKDF2 iterations, and an AES-GCM encrypted vault record. Decrypted state is held in memory after unlock. The store includes users/profiles, accounts, cards, transactions, plans, split groups, document metadata/bytes, investments, and investment transactions. Documents have a 10 MiB desktop-side maximum. Mutations are validated and persisted locally before a sync event is emitted.

This means the ordinary ledger and portfolio summaries are designed to be available offline. Market search, quote refresh, AI insights, backend document scanning, report import, and any genuinely remote sync require connectivity. The local vault and backend access are separate concerns; successfully opening the vault does not prove cloud connection or successful sync.

## 3. Investment feature: what desktop users can do

### Holdings

The Grow/Investments screen accepts stocks, mutual funds, ETFs, gold, and bonds. A holding stores profile, symbol, name, asset type, exchange, currency, optional mutual-fund scheme code, quantity, average buy price, current price, source label, quote timestamp, optional SIP amount/day, and bond coupon/maturity/payout metadata. The holdings and transactions are part of the encrypted local snapshot.

Creating a holding is a local mutation. It creates an initial transaction (buy, or SIP if a SIP amount was given), sets current price to the entered current price or average buy price, and labels the source as manual. There is no market request as part of this local entry path.

### Trades and transaction history

Users can record buy, sell, SIP, or dividend transactions with quantity, price, date, and note. Buys/SIPs update quantity and weighted average cost locally; sells reduce quantity and reject a quantity larger than the held quantity. Transactions are stored locally and displayed in the Market Txns tab. In the inspected action, dividends are recorded as transactions but do not update a cash account or holding valuation. Trade arithmetic should receive explicit product/accounting review (for example, sells do not reduce average cost basis, and split/corporate-action handling is not present in the shown path).

### Portfolio summary

The screen totals invested value as quantity × average price and current value as quantity × current price, then displays P&L and P&L percentage. These are local calculations. Hidden holdings are excluded from the value totals; the “privacy” mask hides amounts in selected UI views. Current values depend on stored/manual or refreshed quote values. There is no evidence in this path of FX conversion when positions use different currencies, so mixed-currency totals need either a restriction or a documented conversion mechanism.

### Manual account valuation

A separate valuation action accepts an investment account and amount, validates that the selected account belongs to the profile and is an investment account, then overwrites that account’s `balanceMinor`. It does not append a dated valuation record. The verification note likewise says it does not create a durable valuation series. The investment account balance and holdings table can therefore represent different valuation concepts unless the product defines how they reconcile.

### Importing CAS/broker reports

The desktop accepts a report file up to the shared document size limit and sends its file name, MIME type, report type, and Base64 file contents to `/v1/investments/import-report` on the FinGrow backend. Returned holdings and transactions are then validated/mapped and saved into the local encrypted vault. This is not a purely local parser. The actual extraction, supported formats, provider/model behavior, retention, and safety controls are backend-dependent and outside this desktop-only audit. Desktop code deduplicates holdings by profile + symbol, which may incorrectly combine same-symbol instruments on different exchanges or schemes unless backend identity fields and matching rules prevent it.

### Quote refresh and market search

The UI sends market search to `/v1/market/search` and quote refresh to `/v1/market/quotes` via `backend-client.ts`. Search and refresh require cloud credentials and connectivity. Refresh sends symbol, exchange, asset type, and optional scheme code for visible profile holdings (bonds are excluded). On success, returned price and quote time are saved locally and each holding gets a source label (`backend-live` or `backend-eod`). The UI labels this as backend live/EOD data. The desktop itself does not call a provider directly from this action; provider selection, credentials, exchange coverage, price normalization, and entitlement live behind the server dependency.

A second implementation, `src/lib/market-data/index.ts`, defines a Twelve Data quote provider with a 15-minute in-memory cache, six-second timeout, stale-cache fallback, and deterministic fixture fallback. But `rg` found no imports/call sites outside that provider module. It also has a problematic fallback: any missing/error quote can become a fixed ₹2,850 or $185 fixture; those values must never be treated as real portfolio pricing. Its API key would be used in a direct renderer request URL and is not provided by the desktop build script. This adapter appears unused/incomplete relative to the backend route path.

## 4. Portfolio health / investment integration

`src/lib/portfolio-assessment.ts` is a shared deterministic assessment engine used by the desktop product. Its input model supports accounts, transactions, holdings, valuation history, FX rates, and precomputed 90-day investment return/drawdown. The total score includes investment return (12 points) and investment drawdown (8 points), as documented in the design notes. The model also has cash-flow, reserves, net-worth, credit-use, payment-coverage, and overdue-shortfall logic.

Important distinction: the presence of these input types and scoring components does not mean desktop holdings are currently connected to measured investment performance. The observed desktop holding data has current/average prices and transaction records, but the standalone snapshot-to-assessment wiring and durable dated valuation data need confirmation. The verification markdown explicitly says durable valuation history and end-to-end return/drawdown are not verified. A production implementation should either:

1. store dated portfolio/holding observations and external cash flows, calculate a reproducible flow-adjusted return/drawdown locally from that evidence, and show the effective date/source; or
2. mark investment health components unavailable until sufficient history exists.

It should not infer performance from a single current value or count contributions as gains.

## 5. What is local and what depends on a service

| Capability | Desktop behavior | Service dependency |
| --- | --- | --- |
| Vault open, unlock, lock, local persistence | Local IndexedDB, encrypted in renderer | None for local use |
| Accounts, transactions, plans, splits, manual holdings/trades | Local validated mutations and local calculations | None for entry/viewing |
| Portfolio totals and P&L | Local arithmetic from stored quantities/prices | Quotes must first have been supplied or entered |
| Manual investment-account valuation | Local balance overwrite | None; no dated valuation history in this action |
| Market instrument search | Desktop calls FinGrow `/v1/market/search` | Internet, credentials, backend and market catalog |
| Quote refresh | Desktop calls FinGrow `/v1/market/quotes`, saves response locally | Internet, credentials, backend, configured market provider/entitlement |
| CAS/broker report import | Uploads Base64 report to FinGrow `/v1/investments/import-report`; saves result locally | Internet, auth, backend parsing/scanning service |
| AI insights | Sends summarized financial metrics to `/v1/insights/ai` | Internet, credentials, backend and AI service |
| Document scanning | Sends file bytes to `/v1/documents/scan`; local document storage otherwise | Internet, credentials, backend scan service |
| Snapshot sync | Current code fetches remote snapshot and uploads encrypted snapshot | Internet, valid remote credentials, backend endpoints and reconciliation correctness |
| Twelve Data adapter | Exists in source but has no observed consumer | Currently not a connected desktop feature |

## 6. Backend traffic initiated by desktop

The desktop client contains calls for:

- `/health` for connectivity/status checks.
- `/v1/auth/otp/request`, `/v1/auth/otp/verify`, login/logout/consent paths in desktop actions.
- `/v1/profiles/{profileId}/snapshot` GET and PUT, with client-side encryption/decryption of a versioned envelope. The snapshot dataset includes accounts, transactions, plans, investments and investment transactions. The current merge logic adds remote records missing locally by ID, then uploads local state against a server revision. It is not a full conflict-resolution protocol based on the markdown requirements; for existing IDs it does not visibly reconcile changed values, deletes/tombstones, or concurrent edits.
- `/v1/market/search`, `/v1/market/quotes`, `/v1/investments/import-report`.
- `/v1/documents/scan` and `/v1/insights/ai`.

Whether each route is used depends on the active desktop action, sign-in/cloud credentials, and user action. Local portfolio arithmetic does not require requests to these endpoints. A UI statement such as “linked” or “synced” should be backed by authenticated linkage and a successful acknowledged snapshot exchange, not merely `/health` success.

## 7. Markdown review and documentation drift

Reviewed the desktop Markdown files, including `README.md`, `ANTIGRAVITY_SETUP.md`, `Markdowns/The UI implementation.md`, `Markdowns/Untitled-1.md`, `Markdowns/VERIFICATION-2026-11-19.md`, plus desktop guidance files.

- `The UI implementation.md` is a product/implementation specification. It calls for dated valuations, proper flow-adjusted performance, server-side market-data credentials, truthful data source/effective-time labels, conflict-safe offline sync, and extensive verification. It is a target, not proof these things shipped.
- `Untitled-1.md` is a staged implementation/review plan. Its own notes call out cloud-link/sync placeholders and truthful connection-state concerns. Treat stage descriptions as historical planning unless confirmed in source.
- `VERIFICATION-2026-11-19.md` records a scoped test run and lists limits, including no verified external quote provider and no durable investment valuation series. It claims cloud linking/sync are unavailable and false-success behavior was fixed.
- Current source differs from those verification claims: current `linkCloudAccountAction` marks a local cloud link after only a health request, and current `syncProfileOperationsAction` returns success/acknowledgements after a health check without sending those operations. Separately, snapshot-based `triggerAutoSync` does make backend GET/PUT calls. This split protocol and claim mismatch is a priority: clarify which path is production, remove/disable the other, and re-run focused desktop verification.
- `README.md` says cloud sync is intentionally unavailable in local-only mode, which is consistent with a local-only product mode but does not document the current snapshot client or conditional cloud behavior. Its general feature descriptions should be reconciled with the current desktop investment UI and API actions.
- `ANTIGRAVITY_SETUP.md` describes a standalone local build. That describes the local shell, but should disclose optional backend calls for market search/quotes, report import, AI, document scanning, and sync.

## 8. Production readiness priorities for the desktop app

### P0 — resolve correctness and trust issues

1. Make cloud linking genuinely authenticate and bind a server-issued token/profile, or make it explicitly unavailable. Do not set a successful linked state after `/health` alone.
2. Remove or correct the operation-sync action that acknowledges operations it does not upload. Ensure all desktop sync entry points use one real protocol and truthful status.
3. Verify the encrypted snapshot protocol end to end: authentication, associated data/key derivation, schema/version migrations, revision conflicts, partial failures, retries, duplicate prevention, deletions, profile switching/logout, and no plaintext financial data in transit outside the encrypted envelope.
4. Store timestamped valuations and quote metadata (source, currency, effective time, retrieval time, stale status). Avoid overwriting a single balance where a history is needed.
5. Keep fake fixture prices out of production totals; visibly label fixtures and prevent them from being presented as actual values.
6. Ensure market search/quote/import actions require the correct valid cloud session, return transparent unavailable/offline states, and never trust client-provided profile identifiers without server authorization.
7. Define cross-currency portfolio aggregation and account-balance reconciliation explicitly.

### P1 — investment and data integrity

- Use a stable instrument identity including exchange/scheme/asset type; don’t deduplicate only by ticker.
- Validate transaction action semantics, sell accounting, dividends, fees, taxes, splits, mergers, and corporate actions. Reconcile units and holdings against statements.
- Preserve full audit trail for edits/import corrections and attach import source/reference IDs for idempotent re-import.
- Connect dated valuations and external flows to the health engine only when evidence is adequate; otherwise show “insufficient history.”
- Display timestamp, effective date, market status, delayed/EOD/live distinction, source, stale/offline state, and last successful quote in a consistent way.
- Add user-visible export/backup/recovery and documented encryption/key-loss behavior.

### P1 — desktop hardening

- Add storage schema migrations and recovery path for corrupted IndexedDB, interrupted writes, quota exhaustion, and invalid ciphertext.
- Review password derivation, key lifecycle, lock/idle behavior, clipboard/screenshot/accessibility exposure, logs, crash output, and document byte handling.
- Verify Tauri capabilities, CSP, updater/signing, installer/uninstaller, file association, native dialogs, window behavior, and OS-specific paths on supported platforms.
- Add privacy disclosures and controls for each outbound service payload; for report scans, disclose that the file leaves the device.
- Ensure secrets are never packaged in the renderer. Backend provider credentials belong only on the server.

### P2 — release operations

- Pin and support a stable Node/pnpm/Rust/WebView2 toolchain; reproduce clean builds in CI.
- Sign/notarize or sign Windows/macOS/Linux packages as appropriate, publish checksums, and implement verified updates and rollback.
- Add structured, privacy-safe diagnostics and an in-app support bundle that excludes financial records/secrets by default.
- Establish versioned API compatibility, telemetry opt-in policy, accessibility checks, performance targets for large vaults, and release checklists.

## 9. Files that define the reviewed behavior

- `src/desktop-entry.tsx` — standalone startup, local-store initialization, background sync triggers, data passed into UI.
- `scripts/build-desktop.mjs` — static desktop bundle and web-action substitution.
- `src/lib/desktop-store.ts` — encrypted local vault and persisted desktop dataset.
- `src/lib/backend-client.ts` — backend health, remote snapshot sync, market search/quotes, report import, document scan, AI requests.
- `src/app/(frontend)/desktop-actions.ts` — desktop-local and remote action implementations, investment CRUD/import/quote-refresh/valuation.
- `src/app/(frontend)/FinGrowApp.tsx` — desktop UI and investment screen calculations.
- `src/lib/portfolio-assessment.ts` — health scoring model and investment component inputs.
- `src/lib/market-data/index.ts` and `types.ts` — unused/unconnected direct Twelve Data provider and normalized observation types.
- `src-tauri/tauri.conf.json` — window, build, CSP, and bundling settings.
- `Markdowns/The UI implementation.md`, `Markdowns/Untitled-1.md`, `Markdowns/VERIFICATION-2026-11-19.md` — requirements, stage plan, and scoped verification evidence/limits.

## Audit limits

This report is a source/document review of the desktop directory. It does not verify backend route implementations, real provider coverage or commercial entitlement, remote sync against two devices, actual quote accuracy, release signing/updating, or current runtime behavior. No tests or builds were run for this report. The verification results quoted above are taken from the included November 19 note, not rerun here.
