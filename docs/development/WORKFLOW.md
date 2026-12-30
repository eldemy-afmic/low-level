# Development workflow

## 1. Phase-by-phase delivery

1. Only **one phase** is active at a time (see [roadmap](../planning/ROADMAP.md)).
2. Before coding **any** phase, present a concise plan of what will be built and ask any clarifying questions needed (including open items from [GAME_RULES.md](../product/GAME_RULES.md) or the relevant [feature brief](../features/README.md)), then wait for owner confirmation.
3. Implement only the approved phase scope once confirmed.
4. Deliver **complete files with exact paths**, exact commands to run on Linux (and Windows when applicable), and clear manual test steps.
5. **Stop after each phase** so the owner can run it on Linux, verify acceptance criteria and report back.

## 2. Keeping documentation current

Whenever the owner confirms, changes or withdraws a decision, rule or design detail, update the authoritative Markdown document in the same turn:

| What changed | Where to record it |
| --- | --- |
| Agent behavior or build workflow | [AGENTS.md](../../AGENTS.md) and this file |
| Feature scope or phase mapping | [FEATURE_MATRIX.md](../product/FEATURE_MATRIX.md) and owning brief in `docs/features/` |
| Gameplay rule, stat, failure or formula | [GAME_RULES.md](../product/GAME_RULES.md) and [SIMULATION_ENGINE.md](../architecture/SIMULATION_ENGINE.md) |
| Lasting architectural or design tradeoff | New file in `docs/decisions/` using [DECISION.md](../templates/DECISION.md) |
| Phase status, evidence or handoff | [PROGRESS.md](../planning/PROGRESS.md) and [CURRENT_TASK.md](../planning/CURRENT_TASK.md) |

Keep confirmed decisions cleanly separated from `Open` / `Proposed` items. Never invent owner approval.

## 3. Package & API verification

Before introducing or upgrading any package (`flame`, `flame_rive`, `flame_audio`, `shared_preferences`), check the latest stable version and API docs. Before Phase 7 rigging, verify Rive's current free/paid export limits and `.riv` runtime compatibility with `flame_rive`.

## 4. Testing & handoff

Follow [TESTING.md](TESTING.md). Since Flutter runs on the owner's Linux machine, report agent work honestly as awaiting owner verification until the owner shares `flutter analyze`, `flutter test` and runtime results.

## 5. Version control

Leave changes uncommitted unless the owner explicitly requests a commit. Approval to build a phase does not grant permission to commit, push or publish.
