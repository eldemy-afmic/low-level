# Testing and acceptance

Track every check as **Passed**, **Failed**, **Blocked**, **Not run** or **Awaiting owner verification**. Never claim a test passed without actually running it.

## Automated tests (run on Linux by owner)

```bash
flutter analyze
flutter test
```

### Required test layers
- **`test/core/` (pure Dart unit tests, no Flame):**
  - Clock math, Day rollover and 12-hour AM/PM formatting (`12:00 AM`, `06:00 AM`, `12:00 PM`, `02:30 PM`, `07:00 PM`, `11:59 PM`)
  - Uniform hourly drain and clamping (`0..100`, `-100..100`, `money >= 0`)
  - Work energy math (`-14` action delta + `-16` drain = `-30` total) and Sleep (`+60` - `-24` = `+36` net)
  - State-specific failure rules (energy `0` fainting, satiety `0`/`<20` work pay penalty, mood `0` chat/work penalties, reputation `0` shop price + trace risk)
  - Shared meal rotation (different runner each day, 30m prior prep, plated leftovers when busy)
  - Chat mutual relationship gain & 1-hour per-pair cooldown
  - Steal immediate catch (victim & third-party witness) and deterministic delayed trace using `FixedRngSource`
  - Waypoint graph shortest path across rooms, doors and stairs
  - NPC state machine routine transitions, urgent-need overrides and witness interrupts
- **`test/save/`:**
  - Full `GameState` JSON round-trip (including `scheduledEvents`, `chatCooldowns`, `sharedMeals`)
  - Per-character save slot isolation (Omar vs. Sara vs. Ali)
  - Corrupted JSON fallback handling
- **`test/ui/`:**
  - HUD day/AM-PM/money rendering and need bar clamping
  - Contextual action bar showing only valid room actions and highlighting confirmed hotspot action
  - Character select displaying 3 cards and per-character save slot summaries

## Owner manual acceptance checklist (per phase)

- [ ] Linux desktop build launches cleanly in landscape (`flutter run -d linux`).
- [ ] Window resize preserves full-house fit without clipping HUD/action bar.
- [ ] Mouse-wheel zoom clamps smoothly between `fitScale` and max zoom.
- [ ] Clicking hotspots walks the character to the hotspot and highlights the action button (never auto-executes silently).
- [ ] Speech bubbles and consequence messages appear clearly and never overlap permanently.
- [ ] Save & restart preserves character stats, relationships, plated meals and scheduled steal traces.
- [ ] *(Later)* Repeat acceptance on Windows desktop and Android landscape (touch + pinch-to-zoom + `SafeArea`).
