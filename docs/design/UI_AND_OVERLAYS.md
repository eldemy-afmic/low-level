# UI and overlays

All menus, HUD bars, floating action popups and message banners are **Flutter widgets** mounted via `FlameGame.overlays`. All player-facing copy uses **Egyptian Arabic (العامية المصرية)** with **RTL** direction (`TextDirection.rtl`). Speech bubbles attached to characters can live inside Flame (so they track moving heads and zoom cleanly) with crisp cartoon styling.

## Screens & overlay layout

### 1. Character select (`character_select`)
- Shown on launch (and from Pause → Return to Menu).
- Landscape row of **3 character cards**: **Omar**, **Sara**, **Ali**.
- Each card shows:
  - Portrait placeholder (colored silhouette/icon until Phase 7)
  - Name & personality badge
  - Trait bars (`Work`, `Charm`, `Stealth`, scale 1–10)
  - Dedicated **save slot status** (`No save yet` or `Day X · HH:MM AM/PM · $Money`)
  - `Continue` (if save exists) and `New Game` buttons

### 2. In-game HUD (`hud`)
- **Top bar:** Day counter, 12-hour **AM/PM clock** (`Day 1 · 06:00 AM`), current **money**, current scene/room label, and **Pause** button.
- **Need bars directly below:** Compact color-coded bars for `Energy`, `Satiety`, `Mood`, `Reputation` (with warning pulse/tint when `< 20` or `== 0`), plus personal snack/drink count badge.
- **Middle:** Unobstructed live Flame cutaway scene with mouse-wheel zoom (pinch later on Android).
- **Floating hotspot action cloud (replaces fixed bottom bar):**
  - Stays **hidden while walking**; pops open right **when the character arrives** at the hotspot, anchored directly above the prop (tracking camera zoom, pan and window resize, clamped inside the viewport).
  - Prop labels stay clean without `(حفظ)` suffixes (e.g., `المكتب`, `التسريحة`, `المخبأ`); the cloud displays the actions (e.g., `نام`, `كل سناك`, `كل الوجبة`, `احفظ`, `اسرق`, `انزل الشارع`) for player confirmation.
  - Disabled buttons with unmet requirements explain why clearly (e.g., `طاقتك أقل من 30`).

### 3. Feedback (`feedback`)
- **Speech bubbles:** Short expressive reactions above characters (e.g., `Zzz...`, `Hey! My money!`, `Yum!`, `So tired...`).
- **Consequence toast/banner:** Concise non-blocking message at the edge of the screen for every state change or consequence (e.g., `Traced! Ali lost $100, -20 rep, -30 rel with Sara`).

### 4. Pause menu (`pause_menu`)
- **Resume**
- **Save** (manual save to active character slot)
- **Return to Menu** (auto-saves before leaving, or prompts clearly)

## Cross-platform responsiveness

- Keep clickable/tappable buttons at least `44–48px` tall for comfortable future Android touch targets.
- Use `SafeArea` padding so Android notches and gesture bars never clip the top HUD or bottom action bar.
- Test desktop window resizing from `1280×720` up to `1920×1080` and narrower landscape ratios.
