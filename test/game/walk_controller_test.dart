import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/game/navigation/walk_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WalkController', () {
    test('moves smoothly toward target and snaps cleanly on arrival', () {
      final controller = WalkController(
        initialPosition: const WorldPoint(100, 586),
        speedUnitsPerSecond: 200,
      );

      controller.walkTo(const WorldPoint(400, 586));
      expect(controller.isWalking, isTrue);
      expect(controller.facing, 1);

      expect(controller.update(0.5), isFalse);
      expect(controller.position.x, closeTo(200, 1e-6));

      expect(controller.update(1.5), isTrue);
      expect(controller.position, const WorldPoint(400, 586));
      expect(controller.isWalking, isFalse);
    });

    test('follows multi-segment route including diagonal stair climb', () {
      final controller = WalkController(
        initialPosition: const WorldPoint(900, 586),
        speedUnitsPerSecond: 300,
      );

      controller.followPath(const [
        WorldPoint(1050, 586), // horizontal to stair bottom
        WorldPoint(1166, 374), // diagonal stair climb
        WorldPoint(640, 374), // horizontal left along hallway
      ]);

      // Mid-climb should have Y strictly between ground and hallway floors.
      expect(controller.update(0.8), isFalse);
      expect(controller.position.y, lessThan(586));
      expect(controller.position.y, greaterThan(374));

      // Keep advancing until final arrival.
      var arrivedCount = 0;
      for (var i = 0; i < 40; i++) {
        if (controller.update(0.1)) arrivedCount++;
      }

      expect(arrivedCount, 1);
      expect(controller.position, const WorldPoint(640, 374));
      expect(controller.facing, -1);
      expect(controller.isWalking, isFalse);
    });

    test('updates facing left when walking toward smaller X', () {
      final controller = WalkController(
        initialPosition: const WorldPoint(500, 586),
        speedUnitsPerSecond: 200,
      );

      controller.walkTo(const WorldPoint(200, 586));
      expect(controller.facing, -1);
    });

    test('teleportTo clears queued path and updates position permanently', () {
      final controller = WalkController(
        initialPosition: const WorldPoint(253, 374),
        speedUnitsPerSecond: 200,
      );
      controller.walkTo(const WorldPoint(640, 374));
      controller.teleportTo(const WorldPoint(895, 586));

      expect(controller.isWalking, isFalse);
      expect(controller.position, const WorldPoint(895, 586));
      expect(controller.update(1.0), isFalse);
      expect(controller.position, const WorldPoint(895, 586));
    });
  });
}
