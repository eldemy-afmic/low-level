# WLD-01 House & rooms

**Status** — Planned (Phases 1–2) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

One shared, side-view cutaway house with two floors, an upper hallway, a narrow vertical stairwell, and five playable rooms (colored rectangles until Phase 7):
- **Upper floor (Floor 1):** Omar's Bedroom (`Bed`, `Desk / Save`), Sara's Bedroom (`Bed`, `Vanity / Save`), Ali's Bedroom (`Bed`, `Stash Box / Save`) — each with its own `sleepSpot` bed, `saveSpotOwnerId` save prop, and `ownerCharacterId` (used for stealing).
- **Upper Hallway:** Connects all three bedroom doorways without requiring characters to cross another bedroom.
- **Ground floor (Floor 0):** Kitchen (`Fridge`, `Snack Counter`), Living Room (`Dining Table`, `Front Door` to Street in Phase 5), and a narrow **vertical stairwell** on the right connecting the Living Room diagonally up to the Upper Hallway.
- Connected via doors and stairs defined as waypoint edges in `lib/data/rooms.dart`.

## Acceptance examples

- AC1 — Phase 1: Single room renders with a labeled placeholder rectangle walking to any click/tap.
- AC2 — Phase 2: All 5 rooms, doors, stairs and hotspots render cleanly inside one landscape frame.
