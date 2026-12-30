# Agent rules for Low-Level (2D Life Simulator)

These instructions apply throughout the repository. The project is a single-player, 2D side-view cutaway life simulator built with Flutter and Flame. Target platforms are **Linux and Windows first**, then **Android** (landscape, touch-friendly, responsive scaling preserved from day one).

## Non-negotiable working agreement

1. **Never commit anything unless the user explicitly asks for that commit.** Approval to plan, implement, fix, test or finish work does not authorize a commit. Do not stage, amend, push, publish, deploy or overwrite unrelated edits.
2. **Plan and ask before building every phase; build one phase at a time.** Before writing code for any phase, present a concise plan of what will be built and ask any clarifying questions needed, then wait for owner confirmation. Stop after each phase so the owner can run it, verify it and report back. Do not start the next phase automatically.
3. **Ask instead of guessing.** When a design choice, mechanic, number or platform rule is unclear, ask the owner before writing dependent code. Keep proposals and open questions clearly separate from confirmed requirements.
4. **Stay within the requested scope.** Implement only the files needed for the approved phase or task. Provide complete files with their paths, exact commands to run, and clear test/acceptance steps.
5. **Develop Linux & Windows first, keeping Android ready.** Share all game logic and UI overlays across platforms. Preserve landscape layout, touch-friendly hotspot sizes, safe areas and zoom support so Android adaptation stays straightforward.
6. **Keep project documentation current automatically.** Whenever the owner agrees to, adds, changes or withdraws a decision, feature or rule, update the authoritative Markdown files in the same turn without waiting for a separate request. Respect explicit instructions to leave files unchanged.
7. **Builds and tests run on Linux (and later Windows/Android).** The active machine is Linux with the Flutter SDK installed (`/home/admins/development/flutter/bin/flutter`). Run `flutter pub get`, `flutter analyze` and `flutter test` directly when Flutter is available in the environment; leave interactive GUI verification (`flutter run -d linux`, plus later Windows/Android checks) to the owner unless explicitly run and verified. Report build and runtime checks honestly.
8. **All content must be original.** Characters, art, names, dialogue, music, sound effects and room layouts must be original. Classic comedy sneaking games (such as *Neighbours from Hell*) are referenced solely for genre and cutaway visual framing.

## Start here

- Read [documentation index](docs/INDEX.md), [current task](docs/planning/CURRENT_TASK.md) and [roadmap](docs/planning/ROADMAP.md).
- Read the relevant [feature brief](docs/features/README.md) and [overlap boundaries](docs/features/OVERLAPS.md) before changing gameplay logic.
- Check [game rules](docs/product/GAME_RULES.md) and [architecture](docs/architecture/ARCHITECTURE.md) so plain Dart rules remain Flame-free.
- Check package documentation before using any Flame, `flame_rive`, `flame_audio` or `shared_preferences` API. Verify Rive export/plan limits before Phase 7 rigging begins.

## Code and design rules

- **Plain Dart core:** Keep all game rules, entities, clock, needs, actions, scheduled events, NPC state machine and pathfinding graph logic under `lib/core/` with **zero Flame or Flutter imports**, covered by unit tests in `test/core/`.
- **Data-driven design:** Characters, rooms, waypoints, hotspots (including sleep spots and per-character save spots), actions, snacks/drinks, meal schedules and NPC routines live in `lib/data/`. Adding a character or room should require data changes, not branching game logic.
- **Flame + Flutter overlays:** Flame renders the cutaway world, camera zoom/pan, characters, hotspots and speech bubbles (`lib/game/`). Flutter widgets rendered via Flame overlays handle character select, HUD, action bar, feedback banners and pause menu (`lib/ui/`).
- **Persistence:** `lib/save/` wraps `shared_preferences` with versioned JSON snapshots, per-character save slots, auto-save and saved scheduled events.
- **Placeholders until Phase 7:** Use labeled colored rectangles for rooms, objects and characters until Phase 7 art and Rive integration.
- **Folder layout:**
  - `lib/core/` — character, action, world, clock, rules, npc_brain, pathfinding, scheduler
  - `lib/data/` — characters, actions, rooms, items, routines
  - `lib/game/` — life_game, components, navigation, camera
  - `lib/ui/` — character_select, hud, action_bar, pause_menu, feedback
  - `lib/save/` — save_service
  - `assets/` — images, rive, audio
  - `test/` — mirrors `lib/`
- **Separate interfaces from implementations** where mocking/testing helps (e.g., save storage adapter, RNG source for deterministic steal-trace unit tests). Avoid magic strings — use enums and `const` identifiers for rooms, characters, actions, hotspots and event types.

## Recording decisions

- Follow the [documentation workflow](docs/development/WORKFLOW.md).
- Keep [GAME_RULES.md](docs/product/GAME_RULES.md) and [FEATURE_MATRIX.md](docs/product/FEATURE_MATRIX.md) reconciled with individual feature briefs.
- Record lasting architectural or design tradeoffs in `docs/decisions/` using [DECISION.md](docs/templates/DECISION.md).
- Mark superseded guidance clearly rather than leaving contradictory rules.

## Finish honestly

Review changed files and links. Separate completed documentation/static checks from runtime checks awaiting the owner on Linux/Windows/Android. State what changed, what remains and any open decisions still needed. Leave changes uncommitted unless explicitly asked to commit.
