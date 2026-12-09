# FinGrow Mobile — AI Handoff & Setup Prompt

You are helping a developer set up and run **FinGrow Mobile** (Flutter 3.x + Riverpod + Drift + SQLCipher) from this extracted folder, or merge these updated source files into an existing older backup of `mobile/`.

## 1. If Merging Into an Existing `mobile/` Folder
Replace `lib/`, `test/`, `android/app/src/main/`, `android/app/build.gradle.kts`, and `pubspec.yaml` from this archive into the target `mobile/` directory. Then regenerate Drift code.

## 2. Fresh Setup & Run Commands
```powershell
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

To build & install on a connected Android phone:
```powershell
flutter build apk --release --dart-define=FINGROW_BACKEND_URL=https://fingrow-backend-thrytes.vercel.app
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

## 3. Key Architecture & Recent Changes
- **Encrypted Local DB** (`lib/core/database/tables.dart`, `database.dart`): Drift + SQLCipher (`sqlite3mc`), schema v4 with `InvestmentHoldings`, `InvestmentTransactions`, `ValuationSnapshots`, and `SyncTombstones`.
- **Fingerprint-Only Biometrics** (`android/.../MainActivity.kt`, `lib/core/native/biometric_keystore_channel.dart`): Android `BiometricManager.BIOMETRIC_STRONG` + `AndroidKeyStore` `CryptoObject` per `profileId` (never stores raw passwords).
- **No `READ_SMS`**: Uses `FinGrowNotificationListener` and `ACTION_SEND text/plain` share intent only.
- **Auto-Lock & Sync** (`lib/core/state/vault_state.dart`, `lib/core/sync/vault_sync_service.dart`): 3-minute default auto-lock (`[1, 3, 5, 10, 30]`), 3-way merge with `__deleted` tombstones, out-of-snapshot encrypted documents, Recovery Key + Email OTP reset, device sessions, password change, and CAS/broker import.
