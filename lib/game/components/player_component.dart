import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';
import '../navigation/walk_controller.dart';

/// Placeholder colored-rectangle character (replaced by Rive rigs in Phase 7).
///
/// NPC instances accept taps (to walk over and pop open the social cloud) and
/// pass drags through to camera panning.
class PlayerComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  PlayerComponent({
    required this.characterId,
    required WorldPoint initialPosition,
    required this.label,
    required this.bodyColor,
    this.isNpc = false,
    this.onArrived,
    this.onCharacterTap,
    this.onDrag,
  }) : _walkController = WalkController(
         initialPosition: initialPosition,
         speedUnitsPerSecond: isNpc ? 175 : 260,
       ),
       super(
         position: Vector2(initialPosition.x, initialPosition.y),
         size: Vector2(38, 76),
         anchor: Anchor.bottomCenter,
         priority: isNpc ? 4 : 5,
       );

  final CharacterId characterId;
  final String label;
  final Color bodyColor;
  final bool isNpc;
  final VoidCallback? onArrived;
  final void Function(CharacterId id)? onCharacterTap;
  final void Function(Vector2 screenDelta)? onDrag;
  final WalkController _walkController;

  bool isHiddenOutside = false;
  bool isSelected = false;

  late final Paint _shadowPaint;
  late final Paint _bodyPaint;
  late final Paint _outlinePaint;
  late final Paint _selectedOutlinePaint;
  late final Paint _eyePaint;
  late final TextPaint _labelPaint;

  WorldPoint get worldPosition => _walkController.position;
  bool get isWalking => _walkController.isWalking;

  @override
  Future<void> onLoad() async {
    _shadowPaint = Paint()..color = const Color(0x33000000);
    _bodyPaint = Paint()..color = bodyColor;
    _outlinePaint = Paint()
      ..color = const Color(0xFF1B2430)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    _selectedOutlinePaint = Paint()
      ..color = const Color(0xFF42A5F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    _eyePaint = Paint()..color = const Color(0xFFFFFFFF);
    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: TextStyle(
        color: const Color(0xFFFFFFFF),
        fontSize: label.length > 4 ? 9 : 11,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    if (!isNpc || isHiddenOutside) return false;
    return super.containsLocalPoint(point);
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (isNpc && !isHiddenOutside) {
      onCharacterTap?.call(characterId);
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    onDrag?.call(event.canvasDelta);
  }

  void walkTo(WorldPoint target) {
    _walkController.walkTo(target);
  }

  void followPath(List<WorldPoint> points) {
    _walkController.followPath(points);
  }

  /// Instantly syncs both rendered position and underlying walk controller.
  void teleportTo(WorldPoint point) {
    _walkController.teleportTo(point);
    position.setValues(point.x, point.y);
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
    if (isHiddenOutside) return;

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
    canvas.drawRRect(
      bodyRect,
      isSelected ? _selectedOutlinePaint : _outlinePaint,
    );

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
