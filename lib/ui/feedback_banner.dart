import 'package:material_ui/material_ui.dart';

import '../game/life_game.dart';

/// Compact non-blocking Egyptian Arabic feedback banner at bottom-center.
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
            child: ValueListenableBuilder<String?>(
              valueListenable: game.feedbackNotifier,
              builder: (_, message, _) {
                if (message == null || message.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xE6161A20),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0x66FFC107)),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFF3C4),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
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

