# Architecture

## Layer overview

The project separates pure simulation logic from Flame rendering, Flutter UI overlays and persistence so every game rule stays deterministic and fast to unit test without launching a window or emulator.

```text
lib/
  core/                    Pure Dart — ZERO Flutter or Flame imports
    character.dart         CharacterState, CharacterDefinition, traits, needs, inventory
    action.dart            ActionDefinition, ActionId, ActionResult, ActionOutcome
    world.dart             Room, Scene, Hotspot, Waypoint, Door/Stair edges, WorldState
    clock.dart             GameClock (day, minuteOfDay, totalMinutes, AM/PM formatter)
    rules.dart             Drain, clamping, failure rules, steal odds, action validators/executors
    scheduler.dart         ScheduledEvent, ScheduledEventType, queue execution
    npc_brain.dart         NpcStateMachine, routine evaluation, urgent-need & witness interrupts
    pathfinding.dart       BFS / Dijkstra shortest-path across waypoints
    rng.dart               Seeded/injectable RngSource for deterministic tests
  data/                    Data-driven content definitions (pure Dart)
    characters.dart        Omar, Sara, Ali definitions & per-character save spots
    actions.dart           Eat, Sleep, Work, Buy snack/drink, Chat, Steal, SharedMeal
    rooms.dart             Shared 2-floor house, exterior Street/Shop/Office, waypoints, hotspots
    items.dart             Personal snacks & drinks catalog
    routines.dart          Daily routine tables & shared meal schedule
  game/                    Flame world, camera, input and visual components
    life_game.dart         FlameGame subclass owning WorldState loop & overlay sync
    components/            Room views, placeholder rectangles (later Rive), hotspots, speech bubbles
    navigation/            Walking animation along computed waypoint paths
    camera/                Fit-house viewport + clamped mouse-wheel (later pinch) zoom
  ui/                      Flutter overlay widgets rendered over Flame
    character_select.dart  3-card picker with traits, personality & save slot preview
    hud.dart               Top bar (Day, AM/PM time, money) + need bars below
    action_bar.dart        Contextual actions at bottom + highlighted hotspot confirmation
    feedback.dart          Short message / toast banner for consequences
    pause_menu.dart        Resume, Save, Return to menu
  save/                    Persistence adapter
    save_service.dart      shared_preferences JSON serializer, per-character slots, auto-save
assets/
  images/                  Original cartoon room & UI art (Phase 7)
  rive/                    Character .riv rigs (Phase 7)
  audio/                   SFX & background music (Phase 8)
test/
  core/                    Pure Dart unit tests for rules, clock, scheduler, NPCs, pathfinding
  save/                    Serialization round-trip & migration tests
  ui/                      Widget tests for HUD formatting, action bar, character select
```

## Dependency direction

```text
  ui/ (Flutter overlays)  ──▶  game/ (FlameGame controller)  ──▶  core/ (pure Dart rules)
                                       │                               ▲
                                       ▼                               │
                                  save/ (JSON)                    data/ (definitions)
```

- `core/` imports **only Dart standard library** (never `flutter`, `flame`, or `shared_preferences`).
- `data/` imports only `core/` types to define Omar, Sara, Ali, rooms, hotspots, actions, items and routines.
- `game/` runs the real-time tick (`1s = 1 game min`), interpolates character movement along waypoint paths, renders placeholders (later Rive) and triggers `ui/` overlay rebuilds via lightweight callbacks / `ValueNotifier` / `ChangeNotifier` rather than rebuilding the whole Flutter tree every frame.
- `save/` serializes `GameState` to JSON and persists it under per-character keys via `shared_preferences`.

## Technology stack

- **Flutter** (latest stable) & **Flame** (latest stable — verify API docs before each phase).
- **Overlays:** Standard Flutter widgets registered via `FlameGame.overlays`.
- **Saves:** `shared_preferences` (keyed by character slot + schema version).
- **Animation (Phase 7):** `flame_rive` after Phase 6 prototype stabilizes and Rive export limits are confirmed.
- **Audio (Phase 8):** `flame_audio`.
- **Testing:** `test` / `flutter_test` using injected `RngSource` so steal traces and AI tests are deterministic.

## Data-driven design principles

- No `if (character.id == 'omar')` checks in `core/` or `game/`. Traits, save-spot IDs, bedroom IDs and appearance colors/assets live in `CharacterDefinition`.
- No hardcoded `if (room == 'bedroom')` for sleep or steal logic. Instead, `Hotspot` carries typed capabilities (`sleepSpot`, `saveSpotOwnerId`, `ownerCharacterId`, `supportedActions`).
- Desks or office couches added later become sleep spots solely by adding a `sleepSpot` hotspot entry in `data/rooms.dart`.
