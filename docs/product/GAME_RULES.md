# Game rules and policy questions

These constraints apply across every phase and feature. Plain Dart code in `lib/core/` enforces these rules with zero Flame imports.

## Confirmed rules

### Characters and starting state
- Three original, data-driven characters:

| Character | Personality | Work | Charm | Stealth |
| --- | --- | --- | --- | --- |
| Omar | Hard worker | 8 | 3 | 4 |
| Sara | Charming | 5 | 9 | 4 |
| Ali | Sneaky | 4 | 5 | 9 |

- Player picks **one** character; the computer controls the other **two**.
- Adding a new character requires only adding data in `lib/data/` — no branching game logic.
- Traits run from **1 to 10**.
- Starting values for every character: `energy = 80`, `satiety = 70`, `mood = 60`, `money = 100`, `reputation = 50`, `relationships = 0` with each other character.
- **Food inventory split:**
  - Each character has a personal inventory of **snacks and drinks** (starting with equivalent of 1 snack; exact item breakdown open below).
  - **Shared main meals** (3 per day) are free/automatic groceries fetched from outside the house — see [shared meals](../features/ACT-02-shared-meals-and-snacks.md).

### Value bounds
- `energy`, `satiety`, `mood`, `reputation`: clamped to **0..100**.
- `relationship[a][b]`: clamped to **-100..100** (for each ordered/mutual pair).
- `money`: integer, **never goes below 0**.

### Clock and uniform hourly drain
- New game starts on **Day 1, 06:00 AM**.
- Time is displayed in **12-hour AM/PM format** (e.g., `Day 1 · 06:00 AM`).
- Real-time rate: **1 real second = 1 game minute**.
- **Uniform hourly drain** (applies during normal play **and** across every action's duration, with no special-case exemptions):
  - `satiety`: **-5** per game hour.
  - `energy`: **-4** per game hour.
  - If `satiety < 20` **or** `energy < 20`, `mood`: **-5** per game hour.
- When an action jumps the clock forward, the action plays a short animation first, then the simulation advances **step-by-step** so both NPCs run routines, movement, meals and scheduled events through the elapsed time. See [decision 002](../decisions/002-step-simulation-and-uniform-drain.md).

### Actions

| Action | Where | Requires | Duration | Direct effect (before uniform drain) |
| --- | --- | --- | --- | --- |
| Eat snack / drink | Kitchen (or snack hotspot; confirm) | 1 personal snack/drink | 20 min | Personal item -1, satiety +40 (snacks/drinks tunable) |
| Shared main meal | House dining table | Meal ready (09:00 AM, 02:30 PM, 07:00 PM) or plated leftover | TBD (e.g., 20–30 min) | Free groceries; refills satiety for all present; saved on plate if busy |
| Sleep | Bed *(data-driven `sleepable` hotspot; desks/offices later)* | Nothing *(allowed at any hour)* | 6 h | Energy +60 *(net +36 after 6×4 = -24 drain)* |
| Work | Office | Energy ≥ 30 | 4 h | Money +`80 + 5 × work`, energy **-14** *(total **-30** with 4×4 = -16 drain)* |
| Buy snack / drink | Shop | Money ≥ price (base 20) | 10 min | Money -price, personal item +1 |
| Chat | Same room as target character | Off cooldown (1 game hour per pair) | 15 min | Mood +10, **mutual** relationship gain |
| Steal | Another character's bedroom | Victim has money ≥ 50 | 5 min (0 if caught) | Transfer 50 from victim to thief (unless caught) |

### Stealing consequences
- **Immediate catch:** If the **victim** *or* a **third character witness** is in the room and awake:
  - Action **interrupts immediately** (no 5-minute wait).
  - Angry reaction shown.
  - Stolen money (50) is returned (never kept).
  - Relationship **-30**, reputation **-20**.
- **Unwitnessed theft:** Thief takes 50 from victim. A delayed trace check is scheduled **2 game days later** with probability `(10 - stealth) × 10%`:
  - Omar (stealth 4): 60% trace chance
  - Sara (stealth 4): 60% trace chance
  - Ali (stealth 9): 10% trace chance
- **If traced 2 game days later:**
  - Thief loses **100 money** (clamped to ≥ 0).
  - Thief loses **20 reputation**.
  - Thief's relationship with victim drops by **-30**.
- Delayed consequences live in the **scheduled-events list**, which is serialized and saved with the game.

### State-specific failure rules (confirmed starting values)

| Condition | Failure / penalty |
| --- | --- |
| `energy == 0` | **Faint on the spot** for 2 game hours; wake up with `energy = 25`, `mood -10` *(optional: `reputation -5` if fainting in public)* |
| `satiety == 0` | Work pay drops by **-50%** |
| `satiety < 20` (and > 0) | Work pay drops by **-25%** |
| `mood == 0` | **Half** relationship gain from Chat and **-20%** work pay |
| `reputation == 0` | Shop charges **+25%** (`25` instead of `20`) and caught/trace risk increases *(exact bonus % open)* |

### Interaction & saves
- **Hotspot tapping/clicking:** Auto-walks the character to the hotspot and **opens/highlights** the action button for player confirmation (does not auto-trigger immediately).
- **Save slots:** **Separate save slot per playable character** (Omar, Sara, Ali).
- **Auto-save:** Enabled (e.g., on action completion, sleep, scheduled event resolution, pause/exit).
- **Manual save spot:** An in-game hotspot inside the house whose location/prop **differs per playable character**.

## Open policy questions to resolve before relevant phases

| Before phase | Question | Proposed default |
| --- | --- | --- |
| Phase 3 | Exact snack vs. drink starting items, prices and stat effects | Start with 1 snack (`+40` satiety, price `20`). Add distinct drinks in Phase 5. |
| Phase 3 | Duration and satiety gain of a shared main meal | `30 min`, `satiety +50` (and small `mood +5` when eaten together). |
| Phase 3 | Does Work's `-50%` satiety penalty stack multiplicatively or additively with mood's `-20%`? | Multiplicative (`pay × satietyMult × moodMult`), rounded to int. |
| Phase 4 | Chat gain: does each character gain the **actor's** `charm`, or each other's `charm`? | Both gain the **actor's** `charm` (halved if actor `mood == 0`). |
| Phase 4 | When a **third character witness** catches a theft, which relationships drop? | `-30` with the witness immediately, and `-30` with the victim once witness tells them. |
| Phase 5 | Exact reputation-0 extra caught/trace risk % | `+20%` trace chance (capped at 100%). |
| Phase 6 | Which specific bedroom prop is each character's save spot? | Omar: desk/notebook; Sara: vanity/diary; Ali: hidden stash box. |

Update this file immediately whenever the owner confirms or adjusts any rule above.
