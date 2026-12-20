# Quirky

A slapstick cartoon competitive platformer set inside a bustling family home — blending the territory-claiming platform action of **Bounty Bob Strikes Back**, the lively multi-tier arcade rooms and power-ups of **Bubble Bobble**, and the sneaky hidden-trap rivalry of **Spy vs. Spy**.

## The Pitch
- **Playable Cast (8 Characters / 4 Species Pairs):** Play as one of a pair of **pet dogs**, **pet cats**, **pet rabbits**, or **pet guinea pigs**.
- **Multiplayer & AI Rivals:** Supports multiplayer including **local play**, where each human player picks from the 8-pet roster and the computer controls the remaining pets.
- **Core Loop:** Battle across home-based "room" platform levels to dominate each room's territory, grab household power-ups, and **impress the human denizens** (acting like game-swinging power pills).
- **Hidden Species Traps:** Each species can plant and conceal unique traps to temporarily disable rival pets or wipe out their territorial progress — and inevitably, the humans walk straight into every trap.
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
- `game/` — *(Created in `0001-first-playable-slice`)* Godot 4 project (`project.godot`, `scenes/`, `scripts/`, `assets/`, `tests/`).

## How to Open & Run
Once `0001-first-playable-slice` adds `game/project.godot`:
1. Install **Godot 4** (Standard / GDScript build).
2. Open Godot 4 and import `game/project.godot`.
3. Press **F5** (Play Project) to launch the current room slice.
