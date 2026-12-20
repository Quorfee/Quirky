# Feature: First Playable Slice — Single-Room Territory, Traps & Clumsy Human

- **ID:** FEAT-0001
- **Status:** Ready
- **Linked Action:** ACT-003
- **Linked ADR:** `docs/adr/0001-engine-selection.md`

## Plain-English Description
Build the smallest playable Godot 4 vertical slice in `game/` that proves **Quirky**'s core slapstick loop is genuinely fun in one home room (**The Living Room**), establishing the foundation for total **house and garden dominance**.

Your **species pair works together cooperatively** to defeat the other three species pairs — which likewise cooperate within their own species and compete against all other species — jumping across multi-tier household platforms (*Bubble Bobble* layout) to claim territory (*Bounty Bob Strikes Back* style), grab household power-ups, plant hidden species traps (*Spy vs. Spy* style), and win **human privileges** by impressing a wandering Human Denizen (who grants a power-pill boost when impressed *and* inevitably walks straight into any hidden trap in their path).

## Acceptance Criteria
- [ ] Godot 4 project initialized under `game/` following `profiles/godot4/README.md` (`project.godot`, `scenes/`, `scripts/`, `assets/`, `tests/`).
- [ ] **1 playable home room** ("The Living Room") with multi-tier platforms, screen wrap or edge bounds, and claimable platform tiles colored with exact RGB values from `branding/BRAND.md`.
- [ ] **8-character / 4 cooperative species pairs** (2 Dogs, 2 Cats, 2 Rabbits, 2 Guinea Pigs) playable in the room — supporting at least **1–2 local human players** (keyboard + gamepad, plus basic on-screen touch controls for Android testing) with **AI bots controlling the remaining pets**.
- [ ] **Intra-species cooperation & inter-species rivalry:** Each species pair shares territory ownership, score, trap immunity/visibility, and win status; AI teammates coordinate with their partner (whether human or AI) while competing against the other three species pairs.
- [ ] **Territory claiming & scoring:** Walking/landing on neutral or rival tiles claims them for your species pair and updates a live room dominance HUD.
- [ ] **Hidden species traps (v1):** Each species can plant at least 1 concealed trap (visible and harmless to your species partner, hidden from rival species) that either temporarily stuns a rival pet or wipes a patch of rival territory when sprung.
- [ ] **Human Denizen NPC & Human Privileges:** Patrols the room; species pairs can impress the human to win temporary **human privileges** (power-pill boost: faster movement + instant rival-tile overwrite), and the human inevitably blunders into any planted trap with a slapstick reaction.
- [ ] **Household power-up (v1):** At least 1 collectible household item spawns periodically (e.g., speed burst or area territory sweep).
- [ ] **Round loop:** Timed match or full-room dominance win condition ends the round, awards room dominance and human privileges to the winning species pair, and lets players restart immediately.
- [ ] **Automated smoke check:** Basic headless GDScript test/check under `game/tests/` verifying pair territory claiming, teammate trap immunity vs. rival trap trigger, and round completion logic.

## Out of Scope (For Now)
- Additional indoor rooms and outdoor garden zones / full house-and-garden campaign progression (comes after slice sign-off).
- Final hand-drawn cartoon sprite sheets, voice acting, and full audio mix (use crisp cartoon placeholder shapes/animations respecting `branding/BRAND.md` RGB palette).
- Online/LAN multiplayer networking (local multiplayer + AI bots first).
- Google Play / Windows Store SDK integration, IAP, and store packaging.
