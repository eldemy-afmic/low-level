# Current task

**Active state · Phase 3 implemented · awaiting owner GUI verification on Linux**

Phase 3 (plus the Phase 2 polish: **Egyptian Arabic RTL**, **floating cloud popup above hotspots**, clean prop labels without `(حفظ)`, and stair/doorway seam fixes) has been implemented and verified statically and via automated tests on Linux.

## Completed in Phase 3

- **Egyptian Arabic (العامية المصرية) & RTL** across all player-facing UI, room labels (`اوضة عمر`, `اوضة سارة`, `اوضة علي`, `الطُرقة`, `المطبخ`, `الريسبشن`), clean prop labels (`السرير`, `المكتب`, `التسريحة`, `المخبأ`, `التلاجة`, `ركن السناكس`, `السُفرة`, `باب الشقة`), action buttons (`نام`, `كل سناك`, `كل الوجبة`, `احفظ`, `اسرق`, `انزل الشارع`), speech bubbles and feedback banner.
- **Floating cartoon cloud popup (`lib/ui/hotspot_cloud_overlay.dart`)**: hidden while walking, pops open directly above the hotspot on arrival, tracks camera zoom/pan/resize and clamps inside viewport bounds. Replaced the fixed bottom bar.
- **Visual seam fixes:** opened the hallway floor slab cleanly at the top of the stairwell and smoothed ground-floor doorway openings. Added `topInset` / `bottomInset` support in `CameraBounds` so the house centers cleanly beneath the top HUD.
- **Pure Dart simulation engine (`lib/core/`, `lib/data/`):**
  - `clock.dart` — Day 1, `06:00 ص` start, 12-hour Arabic AM/PM formatting (`ص / م`), day rollover.
  - `character.dart` — `CharacterDefinition`, `CharacterState` with bounds clamping and exact integer mod-60 drain carry (zero floating-point drift).
  - `action.dart` & `scheduler.dart` — `MealSlot`, `SharedMealState`, `ActionDefinition`, `ActionResult`, `EventScheduler`.
  - `rules.dart` — uniform hourly drain (`satiety -5/h`, `energy -4/h`, `mood -5/h` when `< 20`), state-specific failures (fainting 2h + wake `25` + `mood -10` + **`reputation -5` in public**, multiplicative Work pay penalties, mood `0` half chat, rep `0` shop price `25`), Eat Snack, Sleep (any hour on any `sleepSpot`), Shared Meal skeleton, and Work math (`-14` + `-16` = `-30`).
  - `lib/data/characters.dart`, `actions.dart`, `routines.dart` (3 daily meals `09:00 ص`, `02:30 م`, `07:00 م`, prep 30m earlier, rotating daily runner).
- **HUD & feedback:** `lib/ui/hud_overlay.dart`, `lib/ui/feedback_banner.dart`, `lib/game/components/speech_bubble_component.dart`.
- **Verified on Linux:**
  - `flutter analyze` → **No issues found**
  - `flutter test` → **29/29 passed**

## Awaiting owner verification

1. Run `flutter run -d linux` and check:
   - Everything reads cleanly right-to-left in Egyptian Arabic (`اليوم 1 · 06:00 ص`, `100 ج`, `سناكس: 1`, `الطاقة`, `الشبع`, `المزاج`, `السمعة`).
   - Top of the stairwell connects cleanly into `الطُرقة`, and ground-floor doorway seams look clean.
   - House sits cleanly below the top HUD without overlapping.
   - Clicking a prop (e.g., `المكتب` or `السرير`) keeps the cloud **hidden while walking** and **pops the cartoon cloud directly above the prop on arrival** (`المكتب` shows `احفظ` / `اسرق`; `السرير` shows `نام`).
   - Waiting ~1 minute advances clock minute-by-minute (`1s = 1 min`), drains stats gradually, triggers meal prep (`08:30 ص`) & meal start (`09:00 ص`), and eating a snack (`التلاجة` → `كل سناك`) or sleeping (`السرير` → `نام`) updates clock, HUD bars, speech bubble, and bottom feedback banner.
   - Zooming/panning while a cloud is open keeps the cloud pinned above the hotspot.
2. Report any visual or wording tweaks before I present the **Phase 4 plan and clarifying questions**.
