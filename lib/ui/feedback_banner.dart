import 'package:material_ui/material_ui.dart';

import '../game/life_game.dart';

/// Non-blocking Egyptian Arabic feedback & red alarm banner at bottom-center.
class FeedbackBannerOverlay extends StatelessWidget {
  const FeedbackBannerOverlay({super.key, required this.game});

  final LifeGame game;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
            child: ValueListenableBuilder<FeedbackMessage?>(
              valueListenable: game.feedbackNotifier,
              builder: (_, feedback, _) {
                if (feedback == null || feedback.text.isEmpty) {
                  return const SizedBox.shrink();
                }
                final isAlarm = feedback.isAlarm;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isAlarm
                        ? const Color(0xF2B71C1C)
                        : const Color(0xE6161A20),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isAlarm
                          ? const Color(0xFFFF8A80)
                          : const Color(0x66FFC107),
                      width: isAlarm ? 2.5 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isAlarm
                            ? const Color(0x88FF1744)
                            : const Color(0x44000000),
                        blurRadius: isAlarm ? 16 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isAlarm) ...[
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFFFEB3B),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          feedback.text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isAlarm
                                ? Colors.white
                                : const Color(0xFFFFF3C4),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
