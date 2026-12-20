# Game Assets (`game/assets/`)

For `FEAT-0001` (First Playable Slice), all pets, Living Room props, traps, power-ups, and the Human Denizen use crisp procedural cartoon vector drawing (`_draw()`) with thick `rgb(24, 20, 37)` ink outlines and exact RGB team colors from `branding/BRAND.md`.

## Current Runtime Assets
- `branding/quirky-logo-badge.png` — Transparent circular Quirky emblem displayed on the HUD title/setup screen and round victory panel (sourced from `branding/assets/quirky-logo-badge-transparent.png`).
- `../icon.png` — 512×512 Godot/Windows/Android app icon (sourced from `branding/assets/quirky-app-icon-512.png`).

Future PRs will drop hand-drawn sprite sheets, cartoon sound effects, and fonts into subdirectories here:
- `sprites/` — Character sprite sheets (8 pets + Human Denizens)
- `tiles/` — Room and garden tilesets
- `audio/` — Slapstick SFX and cartoon music loops
- `fonts/` — Chunky comic display font + rounded UI font
