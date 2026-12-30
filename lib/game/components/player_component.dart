import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';
import '../navigation/walk_controller.dart';

/// Placeholder colored-rectangle character (replaced by Rive rigs in Phase 7).
class PlayerComponent extends PositionComponent {
  PlayerComponent({
    required WorldPoint initialPosition,
    this.label = 'عمر',
    this.bodyColor = const Color(0xFF2F80ED),
    this.onArrived,
  }) : _walkController = WalkController(initialPosition: initialPosition),
       super(
         position: Vector2(initialPosition.x, initialPosition.y),
         size: Vector2(38, 76),
         anchor: Anchor.bottomCenter,
         priority: 5,
       );

  final String label;
  final Color bodyColor;
  final VoidCallback? onArrived;
  final WalkController _walkController;

  late final Paint _shadowPaint;
  late final Paint _bodyPaint;
  late final Paint _outlinePaint;
  late final Paint _eyePaint;
  late final TextPaint _labelPaint;

  WorldPoint get worldPosition => _walkController.position;
  bool get isWalking => _walkController.isWalking;

  @override
  Future<void> onLoad() async {
    _shadowPaint = Paint()..color = const Color(0x33000000);
    _bodyPaint = Paint()..color = bodyColor;
    _outlinePaint = Paint()
      ..color = const Color(0xFF1B3A66)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    _eyePaint = Paint()..color = const Color(0xFFFFFFFF);
    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  void walkTo(WorldPoint target) {
    _walkController.walkTo(target);
  }

  void followPath(List<WorldPoint> points) {
    _walkController.followPath(points);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final arrived = _walkController.update(dt);
    final current = _walkController.position;
    position.setValues(current.x, current.y);
    if (arrived) {
      onArrived?.call();
    }
  }

  @override
  void render(Canvas canvas) {
    // Contact shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y),
        width: size.x * 0.92,
        height: 9,
      ),
      _shadowPaint,
    );

    // Body rectangle
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y - 2),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, _bodyPaint);
    canvas.drawRRect(bodyRect, _outlinePaint);

    // Facing indicator eye dot
    final eyeX = _walkController.facing >= 0 ? size.x * 0.68 : size.x * 0.32;
    canvas.drawCircle(Offset(eyeX, 17), 3.8, _eyePaint);

    // Arabic name centered on the placeholder body
    _labelPaint.render(
      canvas,
      label,
      Vector2(size.x / 2, size.y * 0.58),
      anchor: Anchor.center,
    );
  }
}
