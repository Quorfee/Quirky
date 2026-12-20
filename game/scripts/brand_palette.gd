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
