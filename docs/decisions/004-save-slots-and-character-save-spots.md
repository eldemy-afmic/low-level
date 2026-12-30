# 004 Per-character save slots, auto-save and character save spots

- **State** — Accepted
- **Affected features** — [SAV-01](../features/SAV-01-save-slots-and-autosave.md), [CHR-01](../features/CHR-01-characters-and-selection.md), [WLD-01](../features/WLD-01-house-and-rooms.md)
- **Owner decision** — 2026-12-30

## Context

Players may want separate playthroughs as Omar, Sara and Ali without overwriting each other, plus diegetic flavor inside the house.

## Decision and consequences

- Enable **auto-save** automatically on key events (action completion, meals, scheduled events, pause/exit).
- Store **separate save slots per playable character** (`low_level.save.v1.<characterId>`).
- Define a **character-specific in-house save spot** via `Hotspot.saveSpotOwnerId` in `lib/data/rooms.dart` so each character saves at their own bedroom prop (and Pause → Save also writes to the active slot).
