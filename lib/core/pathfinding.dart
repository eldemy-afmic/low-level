/// Pure Dart navigation and distance-weighted waypoint pathfinding.
library;

import 'world.dart';

/// A resolved multi-segment walk route across rooms, doors and stairs.
class WalkRoute {
  const WalkRoute({
    required this.points,
    this.targetHotspot,
  });

  final List<WorldPoint> points;
  final Hotspot? targetHotspot;

  WorldPoint? get destination => points.isEmpty ? null : points.last;
}

/// Resolves floor clicks, hotspot approaches and shortest waypoint paths
/// within a [SceneDefinition].
class Pathfinder {
  const Pathfinder(this.scene);

  final SceneDefinition scene;

  /// Resolves a player tap/click in world coordinates to a valid floor target.
  ///
  /// Returns `null` when the click lands outside every room.
  WorldPoint? resolveWalkTarget(WorldPoint worldPoint) {
    final room = scene.roomAt(worldPoint);
    if (room == null) return null;
    if (room.id == RoomId.stairwell) {
      final wp = _nearestWaypointInRoom(room.id, worldPoint);
      return wp?.position ?? room.clampToFloor(worldPoint.x);
    }
    return room.clampToFloor(worldPoint.x);
  }

  /// Resolves a full walk route from [from] to a floor point inside the room
  /// containing [worldPoint].
  WalkRoute? resolveFloorRoute(WorldPoint from, WorldPoint worldPoint) {
    final targetRoom = scene.roomAt(worldPoint);
    if (targetRoom == null) return null;

    final target = resolveWalkTarget(worldPoint)!;
    final fromRoom = scene.roomAt(from);

    // Same room horizontal move (excluding stairwell diagonal snapping).
    if (fromRoom != null &&
        fromRoom.id == targetRoom.id &&
        targetRoom.id != RoomId.stairwell) {
      return WalkRoute(points: [target]);
    }

    final path = _bestRouteBetween(
      from: from,
      fromRoomId: fromRoom?.id,
      to: target,
      toRoomId: targetRoom.id,
    );
    return WalkRoute(points: path);
  }

  /// Resolves a full walk route from [from] to [hotspot.approachWaypointId].
  WalkRoute resolveHotspotRoute(WorldPoint from, Hotspot hotspot) {
    final approachWp = scene.waypointById(hotspot.approachWaypointId);
    final fromRoom = scene.roomAt(from);

    if (fromRoom != null && fromRoom.id == hotspot.roomId) {
      return WalkRoute(
        points: [approachWp.position],
        targetHotspot: hotspot,
      );
    }

    final startCandidates = fromRoom != null
        ? scene.waypointsInRoom(fromRoom.id)
        : scene.waypoints;
    final bestPath = _bestWaypointPath(
      from: from,
      startCandidates: startCandidates,
      goalWp: approachWp,
    );

    final points = _trimLeadingCurrent(from, bestPath.map((w) => w.position));
    if (points.isEmpty) {
      points.add(approachWp.position);
    }
    return WalkRoute(points: points, targetHotspot: hotspot);
  }

