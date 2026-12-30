import 'package:com_dmy_low_level/core/pathfinding.dart';
import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('House scene & Pathfinder (Phase 2)', () {
    const pathfinder = Pathfinder(houseScene);

    test('every waypoint in the 2-floor house is reachable from every other', () {
      for (final start in houseScene.waypoints) {
        for (final goal in houseScene.waypoints) {
          final path = pathfinder.findPath(start.id, goal.id);
          expect(
            path,
            isNotEmpty,
            reason: 'Expected route from ${start.id} to ${goal.id}',
          );
          expect(path.first.id, start.id);
          expect(path.last.id, goal.id);
        }
      }
    });

    test('every hotspot approach waypoint is valid and reachable from spawn', () {
      final spawnWp = pathfinder.nearestWaypoint(houseSpawnPoint)!;
      for (final hotspot in houseScene.hotspots) {
        final path = pathfinder.findPath(spawnWp.id, hotspot.approachWaypointId);
        expect(
          path,
          isNotEmpty,
          reason: 'Expected spawn to reach hotspot ${hotspot.label}',
        );
      }
    });

    test('routes from Kitchen to Omar Bedroom via stairwell and hallway only', () {
      final path = pathfinder.findPath(wpKitchenCounter, wpOmarBed);
      final roomsVisited = path.map((wp) => wp.roomId).toSet();

      expect(roomsVisited, contains(RoomId.livingRoom));
      expect(roomsVisited, contains(RoomId.stairwell));
      expect(roomsVisited, contains(RoomId.upperHallway));
      expect(roomsVisited, contains(RoomId.omarBedroom));
      expect(roomsVisited, isNot(contains(RoomId.saraBedroom)));
      expect(roomsVisited, isNot(contains(RoomId.aliBedroom)));
    });

    test('resolveFloorRoute resolves multi-floor diagonal stair segment', () {
      final omarDesk = houseScene.hotspotById(HotspotId.omarDesk);
      final route = pathfinder.resolveHotspotRoute(houseSpawnPoint, omarDesk);

      expect(route.targetHotspot?.id, HotspotId.omarDesk);
      expect(
        route.destination,
        houseScene.waypointById(wpOmarDesk).position,
      );
      expect(route.points, contains(houseScene.waypointById(wpStairBottom).position));
      expect(route.points, contains(houseScene.waypointById(wpHallStairTop).position));
    });

    test('resolves floor click to room baseline and rejects outside clicks', () {
      final inside = pathfinder.resolveWalkTarget(const WorldPoint(684, 500));
      expect(inside, const WorldPoint(684, groundFloorY));
      expect(pathfinder.resolveWalkTarget(const WorldPoint(10, 10)), isNull);
    });
  });
}
