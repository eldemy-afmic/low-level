# 002 Step-by-step NPC simulation and uniform hourly drain

- **State** — Accepted
- **Affected features** — [SIM-01](../features/SIM-01-clock-and-time-skips.md), [SIM-02](../features/SIM-02-needs-and-failures.md), [ACT-01](../features/ACT-01-core-actions.md), [NPC-01](../features/NPC-01-ai-state-machine.md)
- **Owner decision** — 2026-12-30

## Context

Long actions (e.g., 4h Work, 6h Sleep) jump the clock forward. Two questions arose: whether NPCs keep running during skips, and whether Work's `-30` energy cost stacks on top of the 4h × `-4` (`-16`) hourly drain.

## Options

| Option | Benefits | Costs and risks |
| --- | --- | --- |
| Freeze NPCs during skip + flat drain | Simpler loop | NPCs teleport or stall; shared meals and traces misfire |
| **Step minute-by-minute + uniform drain (Work delta `-14`)** | Realistic NPC routines, exact meal/trace timestamps, zero drain special-cases | Tiny extra loop (≤ 360 iterations, < 1 ms for 3 characters) |

## Decision and consequences

`SimulationEngine` steps minute-by-minute through skipped durations, running hourly drain, scheduled events, NPC state machines and failure checks uniformly. Work defines `energyDelta = -14` so `-14 + (-16 normal drain) = -30 total`.
