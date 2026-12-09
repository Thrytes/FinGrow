<p align="center">
  <img src="desktop/public/brand/fingrow-logo.png" alt="FinGrow Logo" width="120" />
</p>

<h1 align="center">FinGrow</h1>

<p align="center">
  <strong>Private, local-first personal finance & wealth workspace across Desktop and Android — with zero-knowledge encrypted cloud sync and self-hosted AI research.</strong>
</p>

<p align="center">
  <a href="#download--quick-start">Quick Start</a> ·
  <a href="#1-desktop-app-setup--run-windows--tauri">Desktop Setup</a> ·
  <a href="#2-mobile-app-setup--run-android--flutter">Mobile Setup</a> ·
  <a href="#3-backend-api-setup--run-nodejs">Backend Setup</a> ·
  <a href="#environment--security-notes">Environment Setup</a>
</p>

---

## Overview

**FinGrow** keeps accounts, transactions, payment cards, investments, long-term freedom plans, shared split expenses, and encrypted documents in one private workspace on your device. Every vault database and document is encrypted client-side before leaving your machine.

### Key Capabilities
- **Local-First Encrypted Vault**: All financial records, receipts, and documents live locally in an encrypted SQLite / SQLiteMC vault protected by your master passphrase (plus biometric unlock on Android).
- **Zero-Knowledge Cross-Device Sync**: Three-way deterministic snapshot merging synchronizes Desktop and Mobile without exposing plaintext records to the sync relay.
- **Portfolio & Wealth Tracking**: Track stocks, mutual funds, ETFs, precious metals, bonds, crypto, REITs, unrealized P&L, SIP schedules, financial goals, and long-term freedom projections.
- **FinGrow AI Insights & Document Analysis**: Ask financial questions across your portfolio, analyze uploaded bank/CAS statements, and extract receipt details using a self-hosted **Qwen 3VL / Ollama** backend (with optional Gemini fallback).
- **Real Notifications & Alerts**: Desktop and Android OS notifications plus one-time in-app alerts for AI completions, document reviews, card bill due dates, and policy renewals.

---

## Repository Structure

```text
Fingrow-Thrytes/
├── desktop/    # Tauri 2 + Next.js + React 19 + Tailwind v4 desktop workspace
├── mobile/     # Flutter + Dart + Drift/SQLiteMC Android mobile app
├── backend/    # Zero-knowledge sync relay, auth/OTP, market quotes & AI proxy
├── .gitignore
└── README.md
```

> **Note:** Prebuilt `.exe` and `.apk` binaries are distributed separately (for example via release downloads / Google Drive) and excluded from Git via `.gitignore`.

---

## Download & Quick Start

Clone this repository to a fresh machine:

```bash
git clone <your-repo-url> FinGrow
cd FinGrow
```

If you are setting up on a **brand-new PC**, install the prerequisites below for each app you plan to build or run.

---

## 1. Desktop App Setup & Run (Windows / Tauri)

The desktop client (`desktop/`) is built with **Next.js 16 (App Router) + React 19 + Tailwind CSS v4** packaged into a native **Tauri 2 (Rust)** Windows application.

### Prerequisites (Fresh Laptop / Clean Windows Setup)

Install all of the following before running or building the desktop app:

