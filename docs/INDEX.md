# Low-Level project guide

Start at [AGENTS.md](../AGENTS.md) for contributor rules and [current task](planning/CURRENT_TASK.md) for the active handoff. Read the documents relevant to the requested phase or change.

## Where decisions live

| Question | Source of truth |
| --- | --- |
| What is the game, who is it for and what defines done? | [Product requirements](product/PRD.md) |
| What features are planned, confirmed or still open? | [Feature matrix](product/FEATURE_MATRIX.md) |
| What does each feature do and what still needs owner input? | [Feature briefs](features/README.md) |
| Which feature owns a shared rule, state or write? | [Overlapping tasks](features/OVERLAPS.md) |
| Which gameplay rules must never be broken? | [Game rules and open policies](product/GAME_RULES.md) |
| How do daily routines, shared meals and time skips work? | [Game loop and routines](product/GAME_LOOP_AND_ROUTINES.md) |
| How do `core/`, `data/`, `game/`, `ui/` and `save/` fit together? | [Architecture](architecture/ARCHITECTURE.md) |
| What entities and data tables drive the game? | [Data model](architecture/DATA_MODEL.md) |
| How do the clock, step-simulation and event scheduler work? | [Simulation engine](architecture/SIMULATION_ENGINE.md) |
| How do waypoint pathfinding, hotspots and zoom work? | [Navigation and camera](architecture/NAVIGATION_AND_CAMERA.md) |
| How do auto-save, save slots and character save spots work? | [Save system](architecture/SAVE_SYSTEM.md) |
| How should HUD, overlays, speech bubbles and menus look? | [UI and overlays](design/UI_AND_OVERLAYS.md) |
| How will art prompts, limb cutting and Rive rigging work? | [Art and Rive pipeline](design/ART_AND_RIVE_PIPELINE.md) |
| How do I set up and run the project on Linux, Windows and Android? | [Local setup](development/SETUP.md) |
| When can I edit code and update docs? | [Discussion, planning and delivery](development/WORKFLOW.md) |
| What counts as complete for a phase? | [Testing and acceptance](development/TESTING.md) |
| What phase comes next and what is done? | [Roadmap](planning/ROADMAP.md) and [progress](planning/PROGRESS.md) |

## Decision records

- [001 · Platform order and Linux SDK workflow](decisions/001-platform-order-and-sdk.md)
- [002 · Step-by-step NPC simulation and uniform hourly drain](decisions/002-step-simulation-and-uniform-drain.md)
- [003 · Food split: personal snacks/drinks and shared meals](decisions/003-food-split-and-shared-meals.md)
- [004 · Per-character save slots, auto-save and character save spots](decisions/004-save-slots-and-character-save-spots.md)

## Working documents

Use the same feature ID from the [feature matrix](product/FEATURE_MATRIX.md) throughout a change. Record confirmed decisions automatically under the [documentation workflow](development/WORKFLOW.md). Never start a build phase without explicit owner approval.

| Step | Copy from | Destination example |
| --- | --- | --- |
| Expand an existing brief after discussion | [Feature template](templates/FEATURE.md) | [ACT-04 stealing](features/ACT-04-stealing-and-consequences.md) |
| Agree on a detailed phase plan | Chat message (or [plan template](templates/PLAN.md) if requested) | `docs/plans/phase-1-setup.md` |
| Implement a bounded change | [Coding task](templates/WORK_ITEM.md) | Inside the active plan or handoff |
| Record a lasting choice | [Decision](templates/DECISION.md) | `docs/decisions/005-topic.md` |
| Reproduce a defect | [Bug](templates/BUG.md) | Work item or issue |
| Report phase results or a handoff | [Report](templates/REPORT.md) | `docs/reports/phase-1-setup.md` |

Use English for engineering documents. Update the authoritative document when a decision changes and link to it from plans and reports. Avoid duplicating lists of changing requirements across files.
