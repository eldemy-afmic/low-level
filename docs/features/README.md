# Feature briefs

These briefs capture the design understanding behind the [feature matrix](../product/FEATURE_MATRIX.md). Each brief separates confirmed rules from open questions. None of these briefs authorizes starting code without owner approval for the corresponding phase.

For every feature: keep game rules in plain Dart (`lib/core/`), develop Linux & Windows first with Android readiness preserved, and update the brief when the owner refines behavior. See [workflow](../development/WORKFLOW.md) and [overlaps](OVERLAPS.md).

## Characters and world

- [CHR-01 · Characters & selection](CHR-01-characters-and-selection.md) — Pick Omar, Sara or Ali from 3 cards showing traits and dedicated save slots.
- [WLD-01 · House & rooms](WLD-01-house-and-rooms.md) — Shared two-floor cutaway house (Kitchen, Living Room, 3 Bedrooms).
- [WLD-02 · Exterior scenes](WLD-02-exterior-scenes.md) — Side-view Street, Shop and Office scenes linked to the house.
- [NAV-01 · Pathfinding & movement](NAV-01-pathfinding-and-movement.md) — Waypoint graph walking across doors/stairs + hotspot auto-walk & highlight.
- [CAM-01 · Camera & zoom](CAM-01-camera-and-zoom.md) — Full-house landscape fit with mouse-wheel zoom (pinch later on Android).

## Simulation and needs

- [SIM-01 · Clock & time skips](SIM-01-clock-and-time-skips.md) — Day 1 06:00 AM start, AM/PM clock, step-by-step simulation during skips.
- [SIM-02 · Needs & failures](SIM-02-needs-and-failures.md) — Uniform hourly drain, bounds and state-specific failure penalties.

## Actions and AI

- [ACT-01 · Core actions](ACT-01-core-actions.md) — Eat snack/drink, Sleep (data-driven spots), Work and Buy snack/drink.
- [ACT-02 · Shared meals & snacks](ACT-02-shared-meals-and-snacks.md) — Personal snacks/drinks + 3 free daily shared meals with rotating fetch & plated leftovers.
- [ACT-03 · Social & chat](ACT-03-social-and-chat.md) — Same-room Chat with mutual relationship gain and cooldown.
- [ACT-04 · Stealing & consequences](ACT-04-stealing-and-consequences.md) — Victim/witness immediate interrupts and delayed 2-day trace events.
- [NPC-01 · AI state machine](NPC-01-ai-state-machine.md) — Daily routines, urgent-need overrides, grocery runs and theft interrupts.

## UI, persistence and presentation

- [UI-01 · HUD & action bar](UI-01-hud-and-action-bar.md) — Top day/AM-PM/money bar, need bars and contextual confirmed actions.
- [UI-02 · Feedback & pause](UI-02-feedback-and-pause.md) — Speech bubbles, consequence messages and pause menu.
- [SAV-01 · Save slots & auto-save](SAV-01-save-slots-and-autosave.md) — Per-character JSON save slots, auto-save and character-specific save spots.
- [ART-01 · Art & Rive animation](ART-01-art-and-rive-animation.md) — Original cartoon art, limb cutting and Rive rigging pipeline.
- [AUD-01 · Audio & balancing](AUD-01-audio-and-balancing.md) — `flame_audio` SFX/music, balancing and full-week playtest.
