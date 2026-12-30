# WLD-01 House & rooms

**Status** — Planned (Phases 1–2) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

One shared, side-view cutaway house with two floors and five rooms (colored rectangles until Phase 7):
- **Upper floor (Floor 1):** Omar's Bedroom, Sara's Bedroom, Ali's Bedroom — each with its own `sleepSpot` bed, `saveSpotOwnerId` save prop, and `ownerCharacterId` (used for stealing).
- **Ground floor (Floor 0):** Kitchen (snack/drink hotspot, fridge) and Living Room (shared dining table for the 3 daily meals, front door to Street in Phase 5).
- Connected via doors and stairs defined as waypoint edges in `lib/data/rooms.dart`.

## Acceptance examples

- AC1 — Phase 1: Single room renders with a labeled placeholder rectangle walking to any click/tap.
- AC2 — Phase 2: All 5 rooms, doors, stairs and hotspots render cleanly inside one landscape frame.
