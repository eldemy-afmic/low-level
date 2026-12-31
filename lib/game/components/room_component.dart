import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/world.dart';

/// Optional decoded room background images (currently `abu_ali_bedroom.jpg`).
class RoomAssets {
  RoomAssets._();

  static RoomAssets? _instance;
  static Future<RoomAssets>? _loadingFuture;
  static RoomAssets? get instance => _instance;

  ui.Image? abuAliBedroom;

  static Future<RoomAssets> ensureLoaded() {
    if (_instance != null) return Future.value(_instance!);
    return _loadingFuture ??= _load();
  }

  static Future<RoomAssets> _load() async {
    final assets = RoomAssets._();
    try {
      final data = await rootBundle.load(
        'assets/images/rooms/abu_ali_bedroom.jpg',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      assets.abuAliBedroom = frame.image;
    } catch (_) {
      // Fallback gracefully to vector cartoon room painting if unavailable.
    }
    _instance = assets;
    return assets;
  }
}

/// Side-view cutaway room rendered with generated cartoon art (where available)
/// and crisp matching 2D vector cartoon interiors (`#2B2622` outlines).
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

  static const Color _inkColor = Color(0xFF2B2622);

  late final Paint _wallPaint;
  late final Paint _baseboardPaint;
  late final Paint _floorPaint;
  late final Paint _floorEdgePaint;
  late final Paint _framePaint;
  late final Paint _waypointPaint;
  late final Paint _doorPaint;
  late final Paint _doorPanelPaint;
  late final Paint _doorFramePaint;
  late final Paint _brassPaint;
  late final Paint _stairStepPaint;
  late final Paint _railPaint;
  late final Paint _openingPaint;
  late final Paint _outlinePaint;
  late final TextPaint _labelPaint;

  @override
  Future<void> onLoad() async {
    _wallPaint = Paint()..color = Color(room.wallColorHex);
    _baseboardPaint = Paint()..color = const Color(0xFFE6D9C3);
    _floorPaint = Paint()..color = Color(room.floorColorHex);
    _floorEdgePaint = Paint()..color = const Color(0xFF5D4023);
    _framePaint = Paint()
      ..color = _inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    _outlinePaint = Paint()
      ..color = _inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    _waypointPaint = Paint()
      ..color = const Color(0x443B5570)
      ..style = PaintingStyle.fill;
    _doorPaint = Paint()..color = const Color(0xFFA97B50);
    _doorPanelPaint = Paint()..color = const Color(0xFF8C6239);
    _doorFramePaint = Paint()
      ..color = _inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    _brassPaint = Paint()..color = const Color(0xFFFFCA28);
    _stairStepPaint = Paint()..color = const Color(0xFF7B5432);
    _railPaint = Paint()
      ..color = const Color(0xFF3E2B19)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    _openingPaint = Paint()..color = Color(room.wallColorHex);

    _labelPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: TextStyle(
        color: const Color(0xFF2B2622),
        fontSize: room.id == RoomId.upperHallway ? 12 : 14,
        fontWeight: FontWeight.w800,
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

    // Use generated cartoon background art for Abu Ali's Bedroom when loaded.
    final roomBg = room.id == RoomId.omarBedroom
        ? RoomAssets.instance?.abuAliBedroom
        : null;

    if (roomBg != null) {
      final src = Rect.fromLTWH(
        0,
        0,
        roomBg.width.toDouble(),
        roomBg.height.toDouble(),
      );
      canvas.drawImageRect(
        roomBg,
        src,
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      _renderVectorRoomBackground(canvas, floorLocalY);
    }

    // Recessed wooden doors along the upper hallway wall.
    for (final worldDoorX in hallwayDoorXs) {
      final localX = worldDoorX - room.left;
      _drawInteriorDoor(canvas, localX, floorLocalY, height: 78, arrowUp: true);
    }

    // Bedroom interior door leading down to the hallway.
    if (room.ownerCharacterId != null) {
      _drawInteriorDoor(
        canvas,
        size.x / 2,
        floorLocalY,
        height: 82,
        arrowUp: false,
      );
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
      canvas.drawCircle(Offset(localX, localY + 11), 3.2, _waypointPaint);
    }

    // Crisp RTL room name badge anchored top-right.
    if (room.showLabel) {
      _renderLabelBadge(canvas, room.label);
    }

    // Cutaway outer shell frame.
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _framePaint);

    // Seamless stair opening in the upper hallway floor slab.
    if (stairOpeningLeft != null && stairOpeningWidth > 0) {
      final localLeft = stairOpeningLeft! - room.left;
      canvas.drawRect(
        Rect.fromLTWH(
          localLeft,
          floorLocalY + 3,
          stairOpeningWidth,
          size.y - floorLocalY + 2,
        ),
        Paint()..color = const Color(0xFFDDD4C5),
      );
    }

    // Clean cutaway doorway openings between ground-floor rooms.
    if (drawLeftDoorway) {
      canvas.drawRect(
        Rect.fromLTWH(-4, floorLocalY - 102, 8, 90),
        _openingPaint,
      );
    }
    if (drawRightDoorway) {
      canvas.drawRect(
        Rect.fromLTWH(size.x - 4, floorLocalY - 102, 8, 90),
        _openingPaint,
      );
    }
  }

  void _renderVectorRoomBackground(Canvas canvas, double floorLocalY) {
    // Base wall
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, floorLocalY), _wallPaint);

