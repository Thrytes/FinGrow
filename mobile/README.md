# FinGrow Mobile

FinGrow Mobile is a privacy-focused, offline-first personal finance Android application built with Flutter, Riverpod, Drift + SQLCipher (`sqlite3mc`), and Android Keystore hardware security.

## Security & Privacy Architecture

- **Encrypted Vault**: Local tables (including `InvestmentHoldings`, `InvestmentTransactions`, `ValuationSnapshots`, and `SyncTombstones`) live inside an AES-256-GCM / SQLCipher database keyed from PBKDF2-HMAC-SHA256 (`600,000` rounds).
- **3-Minute Default Auto-Lock**: Inactivity timer defaults to **3 minutes** (`[1, 3, 5, 10, 30]` min configurable in Settings) and enforces timeout across background/resume transitions.
- **Fingerprint-Only Biometrics (Per Profile)**: Opt-in unlock in Settings binds an Android Keystore hardware-backed AES-GCM key (`BIOMETRIC_STRONG` + `CryptoObject` fingerprint authentication, no device-PIN/weak-face fallback and never raw passwords on disk) synced via `GET/PUT /v1/profiles/:id/biometrics`. Fails closed to master password when hardware or enrollment is unavailable.
- **No `READ_SMS` Permission**: Payment notifications (`FinGrowNotificationListener`) and explicit share intents (`ACTION_SEND text/plain`) parse alerts locally in RAM without requesting broad SMS inbox access.
- **Zero-Knowledge Cloud Sync & Recovery**: Uses `../backend/SYNC_PROTOCOL.md` with tombstones, metadata-only snapshot documents + out-of-snapshot E2EE document envelopes, Recovery Key + Email OTP reset, active device session management, consent withdrawal, and CAS/broker investment report imports.

## Development & Verification

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```
