# Bootstrap Protocol (AI Lead Developer Instructions)

> **Status: COMPLETE (2026-12-20)** — Repository seeded for **Quirky** (`template.manifest.json` -> `bootstrap.status: "complete"`). Future agents: do **not** re-run bootstrap; follow `AGENTS.md` and `docs/ledger/actions.md` for normal PR-centric development.

You have been handed a fresh **AI Game Dev Repo Template**.
Follow these four phases **in order**. Do **not** skip directly to writing game code before Phase 2 and Phase 3 are complete.

---

## Phase 1: Orient & Verify
1. Read `AGENTS.md`, `template.manifest.json`, and `docs/roles/README.md`.
2. Confirm that `branding/`, `docs/adr/`, `docs/ledger/`, `docs/issues/`, and `.github/` are present.
3. Check `template.manifest.json` -> `bootstrap.status`. If it is already `"complete"`, stop bootstrapping and resume normal PR-centric work.

## Phase 2: Interview the Human Owner (Plain English)
Ask the human owner a concise, plain-English set of kickoff questions (one message, easy to answer):
1. **The Game:** What is the game in 1–3 sentences? (Genre, fantasy, core loop.)
2. **Engine Check:** We **recommend Godot 4** as the default engine (see `docs/adr/0001-engine-selection.md` and `profiles/godot4/README.md`). Should we confirm **Godot 4**, or pick something else?
3. **Target Platform & Input:** Desktop, web, mobile, Steam Deck, Wear OS, etc.?
4. **Branding & Look:** Working title, tone/vibe, and any preferred **exact RGB colors** or logo/icon ideas?
5. **First Playable Slice:** What is the smallest thing that proves the core loop is fun?

Wait for the human owner's answers before moving to Phase 3.

## Phase 3: Seed the Repository
Using the human owner's answers:
1. Update `template.manifest.json` with the project name, chosen engine, target platform, and set `bootstrap.status` to `"complete"` (or run `scripts/hydrate.sh` / `scripts/hydrate.ps1` if appropriate).
2. Rewrite `README.md` with the real project title, plain-English pitch, engine, and how to run/open it.
3. Populate `branding/BRAND.md` with the working title, tone, and RGB palette.
4. Update `docs/adr/0001-engine-selection.md` from `Proposed` to `Accepted` (or update it to reflect the chosen engine).
5. Seed:
   - `docs/ledger/ideas.md` with the initial concept and stretch ideas.
   - `docs/ledger/changes.md` with the initial bootstrap entry.
   - `docs/ledger/actions.md` with the first 2–3 concrete next actions.
   - `docs/issues/features/0001-first-playable-slice.md` from `docs/issues/features/_template.md`.
6. Archive or leave a completion note at the top of this file so future agents know bootstrap is done.

## Phase 4: Kick Off PR-Centric Development
1. Create a feature branch (e.g. `feat/bootstrap-initial-seed`) and propose the first PR containing the seeded docs and skeleton.
2. Once approved/merged, create the next branch for `0001-first-playable-slice` and begin building the smallest playable vertical slice.
