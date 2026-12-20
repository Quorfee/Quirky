# Brand Identity

> Status: Approved vibrant cartoon gameplay palette + official spy-emblem logo integrated (`ACT-010`).

## Project Name & Tagline
- **Working Title:** Quirky
- **Tagline:** *Claim the house. Charm the humans. Spring the trap.* (working)
- **Tone / Vibe:** Classic slapstick cartoon mayhem inspired by *Tom and Jerry*, *Bugs Bunny / Looney Tunes*, and *The Simpsons* — bold ink outlines, expressive squash-and-stretch animations, bright cel-shaded colors, and cozy suburban home rooms turned into chaotic pet battlegrounds, paired with a mischievous *Spy vs. Spy* secret-agent emblem seal.

## Official Logo & Stamp Identity
![Quirky Official Emblem](assets/quirky-logo-badge-transparent.png)

- **Design:** A circular distressed rubber-stamp seal framing all four playable pet species in secret-agent trench coats, fedoras, and dark shades — **Dog** (lit cartoon bomb), **Cat** (walkie-talkie/detonator), **Rabbit** (lit cartoon bomb), and **Guinea Pig** (magnifying glass).
- **Relationship to Gameplay Palette:** Gameplay scenes, territory tiles, and HUD bars retain the bright Saturday-morning cartoon RGB palette below so all four species pairs read instantly on Android phones and Windows displays. The monochrome cream-and-ink seal serves as **Quirky's official emblem, app icon, title-screen crest, and victory stamp**.

## Color Palette (Exact RGB Required)

### Core UI, Ink & Environment
| Role | Name | RGB | Usage |
|---|---|---|---|
| Primary | Cartoon Sunshine Yellow | `rgb(255, 217, 15)` | Main accent, title highlights, "Human Impressed" power-pill aura |
| Secondary | Slapstick Red | `rgb(230, 57, 70)` | Trap triggers, danger cues, comic impact bursts |
| Accent | Cartoon Sky Blue | `rgb(45, 156, 219)` | Buttons, secondary HUD accents, household power-ups |
| Background | Living Room Cream | `rgb(255, 245, 214)` | Warm base wall/UI panel surface |
| Foreground | Classic Ink Black | `rgb(24, 20, 37)` | Bold cartoon outlines, primary text, shadows |
| Highlight | Paper White | `rgb(255, 255, 255)` | Speech/thought bubbles, specular highlights, text on dark surfaces |

### Official Logo Seal & Stamp Colors
| Role | Name | RGB | Usage |
|---|---|---|---|
| Seal Paper | Vintage Seal Cream | `rgb(242, 237, 223)` | Official logo banner, square emblem, app icon background, and inner seal paper |
| Seal Ink | Distressed Stamp Ink | `rgb(20, 13, 12)` | Outer distressed ring, trench-coat silhouettes, and primary logo linework |
| Seal Mid-Tone | Sepia Ring Ink | `rgb(53, 38, 33)` | Inner circular ring border and distressed ink mid-tones |

### Species Team & Territory Colors
Distinct high-contrast hues so all four pet species read instantly on both phone screens and desktop monitors:

| Species (Pair) | Name | RGB | Usage |
|---|---|---|---|
| Dogs (2) | Golden Biscuit Amber | `rgb(235, 149, 50)` | Dog claimed tiles, HUD badges, trap markers |
| Cats (2) | Mischief Plum Purple | `rgb(142, 68, 173)` | Cat claimed tiles, HUD badges, trap markers |
| Rabbits (2) | Carrot-Top Meadow Green | `rgb(46, 204, 113)` | Rabbit claimed tiles, HUD badges, trap markers |
| Guinea Pigs (2) | Squeak Berry Pink | `rgb(240, 98, 146)` | Guinea pig claimed tiles, HUD badges, trap markers |
| Human Denizens | Cozy Denim Blue | `rgb(68, 108, 179)` | Human NPC clothing/indicator, "impressed" meter ring |

## Visual Direction
- **Linework:** Thick, consistent dark ink outlines (`rgb(24, 20, 37)`) around characters, props, and interactive tiles so gameplay silhouettes pop cleanly against warm room backgrounds.
- **Animation:** Snappy cartoon smears, anticipation frames, squash-and-stretch jumps, and exaggerated slapstick reactions when humans stumble into hidden traps.
- **Readability:** Claimed platform tiles show an unmistakable color wash + species motif (paw print, claw mark, bunny hop, tiny guinea-pig trail) for colorblind-friendly distinction.

## Typography
- **Display / Headings:** Chunky hand-lettered comic/cartoon display font (bold, slightly bouncy baseline, thick `rgb(24, 20, 37)` outline).
- **Body / UI:** Clean, rounded geometric sans-serif legible at small Android screen sizes and Windows 1080p/4K displays.

## Assets
Official logo files live in `branding/assets/` and are mirrored into `game/` for runtime use:
- `branding/assets/quirky-logo-banner.png` — Original 640×360 widescreen logo on `rgb(242, 237, 223)` cream.
- `branding/assets/quirky-logo-emblem.png` — 440×440 square emblem on `rgb(242, 237, 223)` cream with complete outer circular ring.
- `branding/assets/quirky-logo-badge-transparent.png` — 440×440 circular seal with transparent exterior (mirrored at `game/assets/branding/quirky-logo-badge.png` for the Godot title and victory screens).
- `branding/assets/quirky-app-icon-512.png` — 512×512 square app icon with safe-zone padding (mirrored at `game/icon.png` and wired into `game/project.godot`).
