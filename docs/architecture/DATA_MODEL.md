# Data model

All types below live in `lib/core/` as immutable or cleanly copyable plain Dart objects with `toJson()` / `fromJson()` for save persistence.

## Static definitions (`lib/data/`)

| Type | Key fields | Purpose |
| --- | --- | --- |
| `CharacterDefinition` | `id`, `name`, `personality`, `work`, `charm`, `stealth` (1–10), `bedroomRoomId`, `saveSpotHotspotId`, `placeholderColor`, `riveAsset` (Phase 7) | Defines Omar, Sara, Ali without branching logic. |
| `SceneDefinition` | `id`, `label`, `width`, `height`, `rooms[]`, `backgroundAsset` (Phase 7) | `house` (Phases 1–4), plus `street`, `shop`, `office` (Phase 5). |
| `RoomDefinition` | `id`, `sceneId`, `label`, `floorIndex`, `bounds`, `ownerCharacterId?`, `waypoints[]`, `hotspots[]` | Side-view room rectangle, ownership (for stealing), navigable points and interaction zones. |
| `Waypoint` | `id`, `roomId`, `x`, `y`, `connectedWaypointIds[]`, `isDoor`, `isStair`, `targetSceneId?` | Graph node for horizontal walking, door transitions, stairs and exterior exits. |
| `Hotspot` | `id`, `roomId`, `label`, `bounds`, `approachWaypointId`, `actionIds[]`, `sleepRecoveryBonus?`, `saveSpotOwnerId?` | Invisible data-defined interactive object (bed, fridge, dining table, desk, vanity, stash, shop counter, office desk). |
| `ItemDefinition` | `id`, `name`, `category` (`snack`/`drink`), `basePrice`, `satietyDelta`, `energyDelta`, `moodDelta` | Personal inventory consumables bought at the shop. |
| `ActionDefinition` | `id`, `label`, `durationMinutes`, `requiredEnergy`, `requiredMoney`, `requiresPersonalItem`, `energyDelta`, `satietyDelta`, `moodDelta` | Data driving validation, display and execution of each action. |
| `MealSlot` | `id` (`breakfast`/`lunch`/`dinner`), `prepMinuteOfDay`, `serveMinuteOfDay`, `satietyGain`, `moodBonusTogether`, `durationMinutes` | The 3 daily shared meals (09:00 AM, 02:30 PM, 07:00 PM; prep 30m earlier). |
| `RoutineEntry` | `startMinute`, `endMinute`, `activity` (`wake`, `work`, `shop`, `relax`, `sleep`), `preferredSceneId`, `preferredRoomId` | Hour-by-hour NPC guidance overridden by urgent needs, meals and witness events. |

## Runtime state (`GameState`)

| Field | Type | Notes |
| --- | --- | --- |
| `schemaVersion` | `int` | Save compatibility guard (starts at `1`). |
| `playerCharacterId` | `String` | Which character the player controls (determines save slot & save spot). |
| `clock` | `GameClock` | `totalMinutes` elapsed since Day 1, 00:00 AM (starts at `360` = Day 1, 06:00 AM). |
| `characters` | `Map<String, CharacterState>` | Live state for all 3 characters (player + 2 NPCs). |
| `relationships` | `Map<String, Map<String, int>>` | Pairwise scores in `-100..100` (updated mutually on Chat, reduced on Steal catch/trace). |
| `chatCooldowns` | `Map<String, int>` | Pair key (sorted IDs) → `totalMinutes` when Chat is allowed again. |
| `sharedMeals` | `SharedMealState` | Current day's active meal, assigned grocery runner ID, `groceriesReady`, and `platedForCharacterIds` (leftovers waiting on the table). |
| `scheduledEvents` | `List<ScheduledEvent>` | Delayed consequences (steal trace checks, meal prep triggers, meal start triggers) saved across restarts. |
| `npcStates` | `Map<String, NpcRuntimeState>` | Current AI state machine state, target waypoint/action and busy remaining minutes. |
| `lastSaveTimestamp` | `String` | ISO timestamp for slot display on the character-select screen. |

## `CharacterState`

| Field | Range / Type | Starting value |
| --- | --- | --- |
| `id` | `String` | `omar`, `sara`, or `ali` |
| `energy` | `int` (`0..100`) | `80` |
| `satiety` | `int` (`0..100`) | `70` |
| `mood` | `int` (`0..100`) | `60` |
| `money` | `int` (`>= 0`) | `100` |
| `reputation` | `int` (`0..100`) | `50` |
| `inventory` | `Map<String, int>` | `{ 'snack': 1 }` *(exact split open)* |
| `sceneId`, `roomId`, `x`, `y` | location | Starting room & waypoint in the house |
| `isSleeping` | `bool` | `false` |
| `isFainted` | `bool` | `false` |
| `activeAction` | `ActiveAction?` | `null` (tracks ongoing action, target, remaining minutes) |

## `ScheduledEvent`

```text
ScheduledEvent {
  id: String,
  triggerAtMinute: int,        // exact GameClock.totalMinutes
  type: ScheduledEventType,    // stealTrace | mealPrep | mealStart | custom
  actorCharacterId?: String,
  targetCharacterId?: String,
  payload: Map<String, dynamic>
}
```
