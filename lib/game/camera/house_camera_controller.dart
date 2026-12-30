import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../core/world.dart';
import 'camera_bounds.dart';

/// Connects pure Dart [CameraBounds] to Flame's [CameraComponent].
class HouseCameraController {
  HouseCameraController({
    required this.camera,
    required double worldWidth,
    required double worldHeight,
    required this.zoomPercentNotifier,
    this.onCameraChanged,
    double topInset = 92,
    double bottomInset = 24,
  }) : bounds = CameraBounds(
         worldWidth: worldWidth,
         worldHeight: worldHeight,
         topInset: topInset,
         bottomInset: bottomInset,
       );

  final CameraComponent camera;
  final CameraBounds bounds;

  /// Emits zoom percentage relative to the fit-whole-world baseline (`100` = fit).
  final ValueNotifier<int> zoomPercentNotifier;

  /// Called whenever camera position or zoom updates (keeps cloud popup pinned).
  final VoidCallback? onCameraChanged;

  void onViewportResize(double width, double height) {
    bounds.resize(width, height);
    _syncCamera();
  }

  /// Handles desktop mouse-wheel zoom (`scrollDeltaY < 0` zooms in).
  void onScroll({
    required double scrollDeltaY,
    required Vector2 viewportPosition,
  }) {
    if (scrollDeltaY == 0) return;

    final focal = camera.globalToLocal(viewportPosition);
    final zoomFactor = scrollDeltaY < 0 ? 1.12 : 1 / 1.12;
    bounds.zoomByFactor(
      zoomFactor,
      focalWorld: WorldPoint(focal.x, focal.y),
    );
    _syncCamera();
  }

  /// Pans the camera using a screen/canvas drag delta when zoomed in.
  void panByScreenDelta(Vector2 screenDelta) {
    if (bounds.zoom <= bounds.minZoom + 1e-6) return;
    bounds.panByWorldDelta(
      -screenDelta.x / bounds.zoom,
      -screenDelta.y / bounds.zoom,
    );
    _syncCamera();
  }

  void resetToFit() {
    bounds.resetToFit();
    _syncCamera();
  }

  Vector2 worldToScreen(WorldPoint worldPoint) {
    return camera.localToGlobal(Vector2(worldPoint.x, worldPoint.y));
  }

  void _syncCamera() {
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.zoom = bounds.zoom;
    camera.viewfinder.position = Vector2(bounds.center.x, bounds.center.y);

    final nextPercent = (bounds.zoomRatio * 100).round();
    if (zoomPercentNotifier.value != nextPercent) {
      zoomPercentNotifier.value = nextPercent;
    }
    onCameraChanged?.call();
  }
}
