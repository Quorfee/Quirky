# Feature: Data-Driven Room Variants & First 4-Season Garden Zone

- **ID:** FEAT-0002
- **Status:** Done
- **Linked Action:** ACT-007
- **Linked ADR:** `docs/adr/0002-room-variants-and-seasonal-levels.md`

## Plain-English Description
Refactor our reusable room engine so levels are driven by lightweight **`RoomVariant` presets** instead of hardcoded single-room geometry, unlocking **8 playable levels** across 2 core zones (the foundation for the full 8 × 4 = 32-level house-and-garden campaign):

- **Core Zone 1 — The Living Room (Indoor × 4 Human Rearrangements):**
  1. *Everyday Setup* (balanced classic living room)
  2. *House Party* (wide buffet table + stacked party chairs)
  3. *Moving Day* (towering moving-box stairs & ambush lanes)
  4. *Holiday Chaos* (central gift pyramid & high festive shelves)
- **Core Zone 2 — The Garden Lawn (Outdoor × 4 Seasons):**
  1. *Spring* (planter benches & trellis arch + **Spring Bounce** extra hop)
  2. *Summer* (sun loungers, picnic table & gazebo + **Sunny Breeze**)
  3. *Autumn* (log stacks, wheelbarrow & pergola + **Leaf Cover** stealthy traps)
  4. *Winter* (snowdrifts, frosted bench & shed eaves + **Icy Slide** low-friction skids)

## Acceptance Criteria
- [x] `RoomVariantCatalog` (`game/scripts/room_variant.gd`) defines all 8 presets (4 indoor Living Room rearrangements + 4 outdoor Garden Lawn seasons) with distinct platform geometry, spawns, backdrop themes, and seasonal/rearrangement modifiers.
- [x] `LivingRoom` dynamically loads any preset from `RoomVariantCatalog`, cleanly rebuilding physics platforms, `TerritoryGrid` strips, pet/human spawns, and indoor vs. outdoor cartoon backdrops without duplicating `.tscn` scenes.
- [x] `PetController` honors active variant modifiers (`friction_mult` for Winter Icy Slide, `jump_mult` for Spring Bounce).
- [x] `GameHUD` & `Main` include a clean **Core Zone + Variant selector** on the setup screen, display the active level title & modifier badge in the top bar, and add a **NEXT LEVEL** button on the victory screen to advance through the 8 levels.
- [x] Headless smoke tests (`game/tests/smoke_test.gd`) verify all 8 variants load cleanly, rebuild distinct platform layouts, apply seasonal physics modifiers, and complete rounds on both indoor and outdoor levels.

## Out of Scope (For Now)
- Remaining 6 core zones (Kitchen, Bedroom, Attic/Laundry, Patio, Vegetable Patch, Garden Shed — added once this variant pipeline is validated).
- Full campaign map / persistent save progression across all 32 levels.
