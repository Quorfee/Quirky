# Quirky

<p align="center">
  <img src="branding/assets/quirky-logo-badge-transparent.png" alt="Quirky Official Game Logo" width="220" />
</p>

A slapstick cartoon competitive platformer set across a bustling family house and garden — blending the territory-claiming platform action of **Bounty Bob Strikes Back**, the lively multi-tier arcade rooms and power-ups of **Bubble Bobble**, and the sneaky hidden-trap rivalry of **Spy vs. Spy**.

## Core Aim
Your **species pair works together cooperatively** to defeat the other three species pairs — which likewise act as **cooperative pairs within their own species and competitive rivals outside** — battling for **human privileges**, with **total house and garden dominance** as the ultimate aim of the game.

## The Pitch
- **Playable Cast (8 Characters / 4 Cooperative Species Pairs):** Play as one of a pair of **pet dogs**, **pet cats**, **pet rabbits**, or **pet guinea pigs**.
- **Multiplayer & AI Rivals:** Supports multiplayer including **local play**, where each human player picks from the 8-pet roster and the computer controls the remaining pets — always keeping intra-species pair cooperation and inter-species rivalry intact.
- **Core Loop:** Battle across home rooms and garden levels to claim territory, grab household power-ups, and **impress the human denizens** (acting like game-swinging power pills) to earn human privileges and push toward total house and garden dominance.
- **Hidden Species Traps:** Each species can plant and conceal unique traps to temporarily disable rival species or wipe out their territorial progress — and inevitably, the humans walk straight into every trap.
- **Art Style:** Classic Saturday-morning cartoon slapstick inspired by *Tom and Jerry*, *Bugs Bunny*, and *The Simpsons*.

## Engine & Target Platforms
- **Engine:** Godot 4 (see `docs/adr/0001-engine-selection.md` and `profiles/godot4/README.md`)
- **Target Platforms:** **Android** and **Windows** (store releases)
- **Inputs:** Touch / virtual controls + controller on Android; keyboard + multi-gamepad for local multiplayer on Windows.

## Repository Structure
- `AGENTS.md` — Canonical working agreement for humans and AI agents.
- `branding/BRAND.md` — Visual tone, art direction, and exact RGB palette.
- `docs/adr/` — Architecture Decision Records (`0001-engine-selection.md`).
- `docs/ledger/` — `ideas.md`, `changes.md`, and `actions.md`.
- `docs/issues/` — Scoped feature and task specs (`features/0001-first-playable-slice.md`).
- `game/` — Godot 4 project (`project.godot`, `scenes/`, `scripts/`, `assets/`, `tests/`).

## How to Open & Run
1. Install **Godot 4** (4.4+ Standard / GDScript build).
2. Open Godot 4 and import `game/project.godot`.
3. Press **F5** (Play Project) to pick any of the **32 playable levels** (4 indoor rooms × 4 human rearrangements + 4 outdoor garden zones × 4 seasons) and your species pair, track your progress on the **Dominance Map**, and click **START LEVEL BATTLE!**.
4. **Controls:**
   - **Player 1 (Keyboard / Gamepad 1):** `WASD` (or `Arrow Keys` in 1P mode) to move/jump/drop, `E` / `F` / `Shift` to hide a species trap, `Q` / `G` to charm the Human Denizen (Gamepad: `A` Jump, `X` Trap, `B` Charm).
   - **Player 2 (Local 2P Mode / Gamepad 2):** `Arrow Keys` to move/jump/drop, `/` or `Ctrl` to hide a trap, `.` or `Enter` to charm.
   - **Android Touch Controls & Audio:** Touch UI auto-enables on touchscreens (`T` / **Touch UI** on desktop); press `M` or click **SFX: ON** to toggle procedural cartoon sound effects.

## Running Headless Smoke Tests
```bash
godot --headless --path game --import --quit
godot --headless --path game --script res://tests/smoke_test.gd
```
These smoke tests run automatically in GitHub Actions (`.github/workflows/ci.yml`) on every pull request and push to `main`.

## Exporting for Windows & Android
Generate your local `game/export_presets.cfg` from the secret-free template (`game/export_presets.cfg.template`) and follow the store build guide in `docs/guides/export-and-release.md`:
```bash
./scripts/prepare_export_presets.sh --version-name 0.1.0 --version-code 1
```
Automated Windows and Android builds can also be triggered via `.github/workflows/export.yml` (manual dispatch or `v*.*.*` release tags).

