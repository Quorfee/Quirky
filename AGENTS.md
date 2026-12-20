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
