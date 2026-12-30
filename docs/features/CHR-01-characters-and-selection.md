# CHR-01 Characters & selection

**Status** — Planned (Phase 4) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Player picks one of three original cartoon characters (**Omar**, **Sara**, **Ali**); the computer controls the other two. Adding another character requires only data in `lib/data/characters.dart`.

## Roster

| Character | Personality | Work | Charm | Stealth | Bedroom | Save spot (confirmed) |
| --- | --- | --- | --- | --- | --- | --- |
| **أبو علي** *(id: `omar`)* | Hard worker (`مجتهد`) | 8 | 3 | 4 | `اوضة أبو علي` | `المكتب` (Desk) |
| **بكرية** *(id: `sara`)* | Charming (`دمها خفيف`) | 5 | 9 | 4 | `اوضة بكرية` | `التسريحة` (Vanity) |
| **سيف** *(id: `ali`)* | Sneaky (`شقي ومكار`) | 4 | 5 | 9 | `اوضة سيف` | `المخبأ` (Stash box) |

Starting stats for everyone: energy `80`, satiety `70`, mood `60`, money `100`, reputation `50`, relationships `0`, personal snack inventory (default `1` snack).

## Character select screen

- 3 side-by-side landscape cards showing portrait (placeholder until Phase 7), name, personality, trait bars (1–10) and dedicated **save slot summary** (`No save yet` or `Day X · HH:MM AM/PM · $Money`).
- `Continue` loads that character's slot; `New Game` confirms overwrite if a save already exists for that character.

## Acceptance examples

- AC1 — Picking Omar makes Sara and Ali NPCs and routes saves to `low_level.save.v1.omar`.
- AC2 — Adding a 4th character definition in data works with no edits to `lib/core/rules.dart`.
