# Current task

**Active state · Phase 4 implemented · awaiting owner GUI verification on Linux**

Phase 4 has been implemented and verified statically and via automated tests on Linux. All changes are left uncommitted.

## Completed in Phase 4

- **Character Select (`lib/ui/character_select.dart`):** 3 side-by-side Egyptian Arabic RTL cards (`أبو علي`, `بكرية`, `سيف`) with personality badges, trait bars (`الشغل`, `الجاذبية`, `التسلل`), save-spot labels (`المكتب`, `التسريحة`, `المخبأ`), and `ابدأ اللعب`. HUD includes a `الشخصيات` button to return.
- **NPC AI state machine & step-by-step simulation (`lib/core/npc_brain.dart`, `lib/data/routines.dart`):**
  - Priority-driven AI for the 2 non-player housemates using the exact same `GameRules` as the player (grocery return → busy countdown → strict grocery duty → urgent energy sleep → urgent satiety snack/leftover → shared meals → hourly routines).
  - Player time skips (`نام`, `كل سناك`, `كل الوجبة`, `دردش`) step both NPCs minute-by-minute.
- **Strict per-meal grocery duty (no replacement!):**
  - Reminder banner shown **30 min before every meal** (`08:30 ص`, `02:00 م`, `06:30 م`).
  - **15-min grace window**: missing it triggers `reputation -5` & `mood -5`, a **red alarm banner**, and **automatically walks** the character to `باب الشقة`.
  - Missing mealtime with no groceries **cancels that meal for everyone** (nobody eats, no plated leftovers created).
- **Chat / Social (`lib/core/social.dart`, `lib/core/rules.dart`):**
  - Mutual relationship gain = **actor's `charm`** (halved if actor `mood == 0`), `15 min`, `mood +10`, 60-min per-pair cooldown.
  - Third-party witness catch prep helper (`applyThirdPartyWitnessCatch`: `-20` rep, `-30` witness, `-30` victim).
- **Scalloped animated cartoon clouds (`lib/ui/hotspot_cloud_overlay.dart`):**
  - True puffy scalloped cloud silhouette drawn via `CustomPainter` with comic outline, top sheen, soft shadow, continuous floating bob animation, spring pop-in, and hover/press button scale feedback.
  - **Distinct NPC social cloud** (sky-blue theme, character dot badge, colored relationship pill, `دردش` button or remaining cooldown).
- **Verified on Linux:**
  - `flutter analyze` → **No issues found**
  - `flutter test` → **36/36 passed**

## Awaiting owner verification

1. Run `flutter run -d linux` and check:
   - Character select screen shows all 3 Arabic cards (`أبو علي`, `بكرية`, `سيف`) clearly and launches with the chosen character + the other two walking around as NPCs.
   - Click a prop (`المكتب`, `التلاجة`, `السرير`) — verify the **cream scalloped cloud** pops in, floats gently, and sticks cleanly while zooming/panning (flipping below near the top HUD).
   - Click an **NPC** — verify the **sky-blue social cloud** pops up with their name, `العلاقة: +0`, and `دردش`; clicking `دردش` updates mood, relationship, and cooldown (and shows `استنى X د` if clicked again inside 60 min).
   - Wait/sleep toward `08:30 ص`: verify the grocery reminder banner appears; miss `08:45 ص` to test the **red alarm**, `سمعة -5`, `مزاج -5`, and **automatic walk to `باب الشقة`**; miss `09:00 ص` to confirm **no food for everyone for that meal**!
   - Also try fetching groceries at `باب الشقة` → `هات الأكل` to confirm the meal serves cleanly at `09:00 ص`.
2. Report any tweaks before I present the **Phase 5 plan and clarifying questions**.
