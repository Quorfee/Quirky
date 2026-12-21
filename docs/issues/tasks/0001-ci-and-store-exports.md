# Task: GitHub Actions Headless Godot 4 CI & Windows/Android Store Export Setup

- **ID:** TASK-0001
- **Status:** Done
- **Linked Feature / Action:** `ACT-012`, `docs/adr/0001-engine-selection.md`

## Goal
Automate headless Godot 4 smoke tests on every pull request and push to `main`, and provide a repeatable, secret-free export pipeline for **Windows Desktop** (Microsoft Store / Steam / direct `.exe`) and **Android** (debug APK & Google Play AAB) while respecting `ADR-0001` (keeping `game/export_presets.cfg`, `game/export_credentials.cfg`, and `exports/` gitignored).

## Steps
- [x] Add `.github/workflows/ci.yml` to cache Godot `4.4.1-stable`, import project assets headlessly, run `game/tests/smoke_test.gd`, and validate export preset template generation.
- [x] Add versioned secret-free `game/export_presets.cfg.template` defining **Windows Desktop**, **Android (APK)**, and **Android (Google Play AAB)** presets.
- [x] Add `scripts/prepare_export_presets.sh` (and PowerShell companion `scripts/prepare_export_presets.ps1`) to hydrate `game/export_presets.cfg` locally or in CI without committing credentials.
- [x] Add `.github/workflows/export.yml` for on-demand (`workflow_dispatch`) and tag-triggered (`v*`) Windows and Android artifact builds.
- [x] Document local export setup, keystore handling, and Windows/Android store release checklists in `docs/guides/export-and-release.md` and link from `README.md`.
- [x] Verify headless smoke tests and a real headless Windows export locally with Godot `4.4.1-stable`.

## Verification
- `godot --headless --path game --import --quit` succeeds cleanly.
- `godot --headless --path game --script res://tests/smoke_test.gd` passes all assertions (exit code `0`).
- `./scripts/prepare_export_presets.sh` generates `game/export_presets.cfg` cleanly and `git status` confirms `game/export_presets.cfg` and `exports/` stay ignored.
- Headless Windows Desktop export completes and produces `exports/windows/Quirky.exe`.
- Workflow YAML files validate cleanly with Python YAML parser and pass on GitHub Actions after push.
