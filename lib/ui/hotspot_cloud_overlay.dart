import 'package:material_ui/material_ui.dart';

import '../core/world.dart';
import '../game/life_game.dart';

/// Floating cartoon cloud popup glued directly to the active hotspot.
///
/// Stays hidden while walking, pops open on arrival, tracks zoom/pan/resize
/// using exact measured child bounds, and flips cleanly **below** the hotspot
/// when zoomed near the top HUD so it never drifts over the prop.
class HotspotCloudOverlay extends StatelessWidget {
  const HotspotCloudOverlay({super.key, required this.game});

  final LifeGame game;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ValueListenableBuilder<CloudPopupState?>(
            valueListenable: game.cloudPopupNotifier,
            builder: (_, popup, _) {
              if (popup == null) {
                return const SizedBox.shrink();
              }

              // Hide the cloud cleanly if the hotspot itself is panned off-screen.
              final offScreen =
                  popup.screenBottomAnchor.dy < 0 ||
                  popup.screenTopAnchor.dy > constraints.maxHeight ||
                  popup.screenTopAnchor.dx < -40 ||
                  popup.screenTopAnchor.dx > constraints.maxWidth + 40;
              if (offScreen) {
                return const SizedBox.shrink();
              }

              final safeTop = MediaQuery.paddingOf(context).top + 88;
              final spaceAbove = popup.screenTopAnchor.dy - safeTop;
              // Flip below when there isn't enough room above (e.g., zoomed in).
              final flipBelow = spaceAbove < 118;

              return CustomSingleChildLayout(
                delegate: _HotspotCloudLayoutDelegate(
                  topAnchor: popup.screenTopAnchor,
                  bottomAnchor: popup.screenBottomAnchor,
                  flipBelow: flipBelow,
                  gap: 4,
                  edgePadding: 8,
                ),
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(popup.hotspot.id),
                  tween: Tween<double>(begin: 0.65, end: 1.0),
                  duration: const Duration(milliseconds: 190),
                  curve: Curves.easeOutBack,
                  builder: (_, scale, child) => Transform.scale(
                    scale: scale,
                    alignment: flipBelow
                        ? Alignment.topCenter
                        : Alignment.bottomCenter,
                    child: child,
                  ),
                  child: _CloudBubble(
                    title: popup.hotspot.label,
                    actions: popup.actions,
                    tailOnTop: flipBelow,
                    onSelect: game.confirmHotspotAction,
                    onClose: game.dismissCloud,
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
    // Center the actual measured cloud width exactly over the hotspot center.
    final maxLeft = (size.width - childSize.width - edgePadding).clamp(
      edgePadding,
      size.width,
    );
    final left = (topAnchor.dx - (childSize.width / 2)).clamp(
      edgePadding,
      maxLeft,
    );

    final double top;
    if (flipBelow) {
      top = bottomAnchor.dy + gap;
    } else {
      top = topAnchor.dy - childSize.height - gap;
    }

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

class _CloudBubble extends StatelessWidget {
  const _CloudBubble({
    required this.title,
    required this.actions,
    required this.tailOnTop,
    required this.onSelect,
    required this.onClose,
  });

  final String title;
  final List<CloudActionOption> actions;
  final bool tailOnTop;
  final void Function(ActionId actionId) onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tailWidgets = [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF2),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2B2622), width: 2.2),
        ),
      ),
      const SizedBox(height: 2),
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF2),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2B2622), width: 2),
        ),
      ),
    ];

    final card = Container(
      constraints: const BoxConstraints(minWidth: 128, maxWidth: 224),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF2B2622),
          width: 3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2B2622),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: Color(0xFF6B5E51),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final option in actions)
                Tooltip(
                  message: option.disabledReason ?? '',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: ElevatedButton(
                      onPressed: option.enabled
                          ? () => onSelect(option.actionId)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        disabledBackgroundColor: const Color(0xFFDCD3C5),
                        foregroundColor: const Color(0xFF1F1B18),
                        disabledForegroundColor: const Color(0xFF7A6F63),
                        elevation: option.enabled ? 2 : 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: Color(0xFF2B2622),
                            width: 1.8,
                          ),
                        ),
                      ),
                      child: Text(
                        option.enabled
                            ? option.label
                            : (option.disabledReason ?? option.label),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: tailOnTop
          ? [...tailWidgets.reversed, const SizedBox(height: 2), card]
          : [card, const SizedBox(height: 2), ...tailWidgets],
    );
  }
}
