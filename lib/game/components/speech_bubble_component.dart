import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import 'player_component.dart';

/// Cartoon speech bubble hovering above a character's head inside Flame.
class SpeechBubbleComponent extends PositionComponent {
  SpeechBubbleComponent({required this.target})
    : super(
        anchor: Anchor.bottomCenter,
        priority: 12,
      );

  final PositionComponent target;

  String? _text;
  double _remainingSeconds = 0;

  late final Paint _fillPaint;
  late final Paint _borderPaint;
  late final TextPaint _textPaint;

  @override
  Future<void> onLoad() async {
    _fillPaint = Paint()..color = const Color(0xFFFFFFFF);
    _borderPaint = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    _textPaint = TextPaint(
      textDirection: TextDirection.rtl,
      style: const TextStyle(
        color: Color(0xFF231F1C),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  void show(String text, {double durationSeconds = 2.6}) {
    _text = text;
    _remainingSeconds = durationSeconds;
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.setValues(target.position.x, target.position.y - target.size.y - 10);
    if (_remainingSeconds > 0) {
      _remainingSeconds -= dt;
      if (_remainingSeconds <= 0) {
        _text = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final targetChar = target;
    if (targetChar is PlayerComponent && targetChar.isHiddenOutside) return;

    final text = _text;
    if (text == null || text.isEmpty) return;

    final metrics = _textPaint.getLineMetrics(text);
    final bubbleWidth = metrics.width + 20;
    const bubbleHeight = 28.0;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.x / 2, -bubbleHeight / 2 - 6),
        width: bubbleWidth,
        height: bubbleHeight,
      ),
      const Radius.circular(14),
    );

    canvas.drawRRect(rrect, _fillPaint);
    canvas.drawRRect(rrect, _borderPaint);

    // Small comic tail pointing down at the character.
    final tail = Path()
      ..moveTo(size.x / 2 - 5, -7)
      ..lineTo(size.x / 2 + 5, -7)
      ..lineTo(size.x / 2, 0)
      ..close();
    canvas.drawPath(tail, _fillPaint);

    _textPaint.render(
      canvas,
      text,
      Vector2(size.x / 2, -bubbleHeight / 2 - 6),
      anchor: Anchor.center,
    );
  }
}

