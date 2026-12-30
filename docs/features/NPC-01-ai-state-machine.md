# NPC-01 AI state machine

**Status** — Planned (Phases 4–6) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Simple, readable state machine controlling the two non-player characters using the **exact same action rules** as the player:
- **Priority 1 — Theft witness interrupt:** Seeing a theft (as victim or third-party witness) interrupts everything immediately, triggers angry reaction and applies catch penalty.
- **Priority 2 — Urgent needs override:** Critically low energy (sleep/faint prevention) or satiety (eat snack/leftover or buy snack) overrides routine.
- **Priority 3 — Shared meal duty & meals:** Leaving the house 30 min prior on the character's assigned grocery day; gathering at the dining table at `09:00 AM`, `02:30 PM`, `07:00 PM` (eating plated leftovers later if blocked).
- **Priority 4 — Daily routine by hour:** Wake, work, shop, relax, socialize, sleep.
- Runs minute-by-minute during both real-time ticks and player action time skips.

## Acceptance examples

- AC1 — Over a 24-hour simulated day, both NPCs work, fetch groceries on their turn, attend meals, sleep and handle urgent needs without getting stuck.
- AC2 — An NPC walking into a room mid-theft immediately switches to angry reaction and cancels the theft.
