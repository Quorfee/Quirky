# Feature: First Playable Slice — Single-Room Territory, Traps & Clumsy Human

- **ID:** FEAT-0001
- **Status:** Ready
- **Linked Action:** ACT-003
- **Linked ADR:** `docs/adr/0001-engine-selection.md`

## Plain-English Description
Build the smallest playable Godot 4 vertical slice in `game/` that proves **Quirky**'s core slapstick loop is genuinely fun in one home room (**The Living Room**).

Players jump across multi-tier household platforms (*Bubble Bobble* layout) to paint/claim territory tiles (*Bounty Bob Strikes Back* style) for their pet species while dodging rival pets, grabbing a household power-up, planting a hidden species trap (*Spy vs. Spy* style), and trying to impress a wandering Human Denizen — who grants a power-pill boost when impressed *and* inevitably walks straight into any hidden trap in their path.

## Acceptance Criteria
- [ ] Godot 4 project initialized under `game/` following `profiles/godot4/README.md` (`project.godot`, `scenes/`, `scripts/`, `assets/`, `tests/`).
- [ ] **1 playable home room** ("The Living Room") with multi-tier platforms, screen wrap or edge bounds, and claimable platform tiles colored with exact RGB values from `branding/BRAND.md`.
- [ ] **8-character / 4-species roster foundation** (2 Dogs, 2 Cats, 2 Rabbits, 2 Guinea Pigs) playable in the room — supporting at least **1–2 local human players** (keyboard + gamepad, plus basic on-screen touch controls for Android testing) with **AI bots controlling the remaining pets**.
- [ ] **Territory claiming & scoring:** Walking/landing on neutral or rival tiles claims them for your species and updates a live room dominance HUD.
- [ ] **Hidden species traps (v1):** Each species can plant at least 1 concealed trap (visible to teammates, hidden from rivals) that either temporarily stuns a rival pet or wipes a patch of rival territory when sprung.
- [ ] **Human Denizen NPC:** Patrols the room; pets can impress the human to trigger a temporary "Power-Pill" boost (e.g., faster movement + instant rival-tile overwrite), and the human inevitably blunders into any planted trap with a slapstick reaction.
- [ ] **Household power-up (v1):** At least 1 collectible household item spawns periodically (e.g., speed burst or area territory sweep).
- [ ] **Round loop:** Timed match or full-room dominance win condition ends the round, displays winning species, and lets players restart immediately.
- [ ] **Automated smoke check:** Basic headless GDScript test/check under `game/tests/` verifying territory claim, trap trigger, and round completion logic.

## Out of Scope (For Now)
- Multiple house rooms / full campaign progression (comes after slice sign-off).
- Final hand-drawn cartoon sprite sheets, voice acting, and full audio mix (use crisp cartoon placeholder shapes/animations respecting `branding/BRAND.md` RGB palette).
- Online/LAN multiplayer networking (local multiplayer + AI bots first).
- Google Play / Windows Store SDK integration, IAP, and store packaging.
