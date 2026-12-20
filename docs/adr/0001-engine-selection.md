# ADR-0001: Engine Selection (Godot 4)

- **Status:** Accepted
- **Date:** 2026-12-20
- **Deciders:** Human Owner, Lead Developer, Architect's Assistant

## Context
**Quirky** is a 2D slapstick cartoon competitive platformer (*Bounty Bob Strikes Back* × *Bubble Bobble* × *Spy vs. Spy*) featuring 8 pet characters (4 species pairs), local and multiplayer modes, single-screen home "room" levels, hidden traps, and wandering human NPCs. It must ship cleanly to **Android** and **Windows** via their respective stores, while supporting fast AI-assisted iteration with readable Git diffs.

## Decision
Use **Godot 4** (GDScript-first, 2D renderer) as the engine for **Quirky**.

Key reasons:
- **Cross-platform store targets:** First-class export templates for Android (Google Play AAB/APK) and Windows (store-ready executables).
- **2D cartoon & platformer ergonomics:** Built-in `CharacterBody2D`, `TileMapLayer`, `AnimationPlayer`, and `AnimatedSprite2D` fit tight arcade platforming and expressive cartoon animation without heavy boilerplate.
- **Flexible multiplayer & input:** `InputMap` supports simultaneous local players (keyboard + multiple gamepads on Windows; touch/virtual controls + Bluetooth controllers on Android), with built-in high-level networking hooks if online play is added later.
- **AI & PR-friendly format:** Plain-text `.tscn`, `.tres`, and `.gd` files diff cleanly in GitHub PR reviews.

## Consequences
- Game source will live under `game/` following `profiles/godot4/README.md` (`project.godot`, `scenes/`, `scripts/`, `assets/`, `tests/`).
- `.godot/`, `export_presets.cfg`, and `exports/` remain excluded via `.gitignore`.
- Store-specific integrations (Google Play Billing/Services, Windows Store/Steam SDKs) will be isolated behind thin platform adapter scripts when we reach release prep.