  /// Returns the closest waypoint to [point] across the scene.
  Waypoint? nearestWaypoint(WorldPoint point) {
    if (scene.waypoints.isEmpty) return null;
    var best = scene.waypoints.first;
    var bestDistance = best.position.distanceTo(point);
    for (final wp in scene.waypoints.skip(1)) {
      final distance = wp.position.distanceTo(point);
      if (distance < bestDistance) {
        best = wp;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// Computes the distance-weighted shortest path (Dijkstra) from [startId]
  /// to [goalId]. Returns an empty list if unreachable.
  List<Waypoint> findPath(WaypointId startId, WaypointId goalId) {
    final byId = {for (final wp in scene.waypoints) wp.id: wp};
    if (!byId.containsKey(startId) || !byId.containsKey(goalId)) {
      return const [];
    }
    if (startId == goalId) {
      return [byId[startId]!];
    }

    final distances = <WaypointId, double>{startId: 0};
    final cameFrom = <WaypointId, WaypointId?>{startId: null};
    final unvisited = byId.keys.toSet();

    while (unvisited.isNotEmpty) {
      WaypointId? currentId;
      var bestDist = double.infinity;
      for (final id in unvisited) {
        final d = distances[id];
        if (d != null && d < bestDist) {
          bestDist = d;
          currentId = id;
        }
      }
      if (currentId == null) break;
      if (currentId == goalId) {
        return _reconstruct(goalId, cameFrom, byId);
      }

      unvisited.remove(currentId);
      final current = byId[currentId]!;

      for (final neighborId in current.neighbors) {
        if (!unvisited.contains(neighborId)) continue;
        final neighbor = byId[neighborId]!;
        final edgeCost = current.position.distanceTo(neighbor.position);
        final tentative = bestDist + edgeCost;
        if (tentative < (distances[neighborId] ?? double.infinity)) {
          distances[neighborId] = tentative;
          cameFrom[neighborId] = currentId;
        }
      }
    }

    return const [];
  }

  /// Total geometric cost of a waypoint sequence.
  double pathLength(List<Waypoint> path) {
    var total = 0.0;
    for (var i = 1; i < path.length; i++) {
      total += path[i - 1].position.distanceTo(path[i].position);
    }
    return total;
  }

  List<WorldPoint> _bestRouteBetween({
    required WorldPoint from,
    required RoomId? fromRoomId,
    required WorldPoint to,
    required RoomId toRoomId,
  }) {
    final startCandidates = fromRoomId != null
        ? scene.waypointsInRoom(fromRoomId)
        : scene.waypoints;
    final goalCandidates = scene.waypointsInRoom(toRoomId);

    var bestCost = double.infinity;
    var bestChain = <Waypoint>[];

    for (final start in startCandidates) {
      for (final goal in goalCandidates) {
        final chain = findPath(start.id, goal.id);
        if (chain.isEmpty) continue;
        final cost =
            from.distanceTo(start.position) +
            pathLength(chain) +
            goal.position.distanceTo(to);
        if (cost < bestCost) {
          bestCost = cost;
          bestChain = chain;
        }
      }
    }

    if (bestChain.isEmpty) {
      return [to];
    }

    final points = _trimLeadingCurrent(from, bestChain.map((w) => w.position));
    if (points.isEmpty || points.last.distanceTo(to) > 1.0) {
      points.add(to);
    }
    return points;
  }

  List<Waypoint> _bestWaypointPath({
    required WorldPoint from,
    required List<Waypoint> startCandidates,
    required Waypoint goalWp,
  }) {
    var bestCost = double.infinity;
    var bestChain = <Waypoint>[];

    for (final start in startCandidates) {
      final chain = findPath(start.id, goalWp.id);
      if (chain.isEmpty) continue;
      final cost = from.distanceTo(start.position) + pathLength(chain);
      if (cost < bestCost) {
        bestCost = cost;
        bestChain = chain;
      }
    }
    return bestChain;
  }

  Waypoint? _nearestWaypointInRoom(RoomId roomId, WorldPoint point) {
    final list = scene.waypointsInRoom(roomId);
    if (list.isEmpty) return null;
    var best = list.first;
    var bestDist = best.position.distanceTo(point);
    for (final wp in list.skip(1)) {
      final d = wp.position.distanceTo(point);
      if (d < bestDist) {
        best = wp;
        bestDist = d;
      }
    }
    return best;
  }

  List<WorldPoint> _trimLeadingCurrent(
    WorldPoint from,
    Iterable<WorldPoint> raw,
  ) {
    final result = <WorldPoint>[];
    for (final point in raw) {
      if (result.isEmpty && from.distanceTo(point) <= 2.0) continue;
      if (result.isNotEmpty && result.last.distanceTo(point) <= 1.0) continue;
      result.add(point);
    }
    return result;
  }

  List<Waypoint> _reconstruct(
    WaypointId goalId,
    Map<WaypointId, WaypointId?> cameFrom,
    Map<WaypointId, Waypoint> byId,
  ) {
    final path = <Waypoint>[];
    WaypointId? step = goalId;
    while (step != null) {
      path.add(byId[step]!);
      step = cameFrom[step];
    }
    return path.reversed.toList();
  }
}
