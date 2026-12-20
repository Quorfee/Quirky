# Changes Ledger

Chronological log of meaningful repository, architecture, and design changes.

| Date | Area | Change | Linked PR / ADR |
|---|---|---|---|
| 2026-12-20 | Repo | Unpacked `ai-gamedev-bootstrap-template`, merged `.gitignore`, and seeded **Quirky** project docs, brand palette, ledgers, and `FEAT-0001`. | PR #1 / `ADR-0001` |
| 2026-12-20 | Engine | Accepted **Godot 4** as the engine for Android and Windows store targets. | `docs/adr/0001-engine-selection.md` |
| 2026-12-20 | Design / Docs | Codified core game aim in `AGENTS.md`, `README.md`, `template.manifest.json`, `FEAT-0001`, and ledgers: cooperative intra-species pairs vs. competitive rival pairs for human privileges and total house and garden dominance. | PR #2 (`ACT-006`) |
| 2026-12-20 | Gameplay / Godot 4 | Built `FEAT-0001` first playable slice under `game/`: The Living Room, 8 pets (4 cooperative species pairs), cooperative pair AI, Bounty-Bob claimable territory tiles, hidden Spy-vs-Spy species traps, household power-ups, clumsy Human Denizen NPC with Human Privileges power-pill surge, 1P/2P + gamepad + Android touch controls, and headless smoke tests. | PR #3 (`ACT-003`) |
| 2026-12-20 | Level Architecture | Accepted `ADR-0002`: reuse core rooms/zones × 4 variants (4 human rearrangements indoors, 4 seasons outdoors — e.g. 8 core zones → 32 playable levels) via data-driven presets. | PR #4 / `ADR-0002` (`ACT-008`) |
| 2026-12-20 | Gameplay / Levels | Implemented `FEAT-0002` data-driven `RoomVariantCatalog` (4 Living Room human rearrangements + 4 Garden Lawn seasons = 8 playable levels), seasonal physics/stealth modifiers (Spring Bounce, Autumn Leaf Cover, Winter Icy Slide), jump-arc tuning, HUD zone/variant selector, Next Level progression, and expanded headless smoke tests. | PR #5 (`ACT-007`) |
| 2026-12-20 | Gameplay / Audio | Implemented `FEAT-0003`: expanded to **16 playable levels** (added Kitchen × 4 human rearrangements + Patio × 4 seasons with dedicated backdrops & modifiers) and built zero-dependency procedural `CartoonSFX` audio synthesizer (9 slapstick cues + mute toggle). | PR #6 (`ACT-009`) |
| 2026-12-20 | Branding / Godot 4 | Added official Quirky circular spy-emblem logo assets (`quirky-logo-banner.png`, `quirky-logo-emblem.png`, `quirky-logo-badge-transparent.png`, `quirky-app-icon-512.png`), documented exact seal RGB colors (`rgb(242, 237, 223)`, `rgb(20, 13, 12)`, `rgb(53, 38, 33)`) alongside the cartoon gameplay palette in `branding/BRAND.md`, featured the emblem in `README.md`, wired `game/icon.png` into `project.godot`, displayed the badge on HUD title/victory overlays, and added smoke test assertions. | `feat/game-logo-branding` (`ACT-010`) |
