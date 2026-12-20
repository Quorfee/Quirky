# Feature: Kitchen & Patio Core Zones (16 Playable Levels) + Cartoon SFX

- **ID:** FEAT-0003
- **Status:** Done
- **Linked Action:** ACT-009
- **Linked ADR:** `docs/adr/0002-room-variants-and-seasonal-levels.md`

## Plain-English Description
Expand **Quirky** from 8 to **16 playable levels** by adding two new reusable core zones (each × 4 variants) to `RoomVariantCatalog` — **The Kitchen** (4 human rearrangements) and **The Patio** (4 outdoor seasons) — and add a lightweight procedural **CartoonSFX** audio synthesizer so every jump, tile claim, trap snap, power-up, Human Privilege surge, clumsy Human tumble, and victory fanfare pops with classic Saturday-morning cartoon energy on both Windows and Android.

- **Core Zone 3 — The Kitchen (Indoor × 4 Human Rearrangements):**
  1. *Breakfast Rush* (balanced island & counter loops)
  2. *Baking Day* (flour-dusted counters with light slide momentum)
  3. *Dinner Party* (wide serving counters & high pot rack)
  4. *Midnight Raid* (moonlit kitchen with sneaky trap stealth cover)
- **Core Zone 4 — The Patio (Outdoor × 4 Seasons):**
  1. *Spring* (deck steps, flower-pot stands & pergola + **Spring Dew Hop**)
  2. *Summer* (deck chairs, BBQ bar & umbrella canopy + **BBQ Sprint**)
  3. *Autumn* (firepit bench & leaf-draped pergola + **Leaf Cover** trap stealth)
  4. *Winter* (frosted deck planks & icicle awning + **Icy Slide**)

## Acceptance Criteria
- [x] `RoomVariantCatalog` defines **4 Core Zones × 4 Variants = 16 playable levels** (Living Room × 4, Kitchen × 4, Garden Lawn × 4, Patio × 4).
- [x] `LivingRoom` renders distinct cartoon backdrops for Kitchen (checkerboard floor wainscot, fridge/stove/pots, day vs. moonlit window) and Patio (brick wall, deck railing, pergola/umbrella, string lights + seasonal weather).
- [x] `CartoonSFX` (`game/scripts/cartoon_sfx.gd`) synthesizes procedural `AudioStreamWAV` cartoon sounds (jump boing, tile pop, trap plant, trap snap, clumsy human slide-whistle blunder, charm chirp, power-up chime, Human Privileges fanfare, and victory jingle) with pooling and a mute toggle (`M` key + HUD button).
- [x] `GameHUD` cleanly lists all 4 Core Zones × 4 Variants (16 levels) in the setup picker and includes an SFX mute toggle.
- [x] Headless smoke tests (`game/tests/smoke_test.gd`) verify all 16 levels load with distinct geometries, Kitchen & Patio variants apply their modifiers cleanly, and `CartoonSFX` initializes and triggers all cues without errors.

## Out of Scope (For Now)
- Remaining 4 core zones to reach 32 levels (Bedroom, Attic/Laundry, Vegetable Patch, Garden Shed).
- Background music loops and external recorded voice lines.
