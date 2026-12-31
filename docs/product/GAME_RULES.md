# Game rules and policy questions

These constraints apply across every phase and feature. Plain Dart code in `lib/core/` enforces these rules with zero Flame imports.

## Confirmed rules

### Characters and starting state
- Three original, data-driven characters:

| Character | Gender | Personality | Work | Charm | Stealth |
| --- | --- | --- | --- | --- | --- |
| **أبو علي** *(internal id: `omar`)* | Male | Hard worker (`مجتهد`) | 8 | 3 | 4 |
| **بكرية** *(internal id: `sara`)* | Female | Charming (`دمها خفيف`) | 5 | 9 | 4 |
| **سيف** *(internal id: `ali`)* | Male | Sneaky (`شقي ومكار`) | 4 | 5 | 9 |

- Player picks **one** character; the computer controls the other **two**.
- Adding a new character requires only adding data in `lib/data/` — no branching game logic.
- Traits run from **1 to 10**.
- Starting values for every character: `energy = 80`, `satiety = 70`, `mood = 60`, `money = 100`, `reputation = 50`, `relationships = 0` with each other character.
- **Food inventory split:**
  - Each character has a personal inventory of **snacks and drinks** (starting with **1 snack**: `+40` satiety, `20` base price; distinct drinks added in Phase 5).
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
| Shared main meal | House dining table | Meal ready (09:00 AM, 02:30 PM, 07:00 PM) or plated leftover | **30 min** | Free groceries; **`satiety +50`** (`mood +5` when eaten together); saved on plate if busy |
| Sleep | Bed *(data-driven `sleepable` hotspot; desks/offices later)* | Nothing *(allowed at any hour)* | 6 h | Energy +60 *(net +36 after 6×4 = -24 drain)* |
| Work | Office | Energy ≥ 30 | 4 h | Money +`80 + 5 × work`, energy **-14** *(total **-30** with 4×4 = -16 drain)* |
| Buy snack / drink | Shop | Money ≥ price (base 20) | 10 min | Money -price, personal item +1 |
| Chat | Same room as target character | Off cooldown (1 game hour per pair) | 15 min | Mood +10, **mutual** relationship gain = **actor's `charm`** (halved if actor `mood == 0`) |
| Steal | Another character's bedroom | Victim has money ≥ 50 | 5 min (0 if caught) | Transfer 50 from victim to thief (unless caught) |

### Grocery duty & missed meals (confirmed)
- Each game day assigns one character as the grocery runner for all 3 meals (`09:00 AM`, `02:30 PM`, `07:00 PM`). **No one else can replace the assigned character.**
- **30 minutes prior** (`08:30 AM`, `02:00 PM`, `06:30 PM`): show a reminder banner (e.g., `دورك تجيب حاجات الفطار من باب الشقة`) for **every** meal.
- **15-minute grace window:** If the assigned character has not gone out through the Front Door within 15 game minutes:
  - Reduce **reputation** (`-5`, initial tunable default) and **mood** (`-5`).
  - Trigger a **red alarm banner**.
  - **Automatically walk** the character to `باب الشقة` to fetch the groceries.
- If they still fail to exit before mealtime: **no food for everyone for that meal** (nobody eats, no plated leftovers created). *(Additional consequences will be added later.)*

### Stealing consequences
- **Immediate catch:** If the **victim** *or* a **third character witness** is in the room and awake:
  - Action **interrupts immediately** (no 5-minute wait).
  - Angry reaction shown.
  - Stolen money (50) is returned (never kept).
  - Victim catch: relationship **-30**, reputation **-20**.
  - **Third-party witness catch:** relationship **-30 with the witness immediately**, and **-30 with the victim** once the witness tells them; reputation **-20**.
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
| `energy == 0` | **Faint on the spot** for 2 game hours; wake up with `energy = 25`, `mood -10`, and **`reputation -5`** when fainting outside the character's own bedroom |
| `satiety == 0` | Work pay drops by **-50%** *(stacks multiplicatively with mood `-20%`: `pay × satietyMult × moodMult`, rounded)* |
| `satiety < 20` (and > 0) | Work pay drops by **-25%** |
| `mood == 0` | **Half** relationship gain from Chat and **-20%** work pay |
| `reputation == 0` | Shop charges **+25%** (`25` instead of `20`) and caught/trace risk increases by **`+20%`** (capped at `100%`) |

### Interaction, language & saves
- **Game language:** **Egyptian Arabic (العامية المصرية)** with **RTL** layout for all player-facing UI, room labels, hotspot names, action buttons, speech bubbles and feedback messages. *(Code identifiers and engineering docs remain in English.)*
- **Hotspot tapping/clicking:** Auto-walks the character to the hotspot (cloud stays **hidden while walking**) and pops open a **floating cloud / cartoon popup bubble directly above the hotspot** on arrival with the action button(s) for confirmation (prop labels stay clean without `(حفظ)`, e.g. `المكتب`; the cloud displays `احفظ`).
- **Save slots:** **Separate save slot per playable character** (Omar, Sara, Ali).
- **Auto-save:** Enabled (e.g., on action completion, sleep, scheduled event resolution, pause/exit).
- **Manual save spot:** An in-game hotspot inside the house whose location/prop **differs per playable character** (confirmed: **Omar = Desk/Notebook**, **Sara = Vanity/Diary**, **Ali = Stash Box**).

## Open policy questions to resolve before relevant phases

| Before phase | Question | Proposed default |
| --- | --- | --- |
- **No pending open policy questions.** *(Add custom character characteristics for `أبو علي`, `بكرية` and `سيف` after Phase 6; revisit exterior scenes when ready.)*

Update this file immediately whenever the owner confirms or adjusts any rule above.
