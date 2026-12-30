# Current task

**Active state · Documentation baseline created · awaiting owner go-ahead for Phase 1**

No application code, `pubspec.yaml` or Flutter platform folders have been created yet (per owner instruction not to start Phase 1 yet).

## Completed in this step

- Created full documentation structure in `c:\ELDemy\low-level\docs/` modeled on `ERP-Suits-Store/docs`, plus root [AGENTS.md](../../AGENTS.md).
- Captured all confirmed decisions:
  - Linux & Windows first, Android later (Flutter SDK on Linux; no Android Studio needed yet).
  - Landscape fit-whole-house camera + mouse-wheel zoom (pinch later on Android).
  - Shared 2-floor house: Kitchen + Living Room (ground), Omar/Sara/Ali separate bedrooms (upper).
  - Start **Day 1, 06:00 AM** with 12-hour AM/PM display.
  - Step-by-step NPC simulation during player time skips.
  - Uniform hourly drain; Work action delta **-14** + 4h drain **-16** = **-30 total**.
  - State-specific failures confirmed (energy 0 fainting, satiety 0/`<20` work pay penalty, mood 0 half chat + -20% work pay, reputation 0 +25% shop price & higher trace risk).
  - Chat mutual relationship gain + 1h per-pair cooldown.
  - Sleep allowed at any hour on data-driven sleep spots (desks/offices later).
  - Steal: third-party witness also catches; immediate interrupt; delayed 2-day trace = **money -100, reputation -20, victim relationship -30**.
  - Food split: personal snacks/drinks + 3 daily free shared meals (**09:00 AM**, **02:30 PM**, **07:00 PM**) with rotating daily grocery runner 30m prior and plated leftovers for busy characters.
  - Hotspot click/tap auto-walks there and opens/highlights the action button for confirmation.
  - Auto-save enabled + separate save slots per character + per-character in-house save spots.
  - Package identity confirmed: `--org com.dmy.lowlevel` and Dart package / `--project-name com_dmy_low_level`.

## Remaining before Phase 1

1. **Explicit green light:** Reply **"start Phase 1"** when ready to generate the Phase 1 project files and Linux setup commands.

*(Later-phase open defaults — snack vs. drink stats, exact meal duration/satiety, stacking order, Chat actor-vs-other charm, witness relationship drop, rep-0 trace % bonus, and exact bedroom save-spot props — are tracked cleanly in [GAME_RULES.md](../product/GAME_RULES.md).)*
