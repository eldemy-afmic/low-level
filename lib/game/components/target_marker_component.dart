import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';

/// Shows the active click/tap destination on the room floor while walking.
class TargetMarkerComponent extends PositionComponent {
  TargetMarkerComponent()
    : super(
        size: Vector2(28, 14),
        anchor: Anchor.center,
      );

  bool _visible = false;
  double _elapsed = 0;

  late final Paint _ringPaint;
  late final Paint _dotPaint;

  @override
  Future<void> onLoad() async {
    _ringPaint = Paint()
      ..color = const Color(0xFF2F80ED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    _dotPaint = Paint()..color = const Color(0xFF2F80ED);
  }

  void showAt(WorldPoint point) {
    position.setValues(point.x, point.y + 2);
    _visible = true;
    _elapsed = 0;
  }

  void hide() {
    _visible = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_visible) {
      _elapsed += dt;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!_visible) return;
    final pulse = 1.0 + 0.14 * math.sin(_elapsed * 7.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2),
        width: size.x * pulse,
        height: size.y * pulse,
      ),
      _ringPaint,
    );
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), 3, _dotPaint);
  }
}
