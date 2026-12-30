# UI and overlays

All menus, HUD bars, action buttons and message banners are **Flutter widgets** mounted via `FlameGame.overlays`. Speech bubbles attached to characters can live inside Flame (so they track moving heads and zoom cleanly) with crisp cartoon styling.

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
- **Bottom action bar (`action_bar`):**
  - Displays **only actions valid in the current room/context** (e.g., `Eat Snack`, `Eat Meal`, `Sleep`, `Work`, `Buy Snack`, `Chat`, `Steal`, `Save`).
  - When the player taps/clicks a **hotspot**, the character auto-walks there and the matching action button **highlights/opens for confirmation** (no accidental instant trigger).
  - Disabled buttons with unmet requirements (e.g., `Work` when `energy < 30`) remain clearly explained if selected/hovered or show a short requirement chip.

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
