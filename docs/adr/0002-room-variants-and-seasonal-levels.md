# ADR-0002: Reusable Core Rooms × 4 Variants (32 Playable Levels)

- **Status:** Accepted
- **Date:** 2026-12-20
- **Deciders:** Human Owner, Lead Developer, Architect's Assistant

## Context
**Quirky** aims for **total house and garden dominance** with classic arcade longevity (*Bounty Bob Strikes Back* / *Bubble Bobble* level variety), while keeping art production, Godot scene maintenance, and store app size lean for Android and Windows. Building 32 completely unrelated one-off scenes would multiply art and maintenance costs unnecessarily, whereas re-using familiar home rooms and garden spaces in fresh, comic ways directly fits the game's suburban slapstick theme.

## Decision
Structure the campaign around a compact roster of **reusable core rooms and garden zones**, each multiplied into **4 playable level variants** (e.g., **8 core zones × 4 variants = 32 playable levels**):

1. **Indoor Core Rooms (× 4 Human Rearrangements):**
   - Humans periodically rearrange the contents and furniture of each indoor room (for example: *Everyday Layout*, *Cleaning / Moving Day*, *House Party*, and *Holiday / DIY Chaos*).
   - Rearranging furniture alters platform geometry, vertical jump paths, trap choke points, and Human Denizen patrol routes while reusing the room's base architecture and art kit.
2. **Outdoor Garden Core Zones (× 4 Seasons):**
   - Each outdoor garden zone plays across **Spring**, **Summer**, **Autumn**, and **Winter**.
   - Seasonal shifts change platform props, palette accents (staying anchored to `branding/BRAND.md`), and playful environmental twists (e.g., Spring puddles, Summer sprinklers/furniture, Autumn leaf piles that help conceal traps, Winter icy slides/snowdrifts).
3. **Data-Driven Godot 4 Representation:**
   - Do **not** duplicate 32 standalone `.tscn` level scenes.
   - Represent each playable level as a reusable **Core Zone Shell** + a lightweight **Variant Preset** (platform definitions, spawn points, prop/hazard tags, seasonal/rearrangement modifiers, and level title) loaded by a shared room controller.

### Example 32-Level Target Breakdown (8 Core Zones × 4)
- **4 Indoor Core Rooms (× 4 rearrangements = 16 levels):** Living Room, Kitchen, Bedroom, Attic / Laundry Room.
- **4 Outdoor Garden Zones (× 4 seasons = 16 levels):** Patio, Lawn, Vegetable Patch, Garden Shed.

*(Exact room list can be adjusted without changing the underlying `Core Zone × 4 Variant` architecture.)*

## Consequences
- **4× level content per art kit:** Every new indoor room or garden zone immediately unlocks 4 distinct playable levels.
- **Clean PR diffs:** Adding or balancing a rearrangement or season edits a compact data preset instead of duplicating scene trees or gameplay scripts.
- **Next implementation step:** Refactor `LivingRoom`'s hardcoded platform array into a reusable `RoomVariant` preset format so all 4 Living Room rearrangements and future indoor/outdoor zones share one pipeline.
