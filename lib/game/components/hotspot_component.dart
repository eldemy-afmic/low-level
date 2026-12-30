import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';

/// Interactive placeholder prop rectangle inside a room.
class HotspotComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  HotspotComponent({
    required this.hotspot,
    required this.onHotspotTap,
    required this.onDrag,
  }) : super(
         position: Vector2(hotspot.left, hotspot.top),
         size: Vector2(hotspot.width, hotspot.height),
         priority: 2,
       );

  final Hotspot hotspot;
  final void Function(Hotspot hotspot) onHotspotTap;
  final void Function(Vector2 screenDelta) onDrag;

  bool isSelected = false;

  late final Paint _fillPaint;
  late final Paint _borderPaint;
  late final Paint _selectedBorderPaint;
  late final TextPaint _labelPaint;

  @override
  Future<void> onLoad() async {
    _fillPaint = Paint()..color = Color(hotspot.colorHex);
    _borderPaint = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    _selectedBorderPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        shadows: [Shadow(color: Color(0x99000000), blurRadius: 2)],
      ),
    );
  }

  @override
  void onTapUp(TapUpEvent event) {
    onHotspotTap(hotspot);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    onDrag(event.canvasDelta);
  }

  @override
  void render(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, _fillPaint);
    canvas.drawRRect(
      rect,
      isSelected ? _selectedBorderPaint : _borderPaint,
    );

    _labelPaint.render(
      canvas,
      hotspot.label,
      Vector2(size.x / 2, size.y / 2),
      anchor: Anchor.center,
    );
  }
}