    // Subtle warm ceiling crown strip
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, 7),
      Paint()..color = const Color(0x18000000),
    );

    // Room-specific cartoon decor matching Abu Ali's Bedroom art style!
    switch (room.id) {
      case RoomId.saraBedroom:
        _drawWindow(canvas, 34, 34, 86, 68, const Color(0xFFD67896));
        _drawFairyLights(canvas, floorLocalY);
        _drawFramedArt(canvas, size.x - 102, 42, 40, 48, const Color(0xFFE598B0));
        _drawFramedArt(canvas, size.x - 152, 48, 34, 40, const Color(0xFFA5D6A7));
      case RoomId.aliBedroom:
        _drawWindow(canvas, 32, 34, 86, 68, const Color(0xFF7B5B3E), blinds: true);
        _drawFramedArt(canvas, size.x - 108, 40, 46, 54, const Color(0xFF66BB6A));
        _drawWallShelf(canvas, size.x - 188, 72, 62, hasPlant: true);
      case RoomId.upperHallway:
        // Subtle wainscot paneling along hallway
        canvas.drawRect(
          Rect.fromLTWH(0, floorLocalY - 40, size.x, 40),
          Paint()..color = const Color(0xFFD9CDB8),
        );
        canvas.drawLine(
          Offset(0, floorLocalY - 40),
          Offset(size.x, floorLocalY - 40),
          Paint()
            ..color = const Color(0xFF8C7A65)
            ..strokeWidth = 2,
        );
        _drawFramedArt(canvas, 86, 20, 42, 34, const Color(0xFF90CAF9));
        _drawFramedArt(canvas, 396, 20, 42, 34, const Color(0xFFFFCC80));
        _drawFramedArt(canvas, 770, 20, 42, 34, const Color(0xFFA5D6A7));
        _drawWallSconce(canvas, 326, 46);
        _drawWallSconce(canvas, 708, 46);
      case RoomId.kitchen:
        // Pastel-teal & cream tiled backsplash strip
        _drawKitchenBacksplash(canvas, floorLocalY - 82, 70);
        _drawWindow(canvas, 178, 28, 86, 62, const Color(0xFF70A99B));
        _drawWallShelf(canvas, 286, 70, 96, hasMugs: true);
      case RoomId.livingRoom:
        // Elegant wainscoting + warm Egyptian decor
        canvas.drawRect(
          Rect.fromLTWH(0, floorLocalY - 52, size.x, 52),
          Paint()..color = const Color(0xFFE7D7BE),
        );
        canvas.drawLine(
          Offset(0, floorLocalY - 52),
          Offset(size.x, floorLocalY - 52),
          Paint()
            ..color = const Color(0xFF9C8463)
            ..strokeWidth = 2,
        );
        _drawWindow(canvas, 54, 34, 114, 78, const Color(0xFFC47A53));
        _drawFramedArt(canvas, 232, 38, 66, 54, const Color(0xFFD9A441));
        _drawWallSconce(canvas, 342, 62);
        _drawPottedPlant(canvas, 392, floorLocalY);
      case RoomId.stairwell:
        canvas.drawRect(
          Rect.fromLTWH(0, floorLocalY - 52, size.x, 52),
          Paint()..color = const Color(0xFFCFC4B2),
        );
      case RoomId.omarBedroom:
        // Fallback when image isn't decoded (headless tests).
        _drawWindow(canvas, 34, 34, 86, 68, const Color(0xFF4F6F94));
        _drawFramedArt(canvas, size.x - 102, 42, 42, 50, const Color(0xFFE0A458));
    }

    // Baseboard strip
    canvas.drawRect(
      Rect.fromLTWH(0, floorLocalY - 12, size.x, 12),
      _baseboardPaint,
    );
    canvas.drawLine(
      Offset(0, floorLocalY - 12),
      Offset(size.x, floorLocalY - 12),
      Paint()
        ..color = const Color(0xFF6B5B4B)
        ..strokeWidth = 1.5,
    );

    // Floor slab (wood planks or kitchen tiles!)
    final floorHeight = size.y - floorLocalY;
    canvas.drawRect(Rect.fromLTWH(0, floorLocalY, size.x, floorHeight), _floorPaint);

    if (room.id == RoomId.kitchen) {
      final tileLine = Paint()
        ..color = const Color(0x336B5842)
        ..strokeWidth = 1.2;
      for (var tx = 0.0; tx < size.x; tx += 36) {
        canvas.drawLine(Offset(tx, floorLocalY), Offset(tx, size.y), tileLine);
      }
    } else {
      final plankLine = Paint()
        ..color = const Color(0x33402A14)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(0, floorLocalY + floorHeight * 0.5),
        Offset(size.x, floorLocalY + floorHeight * 0.5),
        plankLine,
      );
      for (var px = 38.0; px < size.x; px += 68) {
        canvas.drawLine(
          Offset(px, floorLocalY),
          Offset(px, floorLocalY + floorHeight * 0.5),
          plankLine,
        );
      }
      for (var px = 12.0; px < size.x; px += 68) {
        canvas.drawLine(
          Offset(px, floorLocalY + floorHeight * 0.5),
          Offset(px, size.y),
          plankLine,
        );
      }
    }

    // Living room carpet runner accent strip along floor
    if (room.id == RoomId.livingRoom) {
      canvas.drawRect(
        Rect.fromLTWH(76, floorLocalY + 3, 270, 8),
        Paint()..color = const Color(0xFF9E3A3A),
      );
      canvas.drawRect(
        Rect.fromLTWH(86, floorLocalY + 5, 250, 4),
        Paint()..color = const Color(0xFFE3B857),
      );
    }

    canvas.drawRect(Rect.fromLTWH(0, floorLocalY, size.x, 3), _floorEdgePaint);
  }

  void _drawInteriorDoor(
    Canvas canvas,
    double centerX,
    double floorLocalY, {
    required double height,
    required bool arrowUp,
  }) {
    final doorRect = Rect.fromLTWH(centerX - 22, floorLocalY - height, 44, height);
    canvas.drawRect(doorRect, _doorPaint);
    // Upper & lower recessed wooden panels
    canvas.drawRect(
      Rect.fromLTWH(centerX - 15, floorLocalY - height + 9, 30, height * 0.34),
      _doorPanelPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(centerX - 15, floorLocalY - height * 0.44, 30, height * 0.32),
      _doorPanelPaint,
    );
    canvas.drawRect(doorRect, _doorFramePaint);
    // Brass door knob
    canvas.drawCircle(Offset(centerX + 14, floorLocalY - height * 0.46), 3.2, _brassPaint);
    canvas.drawCircle(Offset(centerX + 14, floorLocalY - height * 0.46), 3.2, _outlinePaint..strokeWidth = 1.2);

    // Subtle direction cue arrow
    final arrowY = arrowUp ? floorLocalY - height - 10 : floorLocalY - 12;
    final path = Path();
    if (arrowUp) {
      path
        ..moveTo(centerX, arrowY)
        ..lineTo(centerX - 5, arrowY + 7)
        ..lineTo(centerX + 5, arrowY + 7)
        ..close();
    } else {
      path
        ..moveTo(centerX, arrowY)
        ..lineTo(centerX - 5, arrowY - 7)
        ..lineTo(centerX + 5, arrowY - 7)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = const Color(0x993E2B19));
  }

  void _drawWindow(
    Canvas canvas,
    double left,
    double top,
    double w,
    double h,
    Color curtainColor, {
    bool blinds = false,
  }) {
    final frame = Rect.fromLTWH(left, top, w, h);
    // Sky gradient fill
    canvas.drawRect(frame, Paint()..color = const Color(0xFFAADAF7));
    // Soft puffy cloud inside window
    canvas.drawOval(
      Rect.fromCenter(center: Offset(left + w * 0.35, top + h * 0.34), width: 26, height: 14),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(left + w * 0.68, top + h * 0.48), width: 22, height: 12),
      Paint()..color = const Color(0xEEFFFFFF),
    );

    if (blinds) {
      for (var by = top + 10; by < top + h * 0.52; by += 8) {
        canvas.drawLine(
          Offset(left, by),
          Offset(left + w, by),
          Paint()
            ..color = const Color(0xFF9C7B58)
            ..strokeWidth = 4,
        );
      }
    }

    // Window crossbars & outer frame
    canvas.drawLine(
      Offset(left + w / 2, top),
      Offset(left + w / 2, top + h),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(left, top + h * 0.55),
      Offset(left + w, top + h * 0.55),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4,
    );
    canvas.drawRect(frame, _outlinePaint..strokeWidth = 2.5);

    if (!blinds) {
      final curtainPaint = Paint()..color = curtainColor;
      final leftCurtain = RRect.fromRectAndRadius(
        Rect.fromLTWH(left - 8, top - 4, 22, h + 10),
        const Radius.circular(6),
      );
      final rightCurtain = RRect.fromRectAndRadius(
        Rect.fromLTWH(left + w - 14, top - 4, 22, h + 10),
        const Radius.circular(6),
      );
      canvas.drawRRect(leftCurtain, curtainPaint);
      canvas.drawRRect(rightCurtain, curtainPaint);
      canvas.drawRRect(leftCurtain, _outlinePaint..strokeWidth = 2);
      canvas.drawRRect(rightCurtain, _outlinePaint..strokeWidth = 2);
    }

    // Curtain rod / valance
    canvas.drawLine(
      Offset(left - 12, top - 6),
      Offset(left + w + 12, top - 6),
      Paint()
        ..color = const Color(0xFF6B533E)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawFramedArt(
    Canvas canvas,
    double left,
    double top,
    double w,
    double h,
    Color accent,
  ) {
    final outer = Rect.fromLTWH(left, top, w, h);
    canvas.drawRect(outer, Paint()..color = const Color(0xFFFFF8EC));
    canvas.drawCircle(
      Offset(left + w * 0.5, top + h * 0.45),
      math.min(w, h) * 0.24,
      Paint()..color = accent,
    );
    final tri = Path()
      ..moveTo(left + 6, top + h - 6)
      ..lineTo(left + w * 0.55, top + h * 0.55)
      ..lineTo(left + w - 6, top + h - 6)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFF3E5C76));
    canvas.drawRect(
      outer,
      Paint()
        ..color = const Color(0xFF6B4B2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawRect(outer, _outlinePaint..strokeWidth = 1.6);
  }

  void _drawWallShelf(
    Canvas canvas,
    double left,
    double top,
    double w, {
    bool hasPlant = false,
    bool hasMugs = false,
  }) {
    final plank = Rect.fromLTWH(left, top, w, 7);
    canvas.drawRect(plank, Paint()..color = const Color(0xFFA27246));
    canvas.drawRect(plank, _outlinePaint..strokeWidth = 1.6);
    if (hasPlant) {
      canvas.drawRect(
        Rect.fromLTWH(left + 12, top - 16, 16, 16),
        Paint()..color = const Color(0xFFC47A53),
      );
      canvas.drawCircle(
        Offset(left + 20, top - 20),
        9,
        Paint()..color = const Color(0xFF5D9969),
      );
    }
    if (hasMugs) {
      final colors = [
        const Color(0xFFEF5350),
        const Color(0xFFFFCA28),
        const Color(0xFF42A5F5),
      ];
      for (var i = 0; i < 3; i++) {
        final mx = left + 14 + i * 24;
        final mug = Rect.fromLTWH(mx, top - 14, 12, 14);
        canvas.drawRect(mug, Paint()..color = colors[i]);
        canvas.drawRect(mug, _outlinePaint..strokeWidth = 1.2);
      }
    }
  }

  void _drawKitchenBacksplash(Canvas canvas, double top, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.x, h),
      Paint()..color = const Color(0xFFD5E6E1),
    );
    final grid = Paint()
      ..color = const Color(0x445E877E)
      ..strokeWidth = 1.2;
    for (var tx = 0.0; tx < size.x; tx += 22) {
      canvas.drawLine(Offset(tx, top), Offset(tx, top + h), grid);
    }
    for (var ty = top; ty <= top + h; ty += 18) {
      canvas.drawLine(Offset(0, ty), Offset(size.x, ty), grid);
    }
  }

  void _drawFairyLights(Canvas canvas, double floorLocalY) {
    final wire = Path()
      ..moveTo(0, 14)
      ..quadraticBezierTo(size.x * 0.25, 34, size.x * 0.5, 18)
      ..quadraticBezierTo(size.x * 0.75, 34, size.x, 14);
    canvas.drawPath(
      wire,
      Paint()
        ..color = const Color(0x665E4A3E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (var i = 1; i < 9; i++) {
      final t = i / 9.0;
      final lx = size.x * t;
      final ly = 16 + math.sin(t * math.pi * 2).abs() * 14;
      canvas.drawCircle(
        Offset(lx, ly),
        4.5,
        Paint()..color = const Color(0x55FFD54F),
      );
      canvas.drawCircle(
        Offset(lx, ly),
        2.5,
        Paint()..color = const Color(0xFFFFF59D),
      );
    }
    assert(floorLocalY > 0);
  }

  void _drawWallSconce(Canvas canvas, double cx, double cy) {
    canvas.drawCircle(
      Offset(cx, cy),
      14,
      Paint()..color = const Color(0x33FFD54F),
    );
    final shade = Path()
      ..moveTo(cx - 8, cy + 4)
      ..lineTo(cx + 8, cy + 4)
      ..lineTo(cx + 5, cy - 8)
      ..lineTo(cx - 5, cy - 8)
      ..close();
    canvas.drawPath(shade, Paint()..color = const Color(0xFFFFECB3));
    canvas.drawPath(shade, _outlinePaint..strokeWidth = 1.5);
  }

  void _drawPottedPlant(Canvas canvas, double cx, double floorLocalY) {
    final pot = Path()
      ..moveTo(cx - 12, floorLocalY - 26)
      ..lineTo(cx + 12, floorLocalY - 26)
      ..lineTo(cx + 9, floorLocalY)
      ..lineTo(cx - 9, floorLocalY)
      ..close();
    canvas.drawPath(pot, Paint()..color = const Color(0xFFC47A53));
    canvas.drawPath(pot, _outlinePaint..strokeWidth = 1.8);
    for (final (dx, dy) in [(-10, -40), (10, -42), (0, -52)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + dx, floorLocalY + dy), width: 18, height: 24),
        Paint()..color = const Color(0xFF5D9969),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + dx, floorLocalY + dy), width: 18, height: 24),
        _outlinePaint..strokeWidth = 1.6,
      );
    }
  }

  void _renderLabelBadge(Canvas canvas, String label) {
    final metrics = _labelPaint.getLineMetrics(label);
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.x - metrics.width - 28, 10, metrics.width + 18, 22),
      const Radius.circular(8),
    );
    canvas.drawRRect(badgeRect, Paint()..color = const Color(0xCCFFFBF2));
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = const Color(0x442B2622)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _labelPaint.render(
      canvas,
      label,
      Vector2(size.x - 19, 21),
      anchor: Anchor.centerRight,
    );
  }

  void _renderStaircase(Canvas canvas, WorldPoint start, WorldPoint end) {
    final sx = start.x - room.left;
    final sy = start.y - room.top;
    final ex = end.x - room.left;
    final ey = end.y - room.top;

    // Stepped wooden treads with crisp outlines.
    const steps = 11;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = sx + (ex - sx) * t;
      final y = sy + (ey - sy) * t;
      final tread = Rect.fromCenter(center: Offset(x, y), width: 32, height: 9);
      canvas.drawRect(tread, _stairStepPaint);
      canvas.drawRect(tread, _outlinePaint..strokeWidth = 1.6);
    }

    canvas.drawLine(
      Offset(sx, sy),
      Offset(ex, ey),
      Paint()
        ..color = const Color(0xFF4E351E)
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(sx - 6, sy - 44),
      Offset(ex - 6, ey - 44),
      _railPaint,
    );
  }
}
