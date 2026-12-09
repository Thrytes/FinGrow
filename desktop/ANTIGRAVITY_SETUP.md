# FinGrow — Antigravity Automated Setup & Troubleshooting Guide

> **For the Antigravity AI agent on the target Windows PC:**
> Read this entire file before taking action. Your job is to inspect this PC's environment, install any missing prerequisites (including Node.js, pnpm, Visual Studio C++ Build Tools, Rust, and WebView2 as needed), install project dependencies, verify compilation, and get **FinGrow** running cleanly.

---

## 1. Architecture Overview (Read First — Avoid Wrong Fixes)

FinGrow supports two modes in this repository:

1. **Desktop / Local-First Encrypted Mode (RECOMMENDED on standalone PCs)**
   - **Frontend Bundle**: `src/desktop-entry.tsx` + `src/app/(frontend)/FinGrowApp.tsx` + `src/app/(frontend)/desktop-actions.ts` + `src/lib/desktop-store.ts`, bundled into `out/` via `pnpm build:desktop` (`scripts/build-desktop.mjs`, using `esbuild` + `postcss` + `@tailwindcss/postcss`).
   - **Native Desktop Shell**: `src-tauri/` (Tauri v2 + Rust). Opens the `out/` bundle in a native frameless WebView2 window with AES-256-GCM encrypted IndexedDB persistence.
   - **Zero external backend needed**: Does NOT require Figma Make env vars, Postgres, or internet access after build.

2. **Managed Web Mode (`pnpm dev` / Next.js + Payload CMS)**
   - Uses `@payloadcms/figma` (`buildFigmaConfig()` in `src/payload.config.ts`).
   - **IMPORTANT**: On an ordinary PC outside Figma Make, Payload throws:
     `Error: Environment ID could not be resolved. Set FIGMA_EID or initialize the project.`
   - **DO NOT** rewrite `src/payload.config.ts`, remove Payload, add dummy secrets, or install custom database adapters to bypass that error. Use **Desktop Mode** (`pnpm tauri dev` / `pnpm tauri build`), or if C++ tools cannot be installed, use the **Pure-JS Standalone Fallback** below (serving `out/` over `http://localhost`).

3. **Pure-JS Standalone Fallback (Works with ZERO C++ and ZERO Rust!)**
   - `pnpm build:desktop` generates a complete standalone web bundle in `out/` (`index.html`, `app.js`, `app.css`, assets) using **only Node.js + esbuild + PostCSS** (no C++ compiler required).
   - `FinGrowApp.tsx` automatically guards `'__TAURI_INTERNALS__' in window` and ignores missing Tauri IPC calls when run in a browser.
   - Serving `out/` over `http://localhost:4173` (a WebCrypto Secure Context) runs the full encrypted app in Chrome/Edge immediately — ideal if C++ Build Tools cannot be installed right away or if the user lacks admin rights.

---

## 2. Exact Toolchain Requirements

Check `package.json` and `src-tauri/Cargo.toml`:

- **OS**: Windows 10 / Windows 11 (x64)
- **Node.js**: `>= 24.12.0` (`package.json` -> `engines.node`; `.mise.toml` uses `24.22.1`)
- **pnpm**: `^9 || ^10 || ^11` (developed on `10.5.2`)
- **Microsoft Visual C++ Build Tools** _(only required for compiling `src-tauri` native `.exe`/`.msi`)_:
  - Visual Studio Build Tools with workload `Microsoft.VisualStudio.Workload.VCTools` + Windows 10/11 SDK (`link.exe`, MSVC v143+)
- **Rust & Cargo** _(only required for compiling `src-tauri`)_:
  - `rustc >= 1.90.0` (MANDATORY: `src-tauri/Cargo.toml` specifies `edition = "2024"` and `rust-version = "1.90"`)
  - Target: `x86_64-pc-windows-msvc`
- **Microsoft Edge WebView2 Runtime** _(required for Tauri window; pre-installed on Windows 11)_

---

## 3. Step-by-Step Execution Plan for Antigravity

### Step 1: Audit What Is Already Installed

Run this PowerShell diagnostic script in the project root:

