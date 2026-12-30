# NAV-01 Pathfinding & movement

**Status** — Planned (Phases 1–2) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

Plain Dart waypoint graph (`lib/core/pathfinding.dart`) routing characters horizontally on each floor and through doors/stairs across rooms.
- Clicking/tapping a **floor spot** finds the nearest waypoint and walks there.
- Clicking/tapping a **hotspot** auto-walks to `hotspot.approachWaypointId` and opens a **floating cloud popup** directly above the hotspot with the matching action button(s) for player confirmation (does not auto-execute).

## Acceptance examples

- AC1 — Every room and hotspot in the 2-floor house is reachable from any other room.
- AC2 — Tapping a bed walks the character to the bed and highlights `Sleep` without starting Sleep until confirmed.
