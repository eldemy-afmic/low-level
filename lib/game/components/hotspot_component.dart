import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';

/// Interactive 2D cartoon prop rendered with matching `#2B2622` thick outlines
/// and cel-shaded highlights (replaces plain colored rectangles).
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

  static const Color _inkColor = Color(0xFF2B2622);

  late final Paint _outlinePaint;
  late final Paint _selectedGlowPaint;
  late final TextPaint _labelPaint;

  @override
  Future<void> onLoad() async {
    _outlinePaint = Paint()
      ..color = _inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    _selectedGlowPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w800,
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
    // Ground contact shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y),
        width: size.x * 0.96,
        height: 8,
      ),
      Paint()..color = const Color(0x28000000),
    );

    if (isSelected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-3, -3, size.x + 6, size.y + 6),
          const Radius.circular(10),
        ),
        _selectedGlowPaint,
      );
    }

    switch (hotspot.id) {
      case HotspotId.omarBed:
      case HotspotId.saraBed:
      case HotspotId.aliBed:
        _drawBed(canvas, Color(hotspot.colorHex));
      case HotspotId.omarDesk:
        _drawDesk(canvas);
      case HotspotId.saraVanity:
        _drawVanity(canvas);
      case HotspotId.aliStash:
        _drawStashChest(canvas);
      case HotspotId.kitchenFridge:
        _drawFridge(canvas);
      case HotspotId.kitchenSnackCounter:
        _drawSnackCounter(canvas);
      case HotspotId.livingDiningTable:
        _drawDiningTable(canvas);
      case HotspotId.livingFrontDoor:
        _drawFrontDoor(canvas);
    }

    // Subtle crisp Arabic prop label pill shown neatly on bottom center.
    final metrics = _labelPaint.getLineMetrics(hotspot.label);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 10),
        width: metrics.width + 12,
        height: 16,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(pillRect, Paint()..color = const Color(0xAA1F1B18));
    _labelPaint.render(
      canvas,
      hotspot.label,
      Vector2(size.x / 2, size.y - 10),
      anchor: Anchor.center,
    );
  }

  void _drawBed(Canvas canvas, Color blanketColor) {
    final w = size.x, h = size.y;
    // Wooden headboard & footboard
    final headboard = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, 14, h),
      const Radius.circular(5),
    );
    canvas.drawRRect(headboard, Paint()..color = const Color(0xFF7B5432));
    canvas.drawRRect(headboard, _outlinePaint);

    // Bed frame base
    canvas.drawRect(
      Rect.fromLTWH(10, h - 18, w - 12, 16),
      Paint()..color = const Color(0xFF8C6239),
    );
    canvas.drawRect(Rect.fromLTWH(10, h - 18, w - 12, 16), _outlinePaint);

    // Soft white mattress
    final mattress = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, h - 30, w - 12, 16),
      const Radius.circular(5),
    );
    canvas.drawRRect(mattress, Paint()..color = const Color(0xFFFFFBF2));
    canvas.drawRRect(mattress, _outlinePaint);

    // Cozy pillow
    final pillow = RRect.fromRectAndRadius(
      Rect.fromLTWH(14, h - 42, 26, 16),
      const Radius.circular(7),
    );
    canvas.drawRRect(pillow, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRRect(pillow, _outlinePaint);

    // Colored blanket folded over mattress
    final blanket = RRect.fromRectAndRadius(
      Rect.fromLTWH(34, h - 32, w - 34, 20),
      const Radius.circular(6),
    );
    canvas.drawRRect(blanket, Paint()..color = blanketColor);
    canvas.drawRRect(blanket, _outlinePaint);
  }

  void _drawDesk(Canvas canvas) {
    final w = size.x, h = size.y;
    // Wooden legs
    final woodDark = Paint()..color = const Color(0xFF6B482B);
    canvas.drawRect(Rect.fromLTWH(6, h - 32, 10, 32), woodDark);
    canvas.drawRect(Rect.fromLTWH(w - 16, h - 32, 10, 32), woodDark);
    // Drawer box
    final drawer = Rect.fromLTWH(w - 38, h - 34, 30, 18);
    canvas.drawRect(drawer, Paint()..color = const Color(0xFF8C6239));
    canvas.drawRect(drawer, _outlinePaint);
    canvas.drawCircle(
      Offset(drawer.center.dx, drawer.center.dy),
      2.5,
      Paint()..color = const Color(0xFFFFCA28),
    );
    // Desk top
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h - 40, w, 10),
      const Radius.circular(3),
    );
    canvas.drawRRect(top, Paint()..color = const Color(0xFFA27246));
    canvas.drawRRect(top, _outlinePaint);
    // Notebook & laptop on desk
    final laptop = Path()
      ..moveTo(14, h - 40)
      ..lineTo(38, h - 40)
      ..lineTo(44, h - 56)
      ..lineTo(20, h - 56)
      ..close();
    canvas.drawPath(laptop, Paint()..color = const Color(0xFF455A64));
    canvas.drawPath(laptop, _outlinePaint);
    canvas.drawRect(
      Rect.fromLTWH(56, h - 46, 20, 6),
      Paint()..color = const Color(0xFFEF5350),
    );
  }

  void _drawVanity(Canvas canvas) {
    final w = size.x, h = size.y;
    // Glowing vanity mirror
    final mirrorFrame = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, 20), width: 44, height: 34),
      const Radius.circular(14),
    );
    canvas.drawRRect(mirrorFrame, Paint()..color = const Color(0xFFD6B48F));
    final glass = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, 20), width: 34, height: 24),
      const Radius.circular(10),
    );
    canvas.drawRRect(glass, Paint()..color = const Color(0xFFCDE9F9));
    canvas.drawRRect(mirrorFrame, _outlinePaint);
    // Legs + rose table
    canvas.drawRect(
      Rect.fromLTWH(8, h - 28, 8, 28),
      Paint()..color = const Color(0xFF8E5579),
    );
    canvas.drawRect(
      Rect.fromLTWH(w - 16, h - 28, 8, 28),
      Paint()..color = const Color(0xFF8E5579),
    );
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, h - 32, w - 4, 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(top, Paint()..color = const Color(0xFFC27CA7));
    canvas.drawRRect(top, _outlinePaint);
    // Tiny perfume bottle
    canvas.drawCircle(
      Offset(w - 22, h - 36),
      4.5,
      Paint()..color = const Color(0xFFFFCA28),
    );
  }

  void _drawStashChest(Canvas canvas) {
    final w = size.x, h = size.y;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 12, w - 8, h - 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF56606B));
    // Metal straps
    canvas.drawRect(
      Rect.fromLTWH(16, 12, 8, h - 12),
      Paint()..color = const Color(0xFF37404A),
    );
    canvas.drawRect(
      Rect.fromLTWH(w - 24, 12, 8, h - 12),
      Paint()..color = const Color(0xFF37404A),
    );
    // Lid seam
    canvas.drawLine(
      Offset(4, 24),
      Offset(w - 4, 24),
      _outlinePaint,
    );
    // Brass padlock
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, 26), width: 14, height: 14),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFCA28),
    );
    canvas.drawRRect(body, _outlinePaint);
  }

  void _drawFridge(Canvas canvas) {
    final w = size.x, h = size.y;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 0, w - 4, h),
      const Radius.circular(10),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFD0E4EE));
    // Subtle left gloss sheen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, 8, 8, h - 22),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0x66FFFFFF),
    );
    // Freezer divider
    canvas.drawLine(Offset(2, h * 0.36), Offset(w - 2, h * 0.36), _outlinePaint);
    // Chrome handles
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 14, h * 0.14, 5, 16),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF607D8B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 14, h * 0.44, 5, 24),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF607D8B),
    );
    // Tiny cute fridge magnet
    canvas.drawCircle(
      Offset(w * 0.35, h * 0.22),
      4,
      Paint()..color = const Color(0xFFEF5350),
    );
    canvas.drawRRect(body, _outlinePaint);
  }

  void _drawSnackCounter(Canvas canvas) {
    final w = size.x, h = size.y;
    // Wooden cabinets
    final base = Rect.fromLTWH(4, 16, w - 8, h - 16);
    canvas.drawRect(base, Paint()..color = const Color(0xFFBC9062));
    for (var i = 1; i < 3; i++) {
      final lx = 4 + (w - 8) * (i / 3);
      canvas.drawLine(Offset(lx, 16), Offset(lx, h), _outlinePaint..strokeWidth = 1.6);
    }
    canvas.drawRect(base, _outlinePaint);
    // Cream countertop overhang
    final counterTop = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 8, w, 12),
      const Radius.circular(4),
    );
    canvas.drawRRect(counterTop, Paint()..color = const Color(0xFFFFF8EC));
    canvas.drawRRect(counterTop, _outlinePaint);
    // Snack jar & kettle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(24, -6, 18, 16),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFFA726),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 50, -8, 22, 18),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF78909C),
    );
  }

  void _drawDiningTable(Canvas canvas) {
    final w = size.x, h = size.y;
    // Side chair backs behind table
    final chairPaint = Paint()..color = const Color(0xFF7B5432);
    for (final cx in [28.0, w - 50.0]) {
      final chair = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx, 0, 22, h - 8),
        const Radius.circular(4),
      );
      canvas.drawRRect(chair, chairPaint);
      canvas.drawRRect(chair, _outlinePaint..strokeWidth = 1.8);
    }
    // Table legs
    canvas.drawRect(Rect.fromLTWH(16, 22, 10, h - 22), chairPaint);
    canvas.drawRect(Rect.fromLTWH(w - 26, 22, 10, h - 22), chairPaint);
    // Tabletop
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 12, w, 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(top, Paint()..color = const Color(0xFFA87143));
    canvas.drawRRect(top, _outlinePaint);
    // Subtle cream table runner + ceramic bowl
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, 19), width: 64, height: 10),
      Paint()..color = const Color(0xFFFFF3E0),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, 10), width: 26, height: 10),
      Paint()..color = const Color(0xFFECEFF1),
    );
  }

  void _drawFrontDoor(Canvas canvas) {
    final w = size.x, h = size.y;
    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 0, w - 4, h),
      const Radius.circular(6),
    );
    canvas.drawRRect(outer, Paint()..color = const Color(0xFF6B482B));
    // Two classic recessed wood panels
    canvas.drawRect(
      Rect.fromLTWH(12, 12, w - 24, h * 0.34),
      Paint()..color = const Color(0xFF563820),
    );
    canvas.drawRect(
      Rect.fromLTWH(12, h * 0.52, w - 24, h * 0.34),
      Paint()..color = const Color(0xFF563820),
    );
    // Brass peephole & handle
    canvas.drawCircle(
      Offset(w / 2, 26),
      2.5,
      Paint()..color = const Color(0xFFFFD54F),
    );
    canvas.drawCircle(
      Offset(w - 14, h * 0.50),
      4.5,
      Paint()..color = const Color(0xFFFFCA28),
    );
    canvas.drawRRect(outer, _outlinePaint);
  }
}
