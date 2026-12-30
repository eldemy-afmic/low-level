# Simulation engine

## Core time model

- **Unit:** Integer `totalMinutes` since **Day 1, 12:00 AM** (`0`).
- **New game start:** `totalMinutes = 360` (**Day 1, 06:00 AM**).
- **Derived display values:**
  - `day = (totalMinutes ~/ 1440) + 1`
  - `minuteOfDay = totalMinutes % 1440`
  - `hour24 = minuteOfDay ~/ 60`
  - `minute = minuteOfDay % 60`
  - `formatted12h`: e.g. `06:00 AM`, `12:00 PM`, `02:30 PM`, `07:00 PM`, `12:00 AM`.
- **Real-time tick:** 1 real second = 1 game minute (accumulated smoothly in `LifeGame.update(dt)`, dispatching `stepMinutes(1)` for each whole second elapsed).

## Step-by-step simulation during time skips

When the player confirms an action with duration `D` minutes (e.g., Work = `240`, Sleep = `360`, Eat = `20`), after the short action animation finishes, `SimulationEngine.advanceMinutes(D)` runs a deterministic **minute-by-minute loop**:

```text
for each minute m in 1..D:
  1. clock.totalMinutes += 1
  2. If clock.minuteOfDay % 60 == 0:
       Apply uniform hourly drain to every character:
         satiety -= 5
         energy -= 4
         if (satiety < 20 || energy < 20) mood -= 5
         clamp all stats
  3. Process due ScheduledEvents (triggerAtMinute <= clock.totalMinutes)
       - mealPrep (30m before meal): assign today's runner to leave house
       - mealStart (09:00 AM / 02:30 PM / 07:00 PM): serve meal; plate leftovers for busy characters
       - stealTrace (2 days after unwitnessed theft): roll trace chance via RngSource
  4. Step NPC state machines (urgent needs, grocery fetch, meals, routines, witness checks)
  5. Decrement remaining minutes on active actions (player & NPCs)
  6. Evaluate state-specific failure checks (e.g., energy == 0 -> faint for 120 minutes)
  7. Emit structured SimulationFeedback events (bubbles, toasts, angry reactions)
```

> Why step minute-by-minute instead of jumping `+= D`? Because NPCs keep living naturally while you sleep or work, meals fire at exact times (`09:00 AM`, `02:30 PM`, `07:00 PM`), and delayed steal traces land at the exact hour/minute two days later. With only 3 characters, 360 iterations in plain Dart takes well under 1 millisecond.

## Uniform hourly drain math

Because hourly drain applies uniformly during **every** minute/hour:
- **Work (4 h):** action `energyDelta = -14` + 4 × `-4` hourly drain (`-16`) = **-30 total energy**.
- **Sleep (6 h):** action `energyDelta = +60` + 6 × `-4` hourly drain (`-24`) = **+36 net energy**.
- **Eat snack (20 min):** action `satietyDelta = +40` (normal drain continues on the next whole hour boundary).

*(Implementation note: track exact `lastDrainMinute` or run on `minuteOfDay % 60 == 0` so partial hours and repeated short actions never skip or double-charge hourly drain!)*

## Deterministic randomness

`SimulationEngine` receives an `RngSource` interface:
- Runtime: `RandomRngSource` wrapping `dart:math`'s `Random`.
- Unit tests: `FixedRngSource` returning scripted values so steal-trace probabilities (`10%`, `60%`, `+reputation 0 penalty`) are 100% reproducible.
