# SAV-01 Save slots & auto-save

**Status** — Planned (Phase 6) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Implements [decision 004](../decisions/004-save-slots-and-character-save-spots.md) and [SAVE_SYSTEM.md](../architecture/SAVE_SYSTEM.md):
- `shared_preferences` JSON persistence behind a testable `KeyValueStore` interface.
- **Separate save slots per character** (`low_level.save.v1.omar`, `.sara`, `.ali`).
- **Auto-save** enabled on action completion, meals, scheduled events and exit/pause.
- **Per-character in-house save spot** (data-defined `Hotspot.saveSpotOwnerId`) plus Pause → Save.
- Persists `scheduledEvents` (including 2-day steal traces), `chatCooldowns` and `sharedMeals`.

## Acceptance examples

- AC1 — Saving Omar never alters Sara's or Ali's save slot.
- AC2 — A scheduled steal trace survives closing and relaunching the app and fires on schedule.
