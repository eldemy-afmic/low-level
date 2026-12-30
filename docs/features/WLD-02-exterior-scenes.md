# WLD-02 Exterior scenes

**Status** — Deferred (skipped for now per owner request) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Add three side-view scenes outside the house using the same `SceneDefinition` and waypoint graph model:
- **Street:** Connects the house Front Door, Shop and Office. Also serves as the outside destination for rotating daily grocery runs.
- **Shop:** Counter hotspot to buy personal snacks and drinks.
- **Office:** Desk hotspot for `Work` (4h); structured so future desks/offices can optionally declare `sleepSpot` hotspots.

## Acceptance examples

- AC1 — Leaving the house transitions smoothly to Street, Shop and Office and back.
- AC2 — NPCs keep simulating accurately when in scenes not currently visible.