```powershell
Write-Host "=== FinGrow Environment Audit ==="
Write-Host "Node:" $(try { node -v } catch { "MISSING" })
Write-Host "npm:" $(try { npm -v } catch { "MISSING" })
Write-Host "pnpm:" $(try { pnpm -v } catch { "MISSING" })
Write-Host "rustc:" $(try { rustc --version } catch { "MISSING" })
Write-Host "cargo:" $(try { cargo --version } catch { "MISSING" })
Write-Host "winget:" $(try { winget --version } catch { "MISSING" })

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhere) {
    $vcPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    Write-Host "VC++ Build Tools:" $(if ($vcPath) { $vcPath } else { "MISSING (VS Installer found, VCTools workload missing)" })
} else {
    Write-Host "VC++ Build Tools: MISSING"
}

$wv2 = Get-ItemProperty -Path "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" -ErrorAction SilentlyContinue
if (-not $wv2) {
    $wv2 = Get-ItemProperty -Path "HKCU:\Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" -ErrorAction SilentlyContinue
}
Write-Host "WebView2 Runtime:" $(if ($wv2.pv) { $wv2.pv } else { "NOT DETECTED" })
```

---

### Step 2: Install Node.js (>= 24.12.0) and pnpm

If Node is missing or older than `v24.12.0`:

```powershell
winget install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
```

_(If `OpenJS.NodeJS.LTS` installs < 24.12.0 on the target system, use `winget install --id OpenJS.NodeJS -e --accept-package-agreements --accept-source-agreements` to get Current >= 24.x.)_

Refresh `PATH` in the current shell:

```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

If `pnpm` is missing or below v9:

```powershell
npm install -g pnpm@10
```

Verify both:

```powershell
node -v   # Must be >= v24.12.0
pnpm -v   # Should be >= 9.x / 10.x
```

---

### Step 3: Install JS Dependencies & Test Frontend Desktop Bundle

Run inside the project root:

```powershell
pnpm install
pnpm exec tsc --noEmit
pnpm build:desktop
```

Expected outcome:

- `pnpm install` installs packages using `pnpm-lock.yaml` (`sharp`, `esbuild`, `@tauri-apps/cli` use prebuilt Windows x64 binaries — **no C++ compiler needed for `pnpm install`**).
- `tsc --noEmit` exits cleanly with code `0`.
- `pnpm build:desktop` creates `out/index.html`, `out/app.js`, `out/app.css`, `out/auth-bg-app.png`, `out/favicon.svg`.

> **Decision Point for the User**: Once Step 3 succeeds, FinGrow's UI and encrypted vault already work! Ask the user or check if they want the **native `.exe` Tauri desktop app** (requires installing VC++ Build Tools + Rust below), OR if they want to run immediately via `localhost` browser mode (skip to Step 6B). If the user asked for the full desktop app, proceed to Step 4.

---

### Step 4: Install C++ Build Tools & Rust (Required ONLY for Tauri Desktop App)

#### 4A. Install Microsoft Visual C++ Build Tools (if `VC++ Build Tools` was MISSING)

Note: Requires Windows Administrator approval (UAC prompt) and downloads ~2–4 GB. Only install the lightweight C++ workload, NOT the full IDE:

```powershell
winget install --id Microsoft.VisualStudio.2022.BuildTools -e --accept-package-agreements --accept-source-agreements --override "--quiet --wait --norestart --nocache --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

- If `winget` cannot elevate from a non-admin terminal, either:
  1. Tell the user clearly and ask them to approve the UAC dialog or run that exact command in an **Administrator PowerShell**, OR
  2. Download `https://aka.ms/vs/17/release/vs_BuildTools.exe` and invoke it with those flags so Windows prompts UAC.
- Re-verify using `vswhere.exe` from Step 1 until it prints a valid path containing `Microsoft.VisualStudio.Component.VC.Tools.x86.x64`.

#### 4B. Install Rust >= 1.90 (if `rustc` was MISSING or `< 1.90.0`)

```powershell
winget install --id Rustlang.Rustup -e --accept-package-agreements --accept-source-agreements
```

Refresh `PATH` and ensure Cargo bin directory is included:

