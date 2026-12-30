# CAM-01 Camera & zoom

**Status** — Planned (Phases 1–2) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Landscape camera framing the **entire house on screen at once** by default (`fitScale`), adjusted automatically on window resize and accounting for top HUD and bottom action bar overlays.
- **Linux & Windows:** Mouse-wheel zoom clamped between `fitScale` and `fitScale × 2.5`, plus optional pan when zoomed in.
- **Android (later):** Pinch-to-zoom wired to the same clamped zoom controller.

## Acceptance examples

- AC1 — Resizing the Linux/Windows window keeps the entire house visible at default zoom.
- AC2 — Scrolling the mouse wheel zooms smoothly without letting the house vanish off-screen or zoom past bounds.
