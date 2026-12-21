# Feature: Full 32-Level House & Garden Campaign + Dominance Tracker

- **ID:** FEAT-0004
- **Status:** Done
- **Linked Action:** ACT-011
- **Linked ADR:** `docs/adr/0002-room-variants-and-seasonal-levels.md`

## Plain-English Description
Complete **ADR-0002**'s full **8 Core Zones × 4 Variants = 32 Playable Levels** house-and-garden roster and add a persistent **House & Garden Dominance Campaign Tracker** so every round won pushes your cooperative species pair closer to **total house and garden dominance**.

### 4 New Core Zones (16 New Levels → 32 Total)
- **Indoor 3 — The Bedroom (× 4 Human Rearrangements):** *Tidy Morning* (bouncy mattress), *Laundry Mountain* (sock-pile trap stealth), *Pillow Fort* (super pillow bounce), *Redecorating Day*.
- **Indoor 4 — Attic & Laundry (× 4 Human Rearrangements):** *Wash Day* (soapy suds slide), *Storage Maze* (dusty alcove trap stealth), *Craft & Hobby*, *Garage Sale Clearout*.
- **Outdoor 3 — The Vegetable Patch (× 4 Seasons):** *Spring* (Spring Sprout hop), *Summer*, *Autumn* (Harvest Leaves stealth), *Winter* (Frozen Furrows icy slide).
- **Outdoor 4 — The Garden Shed (× 4 Seasons):** *Spring* (Spring Lawn Bounce), *Summer*, *Autumn* (Leaf Drift Cover), *Winter* (Icicle Roof icy slide).

## Acceptance Criteria
- [x] `RoomVariantCatalog` defines all **8 Core Zones × 4 Variants = 32 playable levels** (4 indoor rooms × 4 human rearrangements + 4 outdoor garden zones × 4 seasons).
- [x] `LivingRoom` renders distinct cartoon backdrops for all 8 core zones (Bedroom, Attic & Laundry, Vegetable Patch, Garden Shed joining Living Room, Kitchen, Garden Lawn, and Patio).
- [x] `CampaignProgress` (`game/scripts/campaign_progress.gd`) records winning species pairs per level (out of 32), tracks core zone dominance (out of 8) and Human Privilege stars, persists to JSON under `user://`, and supports clean reset.
- [x] `GameHUD` & `Main` present a tidy 2×4 Core Zone grid (8 zones), tint conquered variants with the owning species' exact RGB color, record winners on round finish, and provide a **Dominance Map** overlay showing live House & Garden Dominance progress across all 32 levels.
- [x] Headless smoke tests (`game/tests/smoke_test.gd`) verify all 32 levels load cleanly with distinct layouts, all 4 outdoor zones cover all 4 seasons, and `CampaignProgress` accurately saves, reloads, computes zone dominance, and resets.

## Out of Scope (For Now)
- Distinct species-specific trap physics upgrades (`ACT-004`).
- Cloud sync / online leaderboards across Android & Windows devices.
