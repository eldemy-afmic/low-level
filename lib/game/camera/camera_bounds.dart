/// Pure Dart camera framing, zoom clamping, top HUD inset and pan clamping math.
///
/// Shared between desktop mouse-wheel zoom and (later) Android pinch-to-zoom.
library;

import '../../core/world.dart';

/// Tracks viewport fit scale, clamped zoom bounds and world-bounded camera center.
class CameraBounds {
  CameraBounds({
    required this.worldWidth,
    required this.worldHeight,
    this.maxZoomMultiplier = 2.5,
    this.fitPadding = 0.94,
    this.topInset = 0,
    this.bottomInset = 0,
  }) : _viewportWidth = worldWidth,
       _viewportHeight = worldHeight,
       _fitScale = 1,
       _zoom = 1,
       _center = WorldPoint(worldWidth / 2, worldHeight / 2);

  final double worldWidth;
  final double worldHeight;
  final double maxZoomMultiplier;
  final double fitPadding;
  final double topInset;
  final double bottomInset;

  double _viewportWidth;
  double _viewportHeight;
  double _fitScale;
  double _zoom;
  WorldPoint _center;

  double get viewportWidth => _viewportWidth;
  double get viewportHeight => _viewportHeight;
  double get fitScale => _fitScale;
  double get minZoom => _fitScale;
  double get maxZoom => _fitScale * maxZoomMultiplier;
  double get zoom => _zoom;
  WorldPoint get center => _center;

  /// Ratio relative to the default fit-whole-world zoom (`1.0` = 100% fit).
  double get zoomRatio => _fitScale > 0 ? _zoom / _fitScale : 1;

  /// Camera center shifted slightly upward in world space when [topInset] is set
  /// so the visible house stays centered below the top HUD overlay.
  WorldPoint get fittedWorldCenter {
    final insetOffsetScreenY = (bottomInset - topInset) / 2;
    return WorldPoint(
      worldWidth / 2,
      (worldHeight / 2) + (insetOffsetScreenY / _fitScale),
    );
  }

  /// Updates fit scale for a new viewport size while preserving relative zoom.
  void resize(double viewportWidth, double viewportHeight) {
    if (viewportWidth <= 0 || viewportHeight <= 0) return;

    final previousRatio = zoomRatio;
    final wasAtFit = (previousRatio - 1).abs() < 0.01;

    _viewportWidth = viewportWidth;
    _viewportHeight = viewportHeight;

    final usableHeight = (viewportHeight - topInset - bottomInset).clamp(
      viewportHeight * 0.4,
      viewportHeight,
    );

    final scaleX = (viewportWidth * fitPadding) / worldWidth;
    final scaleY = (usableHeight * fitPadding) / worldHeight;
    _fitScale = scaleX < scaleY ? scaleX : scaleY;

    if (wasAtFit) {
      _zoom = _fitScale;
      _center = fittedWorldCenter;
    } else {
      _zoom = clampZoom(_fitScale * previousRatio);
      _center = clampCenter(_center);
    }
  }

  /// Resets zoom and center so the entire world fits cleanly in the viewport.
  void resetToFit() {
    _zoom = _fitScale;
    _center = fittedWorldCenter;
  }

  /// Applies a multiplicative zoom change, optionally anchored at [focalWorld]
  /// so the world point under the cursor stays stationary when zoomed in.
  void zoomByFactor(double factor, {WorldPoint? focalWorld}) {
    if (factor <= 0) return;

    final oldZoom = _zoom;
    final nextZoom = clampZoom(oldZoom * factor);
    if ((nextZoom - oldZoom).abs() < 1e-6) return;

    if (focalWorld != null && nextZoom > _fitScale + 1e-6) {
      final ratio = oldZoom / nextZoom;
      final shiftedX = focalWorld.x + (_center.x - focalWorld.x) * ratio;
      final shiftedY = focalWorld.y + (_center.y - focalWorld.y) * ratio;
      _zoom = nextZoom;
      _center = clampCenter(WorldPoint(shiftedX, shiftedY));
    } else {
      _zoom = nextZoom;
      _center = clampCenter(_center);
    }
  }

  /// Shifts the camera center by a world-space delta, clamped to world bounds.
  void panByWorldDelta(double deltaX, double deltaY) {
    _center = clampCenter(WorldPoint(_center.x + deltaX, _center.y + deltaY));
  }

  double clampZoom(double value) {
    return value.clamp(minZoom, maxZoom).toDouble();
  }

  /// Keeps the camera center from drifting past the world edges.
  /// When the scaled world fits along an axis, that axis stays centered.
  WorldPoint clampCenter(WorldPoint desired) {
    final visibleHalfW = (_viewportWidth / _zoom) / 2;
    final visibleHalfH = (_viewportHeight / _zoom) / 2;

    final double clampedX;
    if (visibleHalfW * 2 >= worldWidth) {
      clampedX = worldWidth / 2;
    } else {
      clampedX = desired.x
          .clamp(visibleHalfW, worldWidth - visibleHalfW)
          .toDouble();
    }

    final double clampedY;
    if (visibleHalfH * 2 >= worldHeight) {
      clampedY = fittedWorldCenter.y;
    } else {
      clampedY = desired.y
          .clamp(visibleHalfH, worldHeight - visibleHalfH)
          .toDouble();
    }

    return WorldPoint(clampedX, clampedY);
  }
}
