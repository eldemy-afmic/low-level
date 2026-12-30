# Game loop and daily routines

## Shared house daily rhythm

The house runs on a predictable daily schedule starting on **Day 1, 06:00 AM**. Both player and NPCs feel the pull of the three shared meals.

| Time | Event | Notes |
| --- | --- | --- |
| **06:00 AM** | Wake / new game start | Characters start in the house with starting needs & personal snacks. |
| **08:30 AM** | Morning grocery fetch (30m before Breakfast) | Assigned character of the day leaves the house to fetch free groceries. |
| **09:00 AM** | **Shared Meal 1 — Breakfast** | Everyone eats together at the dining table; busy characters get a plated portion saved. |
| **09:30 AM – 01:59 PM** | Work / errands / socialize | NPCs follow personal routines (work, relax, shop for snacks, chat). |
| **02:00 PM** | Midday grocery fetch (30m before Lunch) | Same assigned character of the day leaves to fetch Lunch groceries. |
| **02:30 PM** | **Shared Meal 2 — Lunch** | Everyone eats together; busy characters get a plated portion saved. |
| **03:00 PM – 06:29 PM** | Work / free time / mischief window | Prime window for sneaking/stealing when victims are out of their bedrooms. |
| **06:30 PM** | Evening grocery fetch (30m before Dinner) | Same assigned character of the day leaves to fetch Dinner groceries. |
| **07:00 PM** | **Shared Meal 3 — Dinner** | Everyone eats together; busy characters get a plated portion saved. |
| **07:30 PM – 10:59 PM** | Relax / chat / evening errands | High social interaction window in the Living Room. |
| **11:00 PM – 06:00 AM** | Sleep | Characters sleep in their bedrooms *(though Sleep is allowed at any hour)*. |

## Grocery runner rotation

- **Each game day, a different character goes outside the house** to fetch the shared meal groceries 30 minutes before each meal (08:30 AM, 02:00 PM, 06:30 PM):
  - Day 1 (`dayIndex % 3 == 0`): Character index 0 (e.g., Omar)
  - Day 2 (`dayIndex % 3 == 1`): Character index 1 (e.g., Sara)
  - Day 3 (`dayIndex % 3 == 2`): Character index 2 (e.g., Ali)
  - Cycles continuously.
- *(Open confirmation: if it is the **player's** turn to fetch groceries, should the game show a reminder/objective for the player to go, or let an NPC cover if the player ignores it?)*

## Plated leftovers rule

- Everyone is expected at the shared table at **09:00 AM**, **02:30 PM**, and **07:00 PM**.
- If a character is genuinely blocked by an important ongoing action (e.g., mid-Work shift at the Office, fainted, or still outside fetching groceries), their share is **placed on a plate** at the dining table.
- When that character returns to the house, they can eat their saved plated meal (NPCs prioritize it automatically if hungry).

## Minute-by-minute action loop

1. Player observes the house (and NPCs moving around via their state machine).
2. Player clicks/taps a floor spot (walk) or an object/character hotspot (auto-walk → highlight action button).
3. Player confirms the action in the bottom action bar.
4. Short action animation plays (e.g., `use` state once Rive is ready; pulse/color shift for placeholder rectangles).
5. `SimulationEngine` steps forward minute-by-minute through the action's duration:
   - Hourly drain ticks cleanly every 60 elapsed game minutes.
   - Scheduled events (meal prep, meal time, delayed steal traces, chat cooldown expiries) fire at their exact target minute.
   - NPC state machines evaluate urgent needs, grocery trips, meals, routines and witnesses step-by-step.
   - Player's action result (and any state-specific failure penalty, such as fainting at energy 0) applies.
6. Auto-save persists the updated state to the active character's save slot.
7. Speech bubble / short consequence message displays in the overlay.
