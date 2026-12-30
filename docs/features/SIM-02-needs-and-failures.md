# SIM-02 Needs & failures

**Status** — Planned (Phase 3) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Uniform hourly drain applies during **all** gameplay and actions:
- `satiety -5/h`, `energy -4/h`.
- If `satiety < 20` or `energy < 20`, `mood -5/h`.
- Bounds: `energy/satiety/mood/reputation` clamped `0..100`, `relationships` `-100..100`, `money >= 0`.

## State-specific failures (confirmed starting rules)

| Condition | Consequence |
| --- | --- |
| `energy == 0` | Forced faint on the spot for 2 game hours; wake with `energy = 25`, `mood -10` *(optional `-5` rep in public)* |
| `satiety == 0` | Work pay `-50%` |
| `satiety < 20` | Work pay `-25%` |
| `mood == 0` | Half Chat relationship gain and `-20%` work pay |
| `reputation == 0` | Shop prices `+25%` and higher caught/trace risk *(exact % open in `GAME_RULES.md`)* |

## Acceptance examples

- AC1 — Dropping to `energy == 0` triggers fainting, advances 2h and wakes the character at `energy = 25`.
- AC2 — Working with `satiety < 20` reduces pay accurately and never drops `money < 0`.
