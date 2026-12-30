# Navigation and camera

## House layout (two-floor cutaway)

All three characters share one side-view cutaway house with two floors, private bedrooms linked by an upper hallway, and a narrow vertical stairwell connecting the Living Room up to the hallway:

```text
+--------------------+--------------------+--------------------+
|   Omar's Bedroom   |   Sara's Bedroom   |   Ali's Bedroom    |   Floor 1 (Bedrooms)
|  [Bed] [Desk/Save] | [Bed] [Vanity/Save]|  [Bed] [Stash Box] |
+---------v----------+---------v----------+---------v----------+
|                  Upper Hallway (door landings)               |   Hallway
+--------------------------------------------------+-----------+
|        Kitchen        |       Living Room        | Stairwell |   Floor 0 (Ground)
| [Fridge][SnackCtr]    | [DiningTable][FrontDoor] |  /// up   |
+-----------------------+--------------------------+-----------+
                                          └──▶ Street (Phase 5)
```

*(Exact coordinates live in `lib/data/rooms.dart` inside a `1280 × 720` landscape world frame.)*

## Waypoint graph & pathfinding

- Each room contains horizontal floor waypoints positioned at a uniform floor baseline `y` per floor.
- Adjacent rooms connect via **door** waypoints; floors connect via a **stair** edge connecting the ground-floor landing to the upper-floor hallway.
- **Algorithm:** Shortest path (BFS for unweighted hops or Dijkstra weighted by pixel distance) in plain Dart `lib/core/pathfinding.dart`.
- **Execution:**
  - Floor click/tap → finds nearest floor waypoint in the target room → computes path → walks horizontally segment by segment, ascending/descending stairs between floors.
  - Hotspot click/tap → computes path to `hotspot.approachWaypointId` → upon arrival, **opens and highlights** the contextual action button in the bottom bar so the player can confirm (no silent auto-execution).

## Camera & zoom

- **Default fit:** Scale the world dynamically so the **entire house** fits comfortably inside the landscape viewport (accounting for the HUD top bar and bottom action bar overlays).
- **Desktop zoom (Linux & Windows):** Mouse-wheel scroll zooms smoothly in and out around a clamped range (e.g., `minZoom = fitScale`, `maxZoom = fitScale × 2.5`). Optional drag-pan when zoomed in.
- **Android zoom (later):** Pinch-to-zoom wired into the exact same camera bounds controller.
- **Resize safety:** Recalculate `fitScale` whenever the window resizes so the whole house stays cleanly framed on Linux/Windows and different Android aspect ratios.

## Multi-scene extension (Phase 5)

The exterior **Street**, **Shop** and **Office** reuse the exact same `SceneDefinition`, waypoint graph and horizontal walking logic:
- Exiting the house Front Door transitions the rendered scene to `street`, with hotspots/doors to enter `shop` or `office`.
- NPCs continue simulating on their real coordinates in non-visible scenes — when the player returns to a scene, NPCs render immediately where the simulation says they are.
