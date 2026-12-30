# Product requirements

## Purpose

Build an original, single-player 2D life simulator in Flutter and Flame. The player chooses one of three cartoon housemates and navigates everyday life in a shared cutaway house and nearby town: moving around, working, eating, sleeping, socializing and sometimes stealing. Every action has immediate or delayed consequences while the computer controls the other two housemates.

The visual framing takes inspiration solely as a genre reference from side-view comedy sneaking games (such as *Neighbours from Hell*): buildings viewed straight from the side with the front wall removed, exaggerated cartoon characters and funny reaction bubbles. All characters, art, names, audio and level layouts are original.

## Target platforms

| Priority | Platform | Orientation & controls | Notes |
| --- | --- | --- | --- |
| 1 | **Linux** | Landscape window, mouse click + scroll-wheel zoom | Primary development & SDK machine |
| 1 | **Windows** | Landscape window, mouse click + scroll-wheel zoom | Target alongside Linux |
| 2 | **Android** | Landscape, touch tap + pinch-to-zoom | Kept in mind from Phase 1 (responsive UI, large touch hotspots) |

Android Studio is **not** required until Android builds/emulation begin. See [decision 001](decisions/001-platform-order-and-sdk.md) and [setup](../development/SETUP.md).

## Player outcomes

- Pick Omar, Sara or Ali from a character-select screen and immediately see their personality, traits and dedicated save slot.
- View the whole shared house at once in landscape, zoom in/out with the mouse wheel (later pinch-to-zoom on Android), and click/tap a floor spot or object hotspot to walk there.
- Manage time, energy, satiety, mood, money, personal snacks/drinks, reputation and pairwise relationships while sharing three daily meals with housemates.
- Experience clear, funny feedback (speech bubbles and short messages) whenever actions succeed, fail, trigger need penalties or cause theft consequences.
- Watch the other two characters follow believable daily routines, fetch groceries before shared meals, react to urgent needs and interrupt thefts they witness.
- Save progress automatically and manually via a character-specific in-house save spot, with separate save slots per character.

## Project identity

- **Project root:** `/home/admins/afmic-apps/tmp/low-level` (Linux workstation)
- **Flutter `--org`:** `com.dmy.lowlevel`
- **Dart package / `--project-name`:** `com_dmy_low_level` *(see [SETUP.md](../development/SETUP.md))*
- **Technology:** Latest stable Flutter + Flame, Flutter overlays for UI, `shared_preferences` for saves, `flame_audio` for sound, `flame_rive` after Phase 6 prototype.

## Release acceptance

Use [the feature matrix](FEATURE_MATRIX.md) as scope inventory and [the roadmap](../planning/ROADMAP.md) for phased delivery. Each phase stops for owner verification on Linux (and Windows when ready). Final acceptance (Phase 8) requires playing a full in-game week without errors, with working consequences across save/load restarts, replaced Rive art, audio and balanced rules.
