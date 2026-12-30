import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/world.dart';
import '../game/life_game.dart';

/// Floating scalloped cartoon cloud popup glued directly to a hotspot or NPC.
///
/// - **Props style (`CloudStyle.prop`)**: warm cream scalloped cloud with gold buttons.
/// - **NPC style (`CloudStyle.npc`)**: sky-blue social cloud with badge,
///   relationship pill and chat button.
/// - Pops in with spring bounce, floats gently with an idle bob animation, and
///   flips cleanly below when zoomed near the top HUD.
class HotspotCloudOverlay extends StatefulWidget {
  const HotspotCloudOverlay({super.key, required this.game});

  final LifeGame game;

  @override
  State<HotspotCloudOverlay> createState() => _HotspotCloudOverlayState();
}

class _HotspotCloudOverlayState extends State<HotspotCloudOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ValueListenableBuilder<CloudPopupState?>(
            valueListenable: widget.game.cloudPopupNotifier,
            builder: (_, popup, _) {
              if (popup == null) {
                return const SizedBox.shrink();
              }

              final offScreen =
                  popup.screenBottomAnchor.dy < 0 ||
                  popup.screenTopAnchor.dy > constraints.maxHeight ||
                  popup.screenTopAnchor.dx < -40 ||
                  popup.screenTopAnchor.dx > constraints.maxWidth + 40;
              if (offScreen) {
                return const SizedBox.shrink();
              }

              final safeTop = MediaQuery.paddingOf(context).top + 90;
              final flipBelow = (popup.screenTopAnchor.dy - safeTop) < 134;

              return CustomSingleChildLayout(
                delegate: _HotspotCloudLayoutDelegate(
                  topAnchor: popup.screenTopAnchor,
                  bottomAnchor: popup.screenBottomAnchor,
                  flipBelow: flipBelow,
                  gap: 4,
                  edgePadding: 8,
                ),
                child: AnimatedBuilder(
                  animation: _floatController,
                  builder: (_, child) {
                    final bob = math.sin(_floatController.value * math.pi * 2) * 3.5;
                    return Transform.translate(
                      offset: Offset(0, bob),
                      child: child,
                    );
                  },
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(popup.popupKey),
                    tween: Tween<double>(begin: 0.55, end: 1.0),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    builder: (_, scale, child) => Transform.scale(
                      scale: scale,
                      alignment: flipBelow
                          ? Alignment.topCenter
                          : Alignment.bottomCenter,
                      child: child,
                    ),
                    child: _ScallopedCloudBubble(
                      popup: popup,
                      tailOnTop: flipBelow,
                      onSelectAction: widget.game.confirmCloudAction,
                      onClose: widget.game.dismissCloud,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _HotspotCloudLayoutDelegate extends SingleChildLayoutDelegate {
  _HotspotCloudLayoutDelegate({
    required this.topAnchor,
    required this.bottomAnchor,
    required this.flipBelow,
    required this.gap,
    required this.edgePadding,
  });

  final Offset topAnchor;
  final Offset bottomAnchor;
  final bool flipBelow;
  final double gap;
  final double edgePadding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen();
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = (size.width - childSize.width - edgePadding).clamp(
      edgePadding,
      size.width,
    );
    final left = (topAnchor.dx - (childSize.width / 2)).clamp(
      edgePadding,
      maxLeft,
    );

    final double top = flipBelow
        ? bottomAnchor.dy + gap
        : topAnchor.dy - childSize.height - gap;

    final maxTop = (size.height - childSize.height - edgePadding).clamp(
      edgePadding,
      size.height,
    );
    return Offset(left, top.clamp(edgePadding, maxTop));
  }

  @override
  bool shouldRelayout(covariant _HotspotCloudLayoutDelegate oldDelegate) {
    return oldDelegate.topAnchor != topAnchor ||
        oldDelegate.bottomAnchor != bottomAnchor ||
        oldDelegate.flipBelow != flipBelow;
  }
}

class _ScallopedCloudBubble extends StatelessWidget {
  const _ScallopedCloudBubble({
    required this.popup,
    required this.tailOnTop,
    required this.onSelectAction,
    required this.onClose,
  });

  final CloudPopupState popup;
  final bool tailOnTop;
  final void Function(ActionId actionId) onSelectAction;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isNpc = popup.style == CloudStyle.npc;
    final fillColor = isNpc ? const Color(0xFFEAF6FF) : const Color(0xFFFFFBF0);
    final borderColor = isNpc
        ? const Color(0xFF1F4E79)
        : const Color(0xFF2B2622);
    final highlightColor = isNpc
        ? const Color(0xFFFFFFFF)
        : const Color(0xFFFFFFFF);
    final accentColor = popup.accentColorHex != null
        ? Color(popup.accentColorHex!)
        : (isNpc ? const Color(0xFF2F80ED) : const Color(0xFFFFC107));

    final tailWidgets = [
      Container(
        width: isNpc ? 15 : 13,
        height: isNpc ? 15 : 13,
        decoration: BoxDecoration(
          color: fillColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
      const SizedBox(height: 2),
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: fillColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2),
        ),
      ),
    ];

    final cloudBody = CustomPaint(
      painter: _CloudShapePainter(
        fillColor: fillColor,
        borderColor: borderColor,
        highlightColor: highlightColor,
        isNpc: isNpc,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isNpc ? 22 : 20,
          isNpc ? 18 : 16,
          isNpc ? 22 : 20,
          isNpc ? 18 : 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isNpc) ...[
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  popup.title,
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: borderColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
            if (popup.subtitle != null) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _relationshipTint(popup.relationshipScore ?? 0)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _relationshipTint(popup.relationshipScore ?? 0)
                        .withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  popup.subtitle!,
                  style: TextStyle(
                    color: _relationshipTint(popup.relationshipScore ?? 0),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final option in popup.actions)
                  _CloudActionButton(
                    option: option,
                    isNpc: isNpc,
                    borderColor: borderColor,
                    onPressed: option.enabled
                        ? () => onSelectAction(option.actionId)
                        : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: tailOnTop
          ? [...tailWidgets.reversed, const SizedBox(height: 2), cloudBody]
          : [cloudBody, const SizedBox(height: 2), ...tailWidgets],
    );
  }

  Color _relationshipTint(int score) {
    if (score > 0) return const Color(0xFF2E7D32);
    if (score < 0) return const Color(0xFFC62828);
    return const Color(0xFF3A5A78);
  }
}

class _CloudActionButton extends StatefulWidget {
  const _CloudActionButton({
    required this.option,
    required this.isNpc,
    required this.borderColor,
    required this.onPressed,
  });

  final CloudActionOption option;
  final bool isNpc;
  final Color borderColor;
  final VoidCallback? onPressed;

  @override
  State<_CloudActionButton> createState() => _CloudActionButtonState();
}

class _CloudActionButtonState extends State<_CloudActionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bgColor = widget.isNpc
        ? const Color(0xFF42A5F5)
        : const Color(0xFFFFC107);
    final fgColor = widget.isNpc ? Colors.white : const Color(0xFF1F1B18);
    final scale = _pressed ? 0.92 : (_hovered && enabled ? 1.07 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: ElevatedButton(
              onPressed: widget.onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor,
                disabledBackgroundColor: const Color(0xFFD5DCE3),
                foregroundColor: fgColor,
                disabledForegroundColor: const Color(0xFF606D7B),
                elevation: enabled ? (_hovered ? 4 : 2) : 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: widget.borderColor, width: 2),
                ),
              ),
              child: Text(
                enabled
                    ? widget.option.label
                    : (widget.option.disabledReason ?? widget.option.label),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a genuine puffy, scalloped cartoon cloud silhouette with outline,
/// soft shadow and comic top sheen.
class _CloudShapePainter extends CustomPainter {
  const _CloudShapePainter({
    required this.fillColor,
    required this.borderColor,
    required this.highlightColor,
    required this.isNpc,
  });

  final Color fillColor;
  final Color borderColor;
  final Color highlightColor;
  final bool isNpc;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 10, w - 16, h - 18),
      Radius.circular(isNpc ? 30 : 24),
    );

    final path = Path()..addRRect(baseRect);

    // Add fluffy overlapping cloud lobes around the perimeter.
    final lobes = [
      Rect.fromCenter(center: Offset(w * 0.24, 14), width: w * 0.34, height: 28),
      Rect.fromCenter(center: Offset(w * 0.52, 10), width: w * 0.36, height: 30),
      Rect.fromCenter(center: Offset(w * 0.78, 15), width: w * 0.30, height: 26),
      Rect.fromCenter(center: Offset(14, h * 0.52), width: 28, height: h * 0.54),
      Rect.fromCenter(center: Offset(w - 14, h * 0.52), width: 28, height: h * 0.54),
      Rect.fromCenter(center: Offset(w * 0.32, h - 12), width: w * 0.34, height: 24),
      Rect.fromCenter(center: Offset(w * 0.68, h - 12), width: w * 0.34, height: 24),
    ];
    for (final lobe in lobes) {
      path.addOval(lobe);
    }

    final unionPath = path;

    // Soft comic drop shadow
    canvas.save();
    canvas.translate(0, 5);
    canvas.drawPath(unionPath, Paint()..color = const Color(0x44000000));
    canvas.restore();

    // Thick outer comic stroke first, then crisp fill inside so lobes merge cleanly.
    canvas.drawPath(
      unionPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      unionPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    // Subtle top sheen arc for extra gamey polish.
    canvas.drawArc(
      Rect.fromLTWH(w * 0.22, 7, w * 0.56, 20),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      Paint()
        ..color = highlightColor.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CloudShapePainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.isNpc != isNpc;
  }
}
