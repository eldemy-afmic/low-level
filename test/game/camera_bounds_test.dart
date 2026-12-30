import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/game/camera/camera_bounds.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CameraBounds', () {
    test('fits entire world inside landscape viewport on resize', () {
      final bounds = CameraBounds(worldWidth: 1280, worldHeight: 720);
      bounds.resize(1280, 720);

      expect(bounds.fitScale, closeTo(0.94, 1e-6));
      expect(bounds.zoom, closeTo(bounds.fitScale, 1e-6));
      expect(bounds.center, const WorldPoint(640, 360));
    });

    test('clamps zoom strictly between fitScale and maxZoom', () {
      final bounds = CameraBounds(worldWidth: 1280, worldHeight: 720);
      bounds.resize(1280, 720);

      bounds.zoomByFactor(0.1);
      expect(bounds.zoom, closeTo(bounds.minZoom, 1e-6));

      bounds.zoomByFactor(20.0);
      expect(bounds.zoom, closeTo(bounds.maxZoom, 1e-6));
    });

    test('keeps house centered when zooming out back to fit', () {
      final bounds = CameraBounds(worldWidth: 1280, worldHeight: 720);
      bounds.resize(1280, 720);

      bounds.zoomByFactor(2.0, focalWorld: const WorldPoint(1100, 600));
      expect(bounds.zoom, greaterThan(bounds.fitScale));

      bounds.resetToFit();
      expect(bounds.zoom, closeTo(bounds.fitScale, 1e-6));
      expect(bounds.center, const WorldPoint(640, 360));
    });

    test('clamps pan offset within world edges when zoomed in', () {
      final bounds = CameraBounds(worldWidth: 1280, worldHeight: 720);
      bounds.resize(1280, 720);
      bounds.zoomByFactor(2.0);

      bounds.panByWorldDelta(5000, 5000);
      final visibleHalfW = (bounds.viewportWidth / bounds.zoom) / 2;
      final visibleHalfH = (bounds.viewportHeight / bounds.zoom) / 2;
      expect(bounds.center.x, closeTo(1280 - visibleHalfW, 1e-4));
      expect(bounds.center.y, closeTo(720 - visibleHalfH, 1e-4));
    });

    test('resize preserves relative zoom and keeps fit ratio when at fit', () {
      final bounds = CameraBounds(worldWidth: 1280, worldHeight: 720);
      bounds.resize(1280, 720);
      bounds.resize(640, 360);

      expect(bounds.zoom, closeTo(bounds.fitScale, 1e-6));
      expect(bounds.fitScale, closeTo(0.47, 1e-6));
      expect(bounds.center, const WorldPoint(640, 360));
    });
  });
}

