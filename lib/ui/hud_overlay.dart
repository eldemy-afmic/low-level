import 'package:material_ui/material_ui.dart';

import '../game/life_game.dart';

/// Egyptian Arabic RTL top HUD displaying Day, 12h AM/PM clock, money,
/// current room, zoom %, Reset View and color-coded need bars.
class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});

  final LifeGame game;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ValueListenableBuilder<HudSnapshot>(
              valueListenable: game.hudNotifier,
              builder: (_, hud, _) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xE0161A20),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.center,
                        children: [
                          _InfoChip(
                            label: hud.playerName,
                            color: const Color(0xFF90CAF9),
                          ),
                          Text(
                            hud.clockLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          _InfoChip(
                            label: '${hud.money} ج',
                            color: const Color(0xFFFFD54F),
                          ),
                          _InfoChip(
                            label: 'سناكس: ${hud.snacks}',
                            color: const Color(0xFFA5D6A7),
                          ),
                          if (hud.groceryDutyLabel != null)
                            _InfoChip(
                              label: hud.groceryDutyLabel!,
                              color: hud.groceryAlarmActive
                                  ? const Color(0xFFFF5252)
                                  : const Color(0xFFFFB74D),
                            ),
                          if (hud.activeMealLabel != null || hud.hasPlatedMeal)
                            _InfoChip(
                              label: hud.hasPlatedMeal
                                  ? 'طبق متشال جاهز'
                                  : '${hud.activeMealLabel} جاهز',
                              color: const Color(0xFFFFAB91),
                            ),
                          Text(
                            hud.roomLabel,
                            style: const TextStyle(
                              color: Color(0xFFD0D7DE),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          ValueListenableBuilder<int>(
                            valueListenable: game.zoomPercentNotifier,
                            builder: (_, percent, _) => Text(
                              'تكبير $percent%',
                              style: const TextStyle(
                                color: Color(0xFF9AC5FF),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 36),
                            child: TextButton(
                              onPressed: game.resetCamera,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color(0xFF2F80ED),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'رجّع الصورة',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          if (game.onReturnToCharacterSelect != null)
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 36),
                              child: TextButton(
                                onPressed: game.onReturnToCharacterSelect,
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFD0D7DE),
                                  backgroundColor: const Color(0xFF2C3440),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'الشخصيات',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          _NeedBar(
                            label: 'الطاقة',
                            value: hud.energy,
                            color: const Color(0xFF42A5F5),
                          ),
                          _NeedBar(
                            label: 'الشبع',
                            value: hud.satiety,
                            color: const Color(0xFFFFA726),
                          ),
                          _NeedBar(
                            label: 'المزاج',
                            value: hud.mood,
                            color: const Color(0xFF66BB6A),
                          ),
                          _NeedBar(
                            label: 'السمعة',
                            value: hud.reputation,
                            color: const Color(0xFFAB47BC),
                          ),
                        ],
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NeedBar extends StatelessWidget {
  const _NeedBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDanger = value == 0;
    final isWarning = value < 20;
    final fillColor = isDanger
        ? const Color(0xFFEF5350)
        : (isWarning ? const Color(0xFFFF7043) : color);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isWarning ? const Color(0xFFFF8A80) : const Color(0xFFD0D7DE),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 72,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFF2C323B),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isWarning
                  ? const Color(0xFFEF5350)
                  : const Color(0x33FFFFFF),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: FractionallySizedBox(
            alignment: Alignment.centerRight,
            widthFactor: (value / 100).clamp(0, 1),
            child: Container(color: fillColor),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 26,
          child: Text(
            '$value',
            textAlign: TextAlign.left,
            style: TextStyle(
              color: isWarning ? const Color(0xFFFF8A80) : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