1. **Git for Windows**: [git-scm.com/download/win](https://git-scm.com/download/win)
2. **Node.js `>= 24.12.0`** (LTS / Current): [nodejs.org](https://nodejs.org/)
3. **pnpm (`9 / 10 / 11`)**: Enable via Corepack or install globally after installing Node.js:
   ```powershell
   corepack enable pnpm
   # or: npm install -g pnpm
   ```
4. **Rust Toolchain (`>= 1.90`)**: [rustup.rs](https://rustup.rs/) (or `winget install Rustlang.Rustup`)
   - Choose the default **x86_64-pc-windows-msvc** host triple during setup.
5. **Microsoft Visual Studio C++ Build Tools** (required by Rust / Tauri on Windows):
   - Download **Visual Studio Build Tools** from [visualstudio.microsoft.com/visual-cpp-build-tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/).
   - In the Visual Studio Installer, select the **"Desktop development with C++"** workload (includes **MSVC v143+ C++ x64/x86 build tools** and **Windows 10/11 SDK**).
6. **Microsoft Edge WebView2 Runtime**: Pre-installed on Windows 10/11. If missing, install the [WebView2 Evergreen Standalone Installer](https://developer.microsoft.com/en-us/microsoft-edge/webview2/).
7. **WiX Toolset / NSIS** (downloaded automatically by `tauri build` if building `.msi` / `-setup.exe` installers; requires an active internet connection on the first installer build).

### Install Dependencies & Run (Desktop)

```powershell
cd desktop
copy .env.example .env.local
pnpm install
```

Run checks and tests:

```powershell
pnpm typecheck
pnpm test
```

Run in development / launch the native Tauri app or build installers:

```powershell
# Next.js web preview
pnpm dev

# Build static desktop bundle into out/
pnpm build:desktop

# Run the native Tauri desktop app in dev mode
pnpm exec tauri dev

# Build release .exe, NSIS setup installer, and .msi installer
pnpm exec tauri build
```

Release outputs are generated in:
- `desktop/src-tauri/target/release/bundle/nsis/FinGrow_1.0.0_x64-setup.exe` *(recommended installer for end users)*
- `desktop/src-tauri/target/release/bundle/msi/FinGrow_1.0.0_x64_en-US.msi` *(enterprise MSI installer)*
- `desktop/src-tauri/target/release/fingrow.exe` *(standalone executable)*

---

## 2. Mobile App Setup & Run (Android / Flutter)

The mobile app (`mobile/`) is built with **Flutter**, **Riverpod**, **GoRouter**, **Drift + SQLiteMC**, **Google ML Kit OCR**, and Android native notification/keystore channels.

### Prerequisites (Fresh Laptop Setup)

Install all of the following before building or running the Android app:

1. **Java Development Kit (JDK) 17** *(required by `android/app/build.gradle.kts`)*:
   - Install **Eclipse Temurin JDK 17** ([adoptium.net](https://adoptium.net/)) or Android Studio's bundled JBR 17.
2. **Android Studio**: [developer.android.com/studio](https://developer.android.com/studio)
   - During setup (or via **Settings → Languages & Frameworks → Android SDK**), install:
     - **Android SDK Platform 37** (and latest **Android SDK Platform-Tools** for `adb`)
     - **Android SDK Build-Tools**
     - **NDK (Side by side)** and **CMake** *(required by native SQLiteMC C/C++ build hooks)*
   - Accept Android SDK licenses:
     ```powershell
     flutter doctor --android-licenses
     ```
3. **Flutter SDK** (bundled with **Dart `^3.14.0`**): [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)
   - Add `<flutter-install-dir>\bin` to your system `PATH`.
   - Verify everything is green:
     ```powershell
     flutter doctor -v
     ```
4. **C/C++ Toolchain (on Windows if running Flutter Windows/unit tests with SQLiteMC)**: Visual Studio **Desktop development with C++** (shared with Desktop setup above).

### Install Dependencies, Test & Build APK (Mobile)

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
```

Run on a connected Android phone (enable **USB Debugging** in Android Developer Options) or emulator:

```powershell
# Check connected device
adb devices

# Run directly on device
flutter run

# Build release APK
flutter build apk --release
```

The built release APK is generated at:
- `mobile/build/app/outputs/flutter-apk/app-release.apk`

Install directly onto a USB-connected phone:

```powershell
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

---

## 3. Backend API Setup & Run (Node.js)

The backend (`backend/`) handles authentication/email OTP, zero-knowledge encrypted snapshot storage, encrypted document relay, market quotes, and AI proxy routing.

### Prerequisites
- **Node.js `22.x`** (or newer LTS) + `npm`

### Configure, Test & Start (Backend)

```powershell
cd backend
copy .env.example .env
# Fill in your secrets, SMTP credentials, and optional Turso / Ollama values in .env

npm install
npm test
npm start
```

By default, the local server listens on `http://127.0.0.1:4317` (configurable via `FINGROW_BACKEND_HOST` and `FINGROW_BACKEND_PORT` in `backend/.env`). It uses local SQLite in `backend/data/` when `TURSO_DATABASE_URL` is left blank, or **Turso Cloud** when configured.

---

## Environment & Security Notes

- **Never commit `.env`, `.env.local`, `android/local.properties`, keystores (`.jks` / `.keystore`), or local `.sqlite` database files.** They are all ignored by `.gitignore`.
- Before running the backend locally, copy `backend/.env.example` to `backend/.env` and generate independent 32+ byte random secrets for `FINGROW_OTP_HASH_SECRET` and `FINGROW_TOKEN_HASH_SECRET`.

---

<p align="center">
  <sub>Built with ❤️ by <a href="https://github.com/Thrytes"><strong>THRYTES</strong></a></sub>
</p>
