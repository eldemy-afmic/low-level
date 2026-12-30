# UI-01 HUD & action bar

**Status** — Planned (Phases 3–5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Flutter overlay widgets rendered over the Flame canvas in **Egyptian Arabic (RTL)** (see [UI and overlays](../design/UI_AND_OVERLAYS.md)):
- **Top bar:** Day, 12-hour **AM/PM clock** (`ص / م`), money, room/scene name, Pause button.
- **Need bars below:** `الطاقة`, `الشبع`, `المزاج`, `السمعة`, plus personal snack/drink count.
- **Floating cloud action popup on the hotspot:** Clicking/tapping a hotspot auto-walks there and opens a **cartoon cloud popup right above the prop** with its action button(s) for confirmation (replaces the fixed bottom bar).
- Built with `SafeArea` and `44–48px` minimum control height for future Android touch readiness.

## Acceptance examples

- AC1 — Top bar always displays valid 12-hour AM/PM time and updates immediately after time skips.
- AC2 — Only room-relevant actions appear; clicking Omar's desk highlights `Save` without saving until clicked/confirmed.
