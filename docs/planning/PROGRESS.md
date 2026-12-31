# Progress and handoffs

| Work | State | Evidence and next step |
| --- | --- | --- |
| Requirements & design Q&A | **Completed** | All core gameplay, platform, food split, failure rules, stealing, zoom and save decisions captured. |
| Documentation baseline | **Completed** | Full `docs/` suite created (active root `/home/admins/afmic-apps/tmp/low-level` on Linux, Flutter 3.50.4 / Dart 3.14.4). |
| Phase 1 · Setup & single room | **Completed** | Verified on Linux (`flutter analyze`: 0 issues, `flutter test`: 13/13 passed, owner GUI screenshot confirmed room, walk to `X=1001`, `Zoom 100%`, `Reset View`). |
| Phase 2 · Full house & pathfinding | **Completed (polish pending)** | Owner verified all 4 checks on Linux screenshot. Two new updates requested before Phase 3: **Egyptian Arabic (RTL)** copy + **floating cloud popup** above hotspots instead of fixed bottom bar. |
| Phase 3 · Clock, needs, failures & HUD | **Completed** | Verified on Linux by owner (including zoomed-in hotspot cloud stick fix); committed & pushed (`2834c2b`). |
| Phase 4 · Character select & NPCs | **Updated (awaiting GUI re-check)** | Added gendered Arabic chat/NPC text (`CharacterGender`), fixed NPC grocery teleport (`teleportTo`) & room-center targeting (no more bunching on `اوضة أبو علي`), shortened NPC nap (`25m`), renamed cast to `أبو علي`/`بكرية`/`سيف`. |
| Phase 5 · Exterior scenes & all actions | **Deferred (exterior scenes skipped)** | Owner skipped Street/Shop/Office scenes for now; ready to scope in-house characteristics & next actions before Phase 6 (Stealing & Saves). |
| Phase 6 · Stealing, consequences & saves | **Completed** | Verified on Linux by owner; committed & pushed. |
| Phase 7 · Art & animation | **In progress (awaiting GUI check)** | All 3 characters (`أبو علي`, `بكرية`, `سيف`) live as code-editable layered PNG sprites with natural multi-part walk cycles (`890c3f7`). Added `assets/images/rooms/abu_ali_bedroom.jpg` for `اوضة أبو علي` plus cohesive `#2B2622`-outlined 2D cartoon vector art for the remaining rooms, doors, stairs, and all 10 props (4 room generations deferred due to `HTTP 429` quota limit, ~4h reset). `flutter analyze`: 0 issues; `flutter test`: 51/51 passed. |
| Phase 8 · Audio, balancing & multi-platform polish | Not started | Waiting on Phase 7. |

Keep one active handoff in [CURRENT_TASK.md](CURRENT_TASK.md).
