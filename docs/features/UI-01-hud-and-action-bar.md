# UI-01 HUD & action bar

**Status** — Planned (Phases 3–5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Flutter overlay widgets rendered over the Flame canvas (see [UI and overlays](../design/UI_AND_OVERLAYS.md)):
- **Top bar:** Day, 12-hour **AM/PM clock**, money, room/scene name, Pause button.
- **Need bars below:** `Energy`, `Satiety`, `Mood`, `Reputation`, plus personal snack/drink count.
- **Bottom contextual action bar:** Shows only actions possible right here. Clicking/tapping a hotspot auto-walks there and **opens/highlights** its action button for confirmation.
- Built with `SafeArea` and `44–48px` minimum control height for future Android touch readiness.

## Acceptance examples

- AC1 — Top bar always displays valid 12-hour AM/PM time and updates immediately after time skips.
- AC2 — Only room-relevant actions appear; clicking Omar's desk highlights `Save` without saving until clicked/confirmed.
