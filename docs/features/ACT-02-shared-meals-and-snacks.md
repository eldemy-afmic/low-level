# ACT-02 Shared meals & snacks

**Status** — Planned (Phases 3 & 5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Implements [decision 003](../decisions/003-food-split-and-shared-meals.md):
1. **Personal inventory:** Each character carries their own snacks and drinks (bought at the Shop).
2. **3 free daily shared meals:**
   - **Breakfast:** `09:00 AM` (grocery fetch begins `08:30 AM`)
   - **Lunch:** `02:30 PM` (grocery fetch begins `02:00 PM`)
   - **Dinner:** `07:00 PM` (grocery fetch begins `06:30 PM`)
- **Daily rotating runner:** Each game day a different character goes **outside the house** 30 minutes before mealtime to collect the free groceries.
- **Eat together & plated leftovers:** Everyone should be at the table at mealtime; if someone is stuck doing something important (e.g., mid-Work or fainted), their share is **placed on a plate** so they eat it when they return.

## Confirmed & open defaults (see [GAME_RULES.md](../product/GAME_RULES.md))

- **Confirmed:** Shared meal lasts `30 min`, grants `satiety +50` (`mood +5` when eating together), and starting inventory is `1 snack` (`+40` satiety, base price `20`).
- **Confirmed (strict grocery duty):** Every meal shows a reminder banner 30 min prior when it is the player's turn; **no NPC can replace the runner**. After a **15-minute grace window**, reputation (`-5`) and mood (`-5`) drop, a **red alarm** fires, and the character automatically walks to `باب الشقة`. Missing mealtime cancels that meal for **everyone** (nobody eats; future extra consequences planned).
- **Open (Phase 5):** Distinct stats for snacks vs. drinks.

## Acceptance examples

- AC1 — Day 1, Day 2 and Day 3 assign three different characters to fetch groceries at `08:30 AM`, `02:00 PM` and `06:30 PM`.
- AC2 — A character away at the Office at `02:30 PM` finds a saved plated meal waiting upon return.
