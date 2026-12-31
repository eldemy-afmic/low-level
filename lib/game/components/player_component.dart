import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/appearance.dart';
import '../../core/world.dart';
import '../navigation/walk_controller.dart';
import 'layered_character_renderer.dart';

/// Character component supporting layered code-customizable PNG sprites with a
/// smooth, natural multi-part walk cycle (head nod, counter-swinging arms,
/// torso lean/bounce, foot-lift leg stride, and cached offscreen sprite image).
///
/// Falls back cleanly to a labeled colored rectangle when no [appearance]
/// base sprite is configured yet (e.g. `بكرية` before her female base).
class PlayerComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  PlayerComponent({
    required this.characterId,
    required WorldPoint initialPosition,
    required this.label,
    required this.bodyColor,
    this.appearance,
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
         size: Vector2(
           appearance != null ? 44 : 38,
           appearance != null ? 96 * appearance.heightScale : 76,
         ),
         anchor: Anchor.bottomCenter,
         priority: isNpc ? 4 : 5,
       );

  final CharacterId characterId;
  final String label;
  final Color bodyColor;
  final CharacterAppearance? appearance;
  final bool isNpc;
  final VoidCallback? onArrived;
  final void Function(CharacterId id)? onCharacterTap;
  final void Function(Vector2 screenDelta)? onDrag;
  final WalkController _walkController;

  bool isHiddenOutside = false;
  bool isSelected = false;

  double _animTime = 0;
  double _walkPhase = 0;
  double _walkBlend = 0; // smoothly ramps 0..1 when starting/stopping walk
  double _reactionRemaining = 0;
  MouthStyle? _reactionMouth;
  EyeStyle? _reactionEyes;
  bool _reactionShake = false;

  // Cached composited sprite for blazing-fast multi-part blits.
  ui.Image? _cachedSprite;
  String? _cachedKey;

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
    _shadowPaint = Paint()..color = const Color(0x38000000);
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

  /// Triggers a temporary comic expression reaction (`angry` / `surprised`).
  void playReaction({
    MouthStyle? mouth,
    EyeStyle? eyes,
    bool shake = false,
    double durationSeconds = 2.2,
  }) {
    _reactionMouth = mouth;
    _reactionEyes = eyes;
    _reactionShake = shake;
    _reactionRemaining = durationSeconds;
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
    _animTime += dt;

    if (_reactionRemaining > 0) {
      _reactionRemaining -= dt;
      if (_reactionRemaining <= 0) {
        _reactionMouth = null;
        _reactionEyes = null;
        _reactionShake = false;
      }
    }

    final arrived = _walkController.update(dt);
    final current = _walkController.position;
    position.setValues(current.x, current.y);

    // Smooth blend & natural walk tempo scaled slightly to movement speed.
    final targetBlend = _walkController.isWalking ? 1.0 : 0.0;
    final blendRate = _walkController.isWalking ? 8.5 : 10.0;
    _walkBlend += (targetBlend - _walkBlend) * (dt * blendRate).clamp(0.0, 1.0);
    if (_walkBlend > 0.01) {
      final cycleSpeed = isNpc ? 7.6 : 9.4;
      _walkPhase += dt * cycleSpeed;
    }

    if (arrived) {
      onArrived?.call();
    }
  }

  @override
  void render(Canvas canvas) {
    if (isHiddenOutside) return;

    // Ground contact shadow subtly pulses with step bounce when walking.
    final shadowScale = 1.0 - (math.sin(_walkPhase * 2).abs() * 0.12 * _walkBlend);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y),
        width: size.x * 0.90 * shadowScale,
        height: 10,
      ),
      _shadowPaint,
    );

    final app = appearance;
    final assets = LayeredCharacterAssets.instance;
    if (app != null && app.usesMaleBase && assets != null) {
      _renderLayeredSprite(canvas, app, assets);
      return;
    }

    _renderPlaceholderRect(canvas);
  }

  ui.Image _getCompositedSprite(
    CharacterAppearance app,
    LayeredCharacterAssets assets,
  ) {
    final key =
        '${app.layerSet.name}_${_reactionMouth?.name ?? ''}_${_reactionEyes?.name ?? ''}';
    final existing = _cachedSprite;
    if (existing != null && _cachedKey == key) {
      return existing;
    }

    // Bake layers once into an offscreen crisp 2× sprite image for 60 FPS blitting.
    final w = switch (app.layerSet) {
      CharacterLayerSet.saifQuarterZipPolo => assets.saifSkin.width,
      CharacterLayerSet.bakriyaHijabHoodie => assets.bakriyaSkin.width,
      CharacterLayerSet.abuAliHoodie => assets.skin.width,
    };
    final h = switch (app.layerSet) {
      CharacterLayerSet.saifQuarterZipPolo => assets.saifSkin.height,
      CharacterLayerSet.bakriyaHijabHoodie => assets.bakriyaSkin.height,
      CharacterLayerSet.abuAliHoodie => assets.skin.height,
    };

    final recorder = ui.PictureRecorder();
    final offCanvas = Canvas(recorder);
    LayeredCharacterRenderer.paint(
      canvas: offCanvas,
      dst: Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      assets: assets,
      appearance: app,
      overrideMouth: _reactionMouth,
      overrideEyes: _reactionEyes,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(w, h);
    picture.dispose();

    _cachedSprite?.dispose();
    _cachedSprite = image;
    _cachedKey = key;
    return image;
  }

  void _renderLayeredSprite(
    Canvas canvas,
    CharacterAppearance app,
    LayeredCharacterAssets assets,
  ) {
    final sprite = _getCompositedSprite(app, assets);
    final imgRect = Rect.fromLTWH(
      0,
      0,
      sprite.width.toDouble(),
      sprite.height.toDouble(),
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;

    final facing = _walkController.facing >= 0 ? 1.0 : -1.0;
    final blend = _walkBlend;
    final p = _walkPhase;

    // Gentle idle breathing squash-and-stretch.
    final breatheY = 1.0 + math.sin(_animTime * 2.8) * 0.013 * (1.0 - blend);
    final breatheX = 1.0 - math.sin(_animTime * 2.8) * 0.009 * (1.0 - blend);
    final shakeX = (_reactionShake && _reactionRemaining > 0)
        ? math.sin(_animTime * 42) * 3.0
        : 0.0;

    // Natural gait metrics (all gracefully eased by `blend`).
    final bodyBounceY = -math.sin(p * 2).abs() * 3.2 * blend;
    final torsoLean = 0.042 * blend + math.sin(p) * 0.018 * blend;
    final legSwing = math.sin(p) * 0.20 * blend;
    final frontFootLift = math.max(0.0, math.sin(p)) * 3.6 * blend;
    final backFootLift = math.max(0.0, -math.sin(p)) * 3.6 * blend;
    // Arms counter-swing opposite the matching leg (real human gait!).
    final frontArmSwing = -math.sin(p) * 0.23 * blend;
    final backArmSwing = math.sin(p) * 0.22 * blend;
    // Subtle delayed head bob & nod so the head feels alive, not glued to torso!
    final headNod = math.sin(p - 0.55) * 0.052 * blend;
    final headLagY = math.sin((p * 2) - 0.8) * 1.1 * blend;

    final drawHeight = size.y;
    final drawWidth = drawHeight * assets.aspectRatioFor(app);
    final dst = Rect.fromLTWH(
      (size.x - drawWidth) / 2,
      0,
      drawWidth,
      drawHeight,
    );

    if (isSelected) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.x / 2, size.y),
          width: size.x * 1.15,
          height: 14,
        ),
        _selectedOutlinePaint,
      );
    }

    canvas.save();
    canvas.translate((size.x / 2) + shakeX, size.y);
    canvas.scale(facing * breatheX, breatheY);
    canvas.translate(-size.x / 2, -size.y);

    if (blend < 0.02) {
      canvas.drawImageRect(sprite, imgRect, dst, paint);
      canvas.restore();
      return;
    }

    void drawPart({
      required Rect clipNorm,
      required Offset pivotNorm,
      required double angle,
      double offsetY = 0,
      double offsetX = 0,
    }) {
      final clip = Rect.fromLTRB(
        dst.left + dst.width * clipNorm.left,
        dst.top + dst.height * clipNorm.top,
        dst.left + dst.width * clipNorm.right,
        dst.top + dst.height * clipNorm.bottom,
      );
      final pivot = Offset(
        dst.left + dst.width * pivotNorm.dx,
        dst.top + dst.height * pivotNorm.dy,
      );

      canvas.save();
      canvas.translate(offsetX, offsetY);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(angle);
      canvas.translate(-pivot.dx, -pivot.dy);
      canvas.clipRect(clip);
      canvas.drawImageRect(sprite, imgRect, dst, paint);
      canvas.restore();
    }

    // Back-to-front organic multi-part walk cycle:
    // 1. Far/back arm (counter-swings against front leg).
    drawPart(
      clipNorm: const Rect.fromLTRB(0.70, 0.31, 1.08, 0.72),
      pivotNorm: const Offset(0.76, 0.37),
      angle: backArmSwing,
      offsetY: bodyBounceY,
    );

    // 2. Far/back leg (lifts cleanly on forward pass).
    drawPart(
      clipNorm: const Rect.fromLTRB(0.50, 0.635, 1.08, 1.06),
      pivotNorm: const Offset(0.62, 0.665),
      angle: -legSwing,
      offsetY: -backFootLift,
    );

    // 3. Torso (slight forward lean & vertical step bounce).
    drawPart(
      clipNorm: const Rect.fromLTRB(0.22, 0.30, 0.78, 0.67),
      pivotNorm: const Offset(0.50, 0.64),
      angle: torsoLean,
      offsetY: bodyBounceY,
    );

    // 4. Near/front leg (swings opposite to back leg with foot clearance).
    drawPart(
      clipNorm: const Rect.fromLTRB(-0.08, 0.635, 0.52, 1.06),
      pivotNorm: const Offset(0.38, 0.665),
      angle: legSwing,
      offsetY: -frontFootLift,
    );

    // 5. Head (pivots at neck with slight follow-through nod & vertical lag).
    drawPart(
      clipNorm: const Rect.fromLTRB(-0.08, -0.06, 1.08, 0.335),
      pivotNorm: const Offset(0.50, 0.315),
      angle: headNod + torsoLean * 0.45,
      offsetY: bodyBounceY + headLagY,
    );

    // 6. Near/front arm (swings in front of torso/hip!).
    drawPart(
      clipNorm: const Rect.fromLTRB(-0.08, 0.31, 0.27, 0.74),
      pivotNorm: const Offset(0.23, 0.37),
      angle: frontArmSwing,
      offsetY: bodyBounceY,
    );

    canvas.restore();
  }

  void _renderPlaceholderRect(Canvas canvas) {
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y - 2),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, _bodyPaint);
    canvas.drawRRect(
      bodyRect,
      isSelected ? _selectedOutlinePaint : _outlinePaint,
    );

    final eyeX = _walkController.facing >= 0 ? size.x * 0.68 : size.x * 0.32;
    canvas.drawCircle(Offset(eyeX, 17), 3.8, _eyePaint);

    _labelPaint.render(
      canvas,
      label,
      Vector2(size.x / 2, size.y * 0.58),
      anchor: Anchor.center,
    );
  }

  @override
  void onRemove() {
    _cachedSprite?.dispose();
    _cachedSprite = null;
    super.onRemove();
  }
}
