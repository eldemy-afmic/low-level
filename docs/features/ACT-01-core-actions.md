# ACT-01 Core actions

**Status** — Planned (Phases 3 & 5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Data-driven core actions shared identically by the player and NPCs:

| Action | Location | Requirement | Duration | Direct effect (before uniform drain) |
| --- | --- | --- | --- | --- |
| Eat snack / drink | Kitchen / snack hotspot | 1 personal item | 20 min | Item `-1`, satiety `+40` *(tunable per item)* |
| Sleep | Any `sleepSpot` hotspot (beds now; desks/offices later) | None *(allowed any hour)* | 6 h | Energy `+60` *(net `+36` after `-24` drain)* |
| Work | Office | Energy ≥ 30 | 4 h | Money `+80 + 5 × work` *(modified by satiety/mood penalties)*, energy **`-14`** *(total **`-30`** with `-16` drain)* |
| Buy snack / drink | Shop | Money ≥ price (`20`, or `25` at rep `0`) | 10 min | Money `-price`, personal item `+1` |

## Acceptance examples

- AC1 — Working for 4h with Omar (work `8`, healthy stats) yields `+$120` and exactly `-30` energy total.
- AC2 — Sleeping is allowed at `02:00 PM` as well as night, and future desks with `sleepSpot` inherit the same rule without code changes.
