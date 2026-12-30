# SIM-01 Clock & time skips

**Status** — Planned (Phase 3) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

- Starts **Day 1, 06:00 AM** (`totalMinutes = 360`).
- Displayed in **12-hour AM/PM format** (`Day 1 · 06:00 AM`, `12:00 PM`, `02:30 PM`, `07:00 PM`).
- Real-time rate: **1 real second = 1 game minute**.
- When an action runs, a short animation plays, then `SimulationEngine.advanceMinutes(duration)` steps **minute-by-minute** so both NPCs simulate routines, movement, meals and scheduled events through the elapsed time. See [decision 002](../decisions/002-step-simulation-and-uniform-drain.md).

## Acceptance examples

- AC1 — Formatter outputs exact `12:00 AM`, `06:00 AM`, `12:00 PM`, `02:30 PM`, `07:00 PM`, `11:59 PM`.
- AC2 — Sleeping 6h from `11:00 PM` on Day 1 lands on `05:00 AM` Day 2 and steps both NPCs through every minute.
