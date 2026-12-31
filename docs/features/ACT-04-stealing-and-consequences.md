# ACT-04 Stealing & consequences

**Status** — Planned (Phase 6) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

- Available in **another character's bedroom** when that victim has `money >= 50`.
- Duration: `5 min` (or **0 min — immediate interrupt** if caught).
- **Immediate catch:** Triggered if the **victim** *or* a **third character witness** is in the room and awake:
  - Interrupts immediately with an angry reaction bubble.
  - Money is returned (victim loses nothing).
  - Relationship **-30**, reputation **-20**.
- **Unwitnessed theft:** Thief takes `50` from victim. Schedules a `stealTrace` event **2 game days later** (`+2880` minutes) with probability `(10 - stealth) × 10%` (plus **`+20%`** when `reputation == 0`, capped at `100%`).
- On the player's **own** save prop only **`احفظ`** appears; on **another character's** prop only **`اسرق`** appears.
- **Delayed trace (if rolled true 2 days later):**
  - Thief loses **100 money** (clamped to `>= 0`).
  - Thief loses **20 reputation**.
  - Thief's relationship with victim drops by **-30**.
- Saved inside `GameState.scheduledEvents` so consequences survive restarts.

## Acceptance examples

- AC1 — Stealing while a third housemate is awake in the room interrupts immediately and triggers the catch penalty.
- AC2 — Unwitnessed theft saved, app closed and restarted still fires its trace check exactly 2 game days later (verified with `FixedRngSource`).
