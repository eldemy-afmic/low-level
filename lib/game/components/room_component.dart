import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';

/// Placeholder side-view cutaway room rendered as labeled colored rectangles.
class RoomComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  RoomComponent({
    required this.room,
    required this.onRoomTap,
    required this.onRoomDrag,
    this.showWaypoints = const [],
    this.stairStart,
    this.stairEnd,
    this.hallwayDoorXs = const [],
    this.stairOpeningLeft,
    this.stairOpeningWidth = 0,
    this.drawLeftDoorway = false,
    this.drawRightDoorway = false,
  }) : super(
         position: Vector2(room.left, room.top),
         size: Vector2(room.width, room.height),
         priority: 0,
       );

  final RoomDefinition room;
  final void Function(WorldPoint worldPoint) onRoomTap;
  final void Function(Vector2 screenDelta) onRoomDrag;
  final List<Waypoint> showWaypoints;
  final WorldPoint? stairStart;
  final WorldPoint? stairEnd;
  final List<double> hallwayDoorXs;
  final double? stairOpeningLeft;
  final double stairOpeningWidth;
  final bool drawLeftDoorway;
  final bool drawRightDoorway;

  late final Paint _wallPaint;
  late final Paint _baseboardPaint;
  late final Paint _floorPaint;
  late final Paint _floorEdgePaint;
  late final Paint _framePaint;
  late final Paint _waypointPaint;
  late final Paint _doorPaint;
  late final Paint _doorFramePaint;
  late final Paint _stairStepPaint;
  late final Paint _railPaint;
  late final Paint _openingPaint;
  late final TextPaint _labelPaint;

  @override
  Future<void> onLoad() async {
    _wallPaint = Paint()..color = Color(room.wallColorHex);
    _baseboardPaint = Paint()..color = const Color(0xFFD2C0A4);
    _floorPaint = Paint()..color = Color(room.floorColorHex);
    _floorEdgePaint = Paint()..color = const Color(0xFF5D4023);
    _framePaint = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    _waypointPaint = Paint()
      ..color = const Color(0x66405B78)
      ..style = PaintingStyle.fill;
    _doorPaint = Paint()..color = const Color(0xFFB7A38A);
    _doorFramePaint = Paint()
      ..color = const Color(0xFF59422B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    _stairStepPaint = Paint()..color = const Color(0xFF6B4B2B);
    _railPaint = Paint()
      ..color = const Color(0xFF3E2B19)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    _openingPaint = Paint()..color = Color(room.wallColorHex);

    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: TextStyle(
        color: const Color(0xFF3E352C),
        fontSize: room.id == RoomId.upperHallway ? 14 : 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  void onTapUp(TapUpEvent event) {
    final worldX = position.x + event.localPosition.x;
    final worldY = position.y + event.localPosition.y;
    onRoomTap(WorldPoint(worldX, worldY));
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    onRoomDrag(event.canvasDelta);
  }

  @override
  void render(Canvas canvas) {
    final floorLocalY = room.floorY - room.top;

    // Back wall
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, floorLocalY),
      _wallPaint,
    );

    // Baseboard strip
    canvas.drawRect(
      Rect.fromLTWH(0, floorLocalY - 12, size.x, 12),
      _baseboardPaint,
    );

    // Floor slab
    canvas.drawRect(
      Rect.fromLTWH(0, floorLocalY, size.x, size.y - floorLocalY),
      _floorPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, floorLocalY, size.x, 3),
      _floorEdgePaint,
    );

    // Recessed doors along the upper hallway wall linking to each bedroom.
    for (final worldDoorX in hallwayDoorXs) {
      final localX = worldDoorX - room.left;
      final doorRect = Rect.fromLTWH(localX - 22, floorLocalY - 78, 44, 78);
      canvas.drawRect(doorRect, _doorPaint);
      canvas.drawRect(doorRect, _doorFramePaint);
      final arrowPath = Path()
        ..moveTo(localX, floorLocalY - 62)
        ..lineTo(localX - 6, floorLocalY - 52)
        ..lineTo(localX + 6, floorLocalY - 52)
        ..close();
      canvas.drawPath(arrowPath, _stairStepPaint);
    }

    // Doorway indicator inside each bedroom.
    if (room.ownerCharacterId != null) {
      final doorCenterX = size.x / 2;
      final doorRect = Rect.fromLTWH(
        doorCenterX - 22,
        floorLocalY - 82,
        44,
        82,
      );
      canvas.drawRect(doorRect, _doorPaint);
      canvas.drawRect(doorRect, _doorFramePaint);
      final arrowPath = Path()
        ..moveTo(doorCenterX, floorLocalY - 18)
        ..lineTo(doorCenterX - 6, floorLocalY - 28)
        ..lineTo(doorCenterX + 6, floorLocalY - 28)
        ..close();
      canvas.drawPath(arrowPath, _stairStepPaint);
    }

    // Open diagonal staircase drawn inside the stairwell bay.
    if (stairStart != null && stairEnd != null) {
      _renderStaircase(canvas, stairStart!, stairEnd!);
    }

    // Subtle floor waypoint dots.
    for (final wp in showWaypoints) {
      if (wp.roomId != room.id) continue;
      final localX = wp.position.x - room.left;
      final localY = wp.position.y - room.top;
      canvas.drawCircle(Offset(localX, localY + 10), 4, _waypointPaint);
    }

    // Room label anchored top-right for natural Arabic RTL reading.
    if (room.showLabel) {
      _labelPaint.render(
        canvas,
        room.label,
        Vector2(size.x - 16, 12),
        anchor: Anchor.topRight,
      );
    }

    // Cutaway outer shell frame.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      _framePaint,
    );

    // Cleanly open the hallway floor seam directly above the stairwell.
    if (stairOpeningLeft != null && stairOpeningWidth > 0) {
      final localLeft = stairOpeningLeft! - room.left;
      canvas.drawRect(
        Rect.fromLTWH(localLeft, floorLocalY + 3, stairOpeningWidth, size.y - floorLocalY + 2),
        const Color(0xFFDDD4C5).toPaint(),
      );
    }

    // Clean cutaway doorway openings between ground-floor rooms.
    if (drawLeftDoorway) {
      canvas.drawRect(
        Rect.fromLTWH(-4, floorLocalY - 102, 8, 90),
        _openingPaint,
      );
      canvas.drawLine(
        Offset(0, floorLocalY - 102),
        Offset(0, floorLocalY - 12),
        Paint()
          ..color = const Color(0x33000000)
          ..strokeWidth = 2,
      );
    }
    if (drawRightDoorway) {
      canvas.drawRect(
        Rect.fromLTWH(size.x - 4, floorLocalY - 102, 8, 90),
        _openingPaint,
      );
    }
  }

  void _renderStaircase(Canvas canvas, WorldPoint start, WorldPoint end) {
    final sx = start.x - room.left;
    final sy = start.y - room.top;
    final ex = end.x - room.left;
    final ey = end.y - room.top;

    // Stepped wooden treads along the diagonal path.
    const steps = 10;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = sx + (ex - sx) * t;
      final y = sy + (ey - sy) * t;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 28, height: 8),
        _stairStepPaint,
      );
    }

    // Diagonal stringer / handrail guiding the eye smoothly up to the hallway.
    canvas.drawLine(
      Offset(sx, sy),
      Offset(ex, ey),
      _stairStepPaint..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(sx - 6, sy - 42),
      Offset(ex - 6, ey - 42),
      _railPaint,
    );
  }
}

extension on Color {
  Paint toPaint() => Paint()..color = this;
}
