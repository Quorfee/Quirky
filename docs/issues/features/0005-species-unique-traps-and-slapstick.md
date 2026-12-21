# Feature: Distinct Species-Unique Trap Mechanics & Slapstick Juice

- **ID:** FEAT-0005
- **Status:** Done
- **Linked Action:** ACT-004
- **Linked Ideas:** `IDEA-003`, `IDEA-005`

## Plain-English Description
Elevate **Quirky**'s *Spy vs. Spy* hidden-trap rivalry so each of the 4 cooperative pet species pairs has its own unmistakable, slapstick signature trap — always harmless to your species partner, devastating to rival species pairs, and **inevitably blundered into by the Human Denizen** — paired with classic cartoon particle bursts (`SlapstickBurst`) and spring/tumble sound effects.

### Species Trap Matrix
| Species Pair | Trap Name | Signature Behavior | Human Blunder Slapstick |
|---|---|---|---|
| **Dogs** | *Squeaky Bone Pit* | Emits cartoon squeak ripples that subtly lure nearby rivals & Humans toward the pit; long dizzy bonk stun (`2.2s`). | Steps straight toward the squeak and bonks into the pit! |
| **Cats** | *Yarn Tripwire* | Wide rival-territory wipe (`150 px`) + wraps rival in purple yarn, applying a `3.5s` **Yarn Tangle Slow** (`0.45×` speed). | Tangles ankles in yarn for an extended `2.6s` stumble! |
| **Rabbits** | *Spring Burrow* | Catapults rival pets sky-high (`velocity.y = -760`) with a *Looney Tunes* coil-spring BOING! | Launches the Human skyward (`velocity.y = -620`)! |
| **Guinea Pigs** | *Rolling Hay-Ball* | Launches a live `RollingHayBall` tumbling across platforms, wiping rival tiles & bowling over rival pets while rolling harmlessly past Guinea Pig teammates. | Bowls over the Human Denizen in its path! |

## Acceptance Criteria
- [x] `SpeciesData` defines distinct `trap_behavior` identifiers (`lure_pit`, `yarn_snare`, `spring_launch`, `rolling_hayball`) and tuning constants for all 4 species.
- [x] `SlapstickBurst` (`game/scripts/slapstick_particles.gd`) renders cartoon ink-outlined dust puffs, comic stars, floating charm hearts, and trap burst shapes using `BrandPalette` RGB colors.
- [x] `RollingHayBall` (`game/scripts/rolling_hayball.gd`) rolls across platforms (wrapping side doorways), wipes rival territory tiles along its path, stuns rival pets & trips the Human Denizen, and remains completely harmless to Guinea Pig teammates.
- [x] `PetController` supports `apply_yarn_tangle()` (speed slow + visual cartoon yarn loops) and `apply_spring_launch()` (mega upward launch), and emits jump/landing dust bursts.
- [x] `HumanDenizen` responds distinctly to each trap (extra stumble duration on Yarn Tripwire, sky-high launch on Spring Burrow, gentle pull toward Squeaky Bone Pit, and bowling tumble from Rolling Hay-Ball).
- [x] `CartoonSFX` adds procedural `spring_boing` and `hayball_roll` cartoon cues.
- [x] Headless smoke tests (`game/tests/smoke_test.gd`) verify all 4 signature trap behaviors individually (lure pull, Yarn Tangle slow, Spring Burrow mega launch on pet & Human, and Rolling Hay-Ball teammate immunity + rival wipe/hit + Human tumble).

## Out of Scope (For Now)
- Secondary trap unlocks per species (1 signature trap per species for v1 balance).
- Online networked trap synchronization.
