# Feature: Full Household Power-Ups Lineup (Spilled Dish-Soap, Rubber Ducky Shield & Pair Frenzy)

- **ID:** FEAT-0006
- **Status:** Done
- **Linked Action / Idea:** `ACT-013`, `IDEA-004`
- **Owner Role:** Lead Developer

## Goal
Expand Quirky's *Bubble Bobble*-style dynamic household pickups from 3 starter items to the full 6-item slapstick lineup from `IDEA-004`, deepening intra-species pair cooperation and inter-species cartoon chaos across all 32 levels.

## Power-Up Roster (`HouseholdPowerUp.Kind`)
1. **Vacuum Turbo (`VACUUM_TURBO`)** — Existing speed & jump surge for the collector.
2. **Feather Duster (`FEATHER_DUSTER`)** — Existing instant radial territory sweep (`145px`).
3. **Treat Jar (`TREAT_JAR`)** — Existing `+45` Human Impression charm boost.
4. **Spilled Dish-Soap (`DISH_SOAP`)** *(New)* — Grants a slippery high-speed skate slide (`1.42x` speed, low friction) and leaves live **Soapy Suds Puddles** (`SoapPuddle`) that boost teammates while causing rival pets and the clumsy Human Denizen to slip with slapstick bubble bursts.
5. **Rubber Ducky Shield (`RUBBER_DUCKY`)** *(New)* — Wraps the pet in a cartoon bubble + bobbing rubber ducky that absorbs and defuses the next rival trap, Rolling Hay-Ball, or Soap Puddle with a squeak bounce instead of stunning or wiping territory.
6. **Catnip / Treat Frenzy (`CATNIP_FRENZY`)** *(New)* — Cooperative pair-wide surge activating simultaneously on **both** teammates in the collecting species pair (`1.30x` speed, wider `42px` territory claim radius, and `2x` trap cooldown recovery).

## Design Constraints
- Follow `AGENTS.md`: cooperative within species (teammates benefit from Pair Frenzy and never slip on their own pair's soap puddles), fiercely competitive outside.
- Follow `branding/BRAND.md`: exact RGB colors (`SUNSHINE_YELLOW`, `SKY_BLUE`, `SLAPSTICK_RED`, `INK_BLACK`, `PAPER_WHITE`, and species team colors) with bold cartoon outlines.
- Zero external asset dependencies: procedural cartoon visuals (`_draw()`), `SlapstickBurst.Kind.SOAP_BUBBLES`, and 3 new procedural `CartoonSFX` clips (`soap_slip`, `ducky_squeak`, `frenzy_jingle`).

## Acceptance Criteria
- [x] All 6 `HouseholdPowerUp.Kind` pickups spawn dynamically in `LivingRoom` and render distinct cartoon icons.
- [x] `DISH_SOAP` applies soapy slide physics and spawns `SoapPuddle` hazards harmless to own species pair, slippery to rival pets and the Human Denizen.
- [x] `RUBBER_DUCKY` grants an active shield that blocks and defuses a rival trap, Rolling Hay-Ball, or rival Soap Puddle and consumes itself with `ducky_squeak` SFX.
- [x] `CATNIP_FRENZY` buffs BOTH teammates in the collecting pet's species pair simultaneously (wider claim radius, speed boost, faster trap cooldown).
- [x] `PetAI` prioritizes high-value pickups (`CATNIP_FRENZY`, `RUBBER_DUCKY`) while still spacing away from its species partner.
- [x] `CartoonSFX` synthesizes and plays `soap_slip`, `ducky_squeak`, and `frenzy_jingle` (14 total procedural clips).
- [x] Headless `smoke_test.gd` covers all 3 new power-ups, `SoapPuddle`, shield deflection, Pair Frenzy, and new SFX cues, and passes on Godot `4.4.1-stable`.
