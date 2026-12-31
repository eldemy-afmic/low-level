import 'package:material_ui/material_ui.dart';

import '../game/life_game.dart';

/// Egyptian Arabic RTL pause menu overlay with Resume, Save and Return to Menu.
class PauseMenuOverlay extends StatelessWidget {
  const PauseMenuOverlay({super.key, required this.game});

  final LifeGame game;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ValueListenableBuilder<bool>(
        valueListenable: game.isPausedNotifier,
        builder: (_, isPaused, _) {
          if (!isPaused) return const SizedBox.shrink();

          return ColoredBox(
            color: const Color(0xAA0D1117),
            child: Center(
              child: Container(
                width: 300,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF202630),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFF42A5F5).withValues(alpha: 0.7),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x77000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'اللعبة متوقفة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      game.playerDefinition.name,
                      style: const TextStyle(
                        color: Color(0xFF9AC5FF),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _PauseButton(
                      label: 'كمّل',
                      color: const Color(0xFF2F80ED),
                      onPressed: game.resumeGame,
                    ),
                    const SizedBox(height: 10),
                    _PauseButton(
                      label: 'احفظ',
                      color: const Color(0xFFFFC107),
                      foregroundColor: const Color(0xFF1F1B18),
                      onPressed: () {
                        game.saveGameManually();
                        game.resumeGame();
                      },
                    ),
                    const SizedBox(height: 10),
                    _PauseButton(
                      label: 'ارجع للشخصيات',
                      color: const Color(0xFF39414C),
                      onPressed: () => game.saveAndReturnToMenu(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.foregroundColor = Colors.white,
  });

  final String label;
  final Color color;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: foregroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