```powershell
$env:Path = "$env:USERPROFILE\.cargo\bin;" + [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
rustup toolchain install stable-x86_64-pc-windows-msvc
rustup default stable-x86_64-pc-windows-msvc
rustup update stable
rustc --version
```

Confirm `rustc --version` is **`1.90.0` or newer** (required for `edition = "2024"` in `src-tauri/Cargo.toml`).

#### 4C. Install WebView2 Runtime (only if `NOT DETECTED`)

```powershell
winget install --id Microsoft.EdgeWebView2Runtime -e --accept-package-agreements --accept-source-agreements
```

---

### Step 5: Build & Launch the Native Desktop App (Tauri)

**Option A — Launch Desktop App in Live Dev Mode:**

```powershell
pnpm tauri dev
```

_(Or `pnpm exec tauri dev`. Note: `tauri` runs `pnpm build:desktop` automatically via `beforeDevCommand`.)_

**Option B — Build Standalone Windows Executable & Installers:**

```powershell
pnpm tauri build
```

_(First Rust build takes ~2–5 minutes downloading & compiling Cargo crates.)_

Output binaries will be generated at:

- Direct app executable: `src-tauri\target\release\fingrow.exe`
- NSIS Setup installer: `src-tauri\target\release\bundle\nsis\FinGrow_1.0.0_x64-setup.exe`
- MSI installer: `src-tauri\target\release\bundle\msi\FinGrow_1.0.0_x64_en-US.msi`

---

### Step 6B: Fallback — Run Standalone Bundle Immediately Without C++ / Rust

If C++ Build Tools cannot be installed on this PC, run `pnpm build:desktop` and serve `out/` on `http://localhost:4173` (Chrome/Edge treat `http://localhost` as a Secure Context so WebCrypto AES-256-GCM encryption and IndexedDB work fully):

```powershell
pnpm build:desktop
npx --yes serve out -l 4173
```

Then open **`http://localhost:4173`** in Edge or Chrome. _(Do NOT open `out/index.html` directly via `file:///`, because relative `./app.js` / WebCrypto / IndexedDB origins require HTTP on `localhost`.)_

---

## 4. Common Windows Errors & Exact Fixes

| Error                                                                    | Cause                                                              | Exact Fix                                                                                                                                                                            |
| ------------------------------------------------------------------------ | ------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `error: linker 'link.exe' not found`                                     | Visual Studio C++ Build Tools missing `VCTools` or Windows SDK     | Run Step 4A (`Microsoft.VisualStudio.Workload.VCTools --includeRecommended`) and restart terminal / refresh PATH.                                                                    |
| `feature 'edition2024' is required` or `package requires rustc 1.90`     | Outdated Rust compiler                                             | Run `rustup update stable` and `rustup default stable-x86_64-pc-windows-msvc`.                                                                                                       |
| `Unsupported engine` / Node version error                                | Node < `24.12.0` installed                                         | Upgrade Node.js to v24.12+ (`winget install OpenJS.NodeJS`).                                                                                                                         |
| `'node'` / `'pnpm'` / `'cargo'` not recognized after install             | Current terminal hasn't reloaded updated Windows `PATH`            | Run `$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")` (plus `$env:USERPROFILE\.cargo\bin`).         |
| `Error: Environment ID could not be resolved. Set FIGMA_EID`             | User ran `pnpm dev` (Next.js + Payload) outside Figma Make sandbox | Normal behavior outside Figma Make; use Tauri Desktop Mode (`pnpm tauri dev` / `pnpm tauri build`) or `out/` static server (Step 6B). Never strip Payload or hardcode fake env vars. |
| `Start-Process: %1 is not a valid Win32 application` on `pnpm`           | `pnpm` is a `.cmd` shim on Windows                                 | Invoke directly in PowerShell (`pnpm ...`) or wrap with `cmd.exe /c pnpm ...`.                                                                                                       |
| `pnpm install` skips build scripts / warns about `onlyBuiltDependencies` | Locked pnpm v10 script policy                                      | Run `pnpm approve-builds` if prompted, or confirm `sharp`, `esbuild`, `unrs-resolver` work cleanly.                                                                                  |
