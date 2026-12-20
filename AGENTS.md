# AGENTS.md — Canonical Working Agreement

This file is the **single source of truth** for every AI agent and human working in this repository.
Tool-specific files (`CLAUDE.md`, `.github/copilot-instructions.md`) are thin pointers back to this file.

## 1. Cast & Roles
Full definitions live in `docs/roles/`. In short:
- **Lead Developer** (Claude Code / Antigravity): Architecture execution, feature implementation, refactoring, local tests.
- **Office Manager** (GitHub / GitHub Copilot): PR hygiene, issue triage, template enforcement, branch/commit checks.
- **Architect's Assistant** (Gemini): First-principles critique, ADR drafting, design alternatives, risk checks.
- **Human Owner**: Final product intent, taste, merge approval, and tie-breaking.

## 2. Core Workflow: PR-Centric & Action-Based
1. **No mystery commits.** Every change starts with an action in `docs/ledger/actions.md` or an issue in `docs/issues/`.
2. **One branch, one purpose.** Work on short-lived branches (`feat/...`, `fix/...`, `chore/...`, `docs/...`).
3. **Log decisions, not just code.** Material technical or design shifts get a short ADR in `docs/adr/` and a line in `docs/ledger/changes.md`.
4. **Small, reviewable PRs.** Use `.github/PULL_REQUEST_TEMPLATE.md` and link the relevant issue/action ID.
5. **Plain English first.** Keep docs readable and free of filler or speculative abstractions.

## 3. Recommended Engine Default
- **Godot 4** is the recommended default engine for new game repos unless overridden during `BOOTSTRAP.md` (see `docs/adr/0001-engine-selection.md`).

## 4. Branding Rules
- All visual/UI work should reference `branding/BRAND.md`.
- Specify colors with **exact RGB values** alongside any descriptive names.

## 5. Core Game Aim (Design North Star)
Every mechanic, AI behavior, level layout, and UI decision in **Quirky** must serve this core aim:
- **Cooperative within species, competitive outside:** The 8 main characters form 4 pet species pairs (Dogs, Cats, Rabbits, Guinea Pigs). Your species pair works **together cooperatively** to defeat the other species pairs — and every rival species pair also cooperates internally while competing fiercely against all other species (whether controlled by humans or AI).
- **Human privileges & total house and garden dominance:** Species pairs battle across indoor rooms and outdoor garden zones to win **human privileges** (impressing human denizens for power-pill boosts and status), with **total house and garden dominance** as the ultimate aim of the game.
- **Reusable core rooms × 4 variants (32-level architecture):** Levels reuse core rooms/zones via data-driven variants (`docs/adr/0002-room-variants-and-seasonal-levels.md`) — indoor rooms are rearranged 4 times by the humans and outdoor garden zones cycle across 4 seasons (e.g., 8 core zones × 4 = 32 playable levels). Always design rooms as reusable shells + lightweight layout/season presets rather than duplicating standalone scenes.
