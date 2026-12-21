# Export & Store Release Guide (Windows & Android)

This guide covers local and CI exports for **Quirky** using **Godot 4.4.1-stable**, following `docs/adr/0001-engine-selection.md`.

## 1. Secret Hygiene & Preset Generation
Per `ADR-0001`, `game/export_presets.cfg`, `game/export_credentials.cfg`, and `exports/` are **gitignored** so local paths and signing passwords never enter Git history.

Instead, we version the secret-free template at `game/export_presets.cfg.template` with three presets:
- **`Windows Desktop`** → `exports/windows/Quirky.exe` (`x86_64`, embedded `.pck`, excludes `tests/*`)
- **`Android (APK)`** → `exports/android/Quirky.apk` (`arm64-v8a` + `armeabi-v7a`, quick sideload/testing APK)
- **`Android (Google Play AAB)`** → `exports/android/Quirky.aab` (`arm64-v8a` + `armeabi-v7a`, Gradle-built Google Play App Bundle)

Generate your local `game/export_presets.cfg` before opening Project → Export in Godot or running headless exports:

```bash
# macOS / Linux / Git Bash
./scripts/prepare_export_presets.sh --version-name 0.1.0 --version-code 1
```

```powershell
# Windows PowerShell
.\scripts\prepare_export_presets.ps1 -VersionName 0.1.0 -VersionCode 1
```

## 2. Installing Godot 4.4.1 Export Templates
1. Install **Godot 4.4.1-stable (Standard / GDScript)**.
2. In Godot Editor: **Editor → Manage Export Templates… → Download and Install** for `4.4.1.stable`.
   - Or manually extract `Godot_v4.4.1-stable_export_templates.tpz` into:
     - Linux: `~/.local/share/godot/export_templates/4.4.1.stable/`
     - Windows: `%APPDATA%\Godot\export_templates\4.4.1.stable\`
     - macOS: `~/Library/Application Support/Godot/export_templates/4.4.1.stable/`

## 3. Local Exports

### Windows Desktop (Microsoft Store / Steam / Direct `.exe`)
```bash
mkdir -p exports/windows
godot --headless --path game --import --quit
godot --headless --path game --export-release "Windows Desktop" ../exports/windows/Quirky.exe
```
- **Windows Store (MSIX) checklist:**
  1. Generate a 256×256 `.ico` from `branding/assets/quirky-app-icon-512.png` and enable `application/modify_resources=true` with `rcedit` configured in Godot Editor Settings if embedding exe metadata/icons on Windows.
  2. Package `exports/windows/Quirky.exe` into an MSIX bundle using the Windows SDK (`makeappx` + `signtool`) or Partner Center's MSIX Packaging Tool.
  3. Verify `1280×720` scaling, 1P/2P keyboard + multi-gamepad input, and `CartoonSFX` audio on a clean Windows 11 machine.

### Android (Debug APK & Google Play AAB)
1. Install **OpenJDK 17** and the **Android SDK** (Command-Line Tools, Platform-Tools, Build-Tools, and Android API 34/35 SDK).
2. Configure **Editor → Editor Settings → Export → Android** with your Android SDK path and debug keystore.
3. For a **debug APK** (sideload / device testing):
   ```bash
   mkdir -p exports/android
   godot --headless --path game --import --quit
   godot --headless --path game --export-debug "Android (APK)" ../exports/android/Quirky-debug.apk
   ```
4. For a **Google Play Store AAB**:
   - Create an upload keystore once (keep it backed up **outside** the repo):
     ```bash
     keytool -genkeypair -v \
       -keystore quirky-upload.keystore \
       -alias quirky-upload \
       -keyalg RSA -keysize 2048 -validity 10000
     ```
   - In Godot Editor: **Project → Install Android Build Template…** (required for Gradle AAB builds), configure your upload keystore in `game/export_credentials.cfg` (or via `GODOT_ANDROID_KEYSTORE_RELEASE_*` environment variables), and export **`Android (Google Play AAB)`**.
   - **Google Play checklist:**
     - Package ID: `com.quorfee.quirky`
     - ABIs: `arm64-v8a` + `armeabi-v7a` enabled
     - Orientation: Landscape (`window/handheld/orientation=0`) with touch controls auto-enabled on touchscreens
     - App Icon: `game/icon.png` (512×512 official Quirky emblem from `branding/assets/quirky-app-icon-512.png`)

## 4. GitHub Actions CI & Automated Export Builds
- **Continuous Integration (`.github/workflows/ci.yml`):** Runs automatically on every push to `main` and every Pull Request — caches Godot `4.4.1-stable`, imports resources headlessly, runs `game/tests/smoke_test.gd`, and verifies `game/export_presets.cfg.template` hygiene.
- **Automated Export Artifacts (`.github/workflows/export.yml`):**
  - Trigger manually via **Actions → Export Builds (Windows & Android) → Run workflow** (choose `all` / `windows` / `android` and `debug` / `release`), or push a release tag like `v0.1.0`.
  - To produce release-signed Android builds in GitHub Actions, add these **Repository Secrets**:
    - `ANDROID_KEYSTORE_BASE64` — base64-encoded upload keystore (`base64 -w 0 quirky-upload.keystore`)
    - `ANDROID_KEYSTORE_USER` — keystore key alias (e.g. `quirky-upload`)
    - `ANDROID_KEYSTORE_PASSWORD` — keystore / key password
  - If those secrets are not configured yet, the Android workflow automatically falls back to a debug-signed APK so test builds still succeed.
