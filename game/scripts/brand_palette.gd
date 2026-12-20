class_name BrandPalette
extends RefCounted
## Exact RGB color palette sourced directly from branding/BRAND.md.
## Every visual, tile, character, trap, and HUD widget references this table.

# Core UI, Ink & Environment
const SUNSHINE_YELLOW := Color8(255, 217, 15)      # rgb(255, 217, 15) - Primary / Power-Pill aura
const SLAPSTICK_RED := Color8(230, 57, 70)         # rgb(230, 57, 70)  - Secondary / Trap alerts
const SKY_BLUE := Color8(45, 156, 219)             # rgb(45, 156, 219) - Accent / UI controls / Power-ups
const LIVING_ROOM_CREAM := Color8(255, 245, 214)   # rgb(255, 245, 214)- Warm base wall/UI surface
const INK_BLACK := Color8(24, 20, 37)              # rgb(24, 20, 37)   - Cartoon outlines & primary text
const PAPER_WHITE := Color8(255, 255, 255)         # rgb(255, 255, 255)- Highlights & speech bubbles

# Official Logo Seal & Stamp Colors (branding/BRAND.md)
const SEAL_CREAM := Color8(242, 237, 223)          # rgb(242, 237, 223)- Logo seal paper cream
const SEAL_INK := Color8(20, 13, 12)               # rgb(20, 13, 12)   - Logo seal distressed ink
const SEAL_SEPIA := Color8(53, 38, 33)             # rgb(53, 38, 33)   - Logo inner ring & mid-tone sepia

# Species Team & Territory Colors
const DOGS_AMBER := Color8(235, 149, 50)           # rgb(235, 149, 50) - Dogs (2)
const CATS_PURPLE := Color8(142, 68, 173)          # rgb(142, 68, 173) - Cats (2)
const RABBITS_GREEN := Color8(46, 204, 113)        # rgb(46, 204, 113) - Rabbits (2)
const GUINEA_PIGS_PINK := Color8(240, 98, 146)     # rgb(240, 98, 146) - Guinea Pigs (2)
const HUMAN_DENIM_BLUE := Color8(68, 108, 179)     # rgb(68, 108, 179) - Human Denizens

# Derived Living Room neutral surface tints (built from BRAND.md colors)
const NEUTRAL_TILE_FILL := Color8(232, 220, 190)
const FURNITURE_WOOD := Color8(168, 112, 66)
const WALLPAPER_STRIPE := Color8(248, 235, 198)

# Derived Outdoor Garden seasonal backdrop tints (anchored to BRAND.md palette)
const GARDEN_SPRING_SKY := Color8(186, 232, 250)
const GARDEN_SUMMER_SKY := Color8(135, 206, 245)
const GARDEN_AUTUMN_SKY := Color8(255, 222, 173)
const GARDEN_WINTER_SKY := Color8(214, 232, 248)
const GARDEN_LAWN_EARTH := Color8(118, 170, 92)
const GARDEN_AUTUMN_EARTH := Color8(194, 124, 58)
const GARDEN_WINTER_SNOW := Color8(242, 248, 255)
const GARDEN_FENCE_WOOD := Color8(212, 174, 126)

# Derived Kitchen & Patio backdrop tints (anchored to BRAND.md palette)
const KITCHEN_MINT_WALL := Color8(226, 246, 236)
const KITCHEN_MIDNIGHT_WALL := Color8(56, 66, 102)
const KITCHEN_COUNTER_SLATE := Color8(136, 152, 170)
const KITCHEN_COPPER := Color8(214, 134, 72)
const PATIO_BRICK := Color8(198, 114, 92)
const PATIO_DECK_WOOD := Color8(186, 132, 84)
const PATIO_STONE := Color8(188, 184, 176)

# Derived Bedroom, Attic/Laundry, Vegetable Patch & Garden Shed tints
const BEDROOM_SOFT_CREAM := Color8(255, 240, 232)
const BEDROOM_QUILT_BLUE := Color8(122, 168, 214)
const ATTIC_WARM_TIMBER := Color8(186, 144, 98)
const ATTIC_WALL := Color8(242, 232, 214)
const VEG_SOIL_BROWN := Color8(132, 92, 62)
const SHED_CLAPBOARD := Color8(164, 122, 82)
