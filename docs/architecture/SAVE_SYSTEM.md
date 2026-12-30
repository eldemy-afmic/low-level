# Save system

## Storage backend

- Uses `shared_preferences` behind a thin `KeyValueStore` interface in `lib/save/save_service.dart` so save/load/slot tests run cleanly in plain Dart unit tests with an in-memory fake.
- Stored payload is a UTF-8 JSON string encoding the full `GameState` (including `clock`, `characters`, `relationships`, `chatCooldowns`, `sharedMeals`, and `scheduledEvents`).

## Per-character save slots

- **Separate save slot per playable character**, keyed by character ID:
  - `low_level.save.v1.omar`
  - `low_level.save.v1.sara`
  - `low_level.save.v1.ali`
- Character select shows whether each character has an existing save (e.g., `Day 3 · 04:15 PM · $215`) with options to **Continue** or **New Game** (confirming before overwriting that character's slot).
- Playing as Omar never overwrites Sara's or Ali's playthrough.

## Auto-save & manual save spot

1. **Auto-save (always enabled):**
   - Triggers automatically after:
     - Action completion (including fainting recovery)
     - Shared meal resolution
     - Scheduled event resolution (e.g., steal trace firing)
     - Returning to main menu / pausing / app lifecycle pause (where supported)
2. **In-game manual save spot:**
   - Every playable character has their own **data-defined save spot** inside their bedroom (via `Hotspot.saveSpotOwnerId`):
     - **Omar:** Desk / notebook *(proposed)*
     - **Sara:** Vanity / diary *(proposed)*
     - **Ali:** Hidden stash box *(proposed)*
   - Only the **currently played character's** save spot displays the `Save` action; interacting walks there and highlights `Save Game`.
   - Clicking `Save` in the Pause menu also saves to the active character's slot.

## Versioning & safety

- Every snapshot stores `schemaVersion` (starting at `1`).
- Corrupted or incompatible JSON fails gracefully with a readable error message rather than crashing startup, leaving the option to start a fresh game in that slot.
- Scheduled events (such as a theft trace due 2 game days later) are persisted inside the same JSON snapshot and re-loaded identically on restart.
