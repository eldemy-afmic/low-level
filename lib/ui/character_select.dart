import 'package:material_ui/material_ui.dart';

import '../core/character.dart';
import '../core/world.dart';
import '../data/characters.dart';
import '../save/save_service.dart';

/// Landscape 3-card Egyptian Arabic RTL character select screen with save slots.
class CharacterSelectScreen extends StatelessWidget {
  const CharacterSelectScreen({
    super.key,
    required this.onNewGame,
    required this.onContinueGame,
    this.slotSummaries = const {},
    this.characters = allCharacters,
  });

  final List<CharacterDefinition> characters;
  final Map<CharacterId, SaveSlotSummary> slotSummaries;
  final void Function(CharacterDefinition character) onNewGame;
  final void Function(CharacterDefinition character) onContinueGame;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1F26),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'اختار شخصيتك',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'الكمبيوتر هيتحكم في الاتنين التانيين ويعيش معاك في نفس البيت',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFB8C2CC),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 18,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final def in characters)
                        _CharacterCard(
                          definition: def,
                          summary: slotSummaries[def.id],
                          onNewGame: () => _handleNewGameTap(context, def),
                          onContinue: () => onContinueGame(def),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleNewGameTap(
    BuildContext context,
    CharacterDefinition def,
  ) async {
    final summary = slotSummaries[def.id];
    if (summary == null || !summary.hasSave) {
      onNewGame(def);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF232A34),
          title: Text(
            'تبدأ لعبة جديدة بـ ${def.name}؟',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'في حفظ قديم للشخصية دي، لو كملت هيتمسح ويتبدل بلعبة جديدة.',
            style: TextStyle(color: Color(0xFFD0D7DE)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
              ),
              child: const Text('ابدأ من الأول'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      onNewGame(def);
    }
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.definition,
    required this.summary,
    required this.onNewGame,
    required this.onContinue,
  });

  final CharacterDefinition definition;
  final SaveSlotSummary? summary;
  final VoidCallback onNewGame;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final accent = Color(definition.bodyColorHex);
    final hasSave = summary?.hasSave == true;
    final isCorrupted = summary?.isCorrupted == true;

    return Container(
      width: 246,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF232A34),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.75), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF12161C), width: 3),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(6),
            child: Text(
              definition.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            definition.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
            ),
            child: Text(
              definition.personality,
              style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _TraitBar(
            label: 'الشغل',
            value: definition.work,
            color: const Color(0xFF42A5F5),
          ),
          const SizedBox(height: 6),
          _TraitBar(
            label: 'الجاذبية',
            value: definition.charm,
            color: const Color(0xFFFFCA28),
          ),
          const SizedBox(height: 6),
          _TraitBar(
            label: 'التسلل',
            value: definition.stealth,
            color: const Color(0xFF66BB6A),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isCorrupted
                  ? const Color(0x33EF5350)
                  : const Color(0xFF1A1F26),
              borderRadius: BorderRadius.circular(10),
              border: isCorrupted
                  ? Border.all(color: const Color(0x99EF5350))
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  hasSave
                      ? summary!.summaryLabel!
                      : (isCorrupted ? 'ملف الحفظ تالف' : 'لسه مفيش حفظ'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: hasSave
                        ? const Color(0xFFFFD54F)
                        : (isCorrupted
                              ? const Color(0xFFFF8A80)
                              : const Color(0xFF9AA4B2)),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'مكان الحفظ: ${_saveSpotName(definition.id)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF8C97A6),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (hasSave) ...[
            SizedBox(
              width: double.infinity,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'كمّل اللعب',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onNewGame,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB8C2CC),
                ),
                child: const Text(
                  'لعبة جديدة',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: ElevatedButton(
                  onPressed: onNewGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'ابدأ اللعب',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _saveSpotName(CharacterId id) {
    switch (id) {
      case CharacterId.omar:
        return 'المكتب';
      case CharacterId.sara:
        return 'التسريحة';
      case CharacterId.ali:
        return 'المخبأ';
    }
  }
}

class _TraitBar extends StatelessWidget {
  const _TraitBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFD0D7DE),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFF15191F),
              borderRadius: BorderRadius.circular(6),
            ),
            clipBehavior: Clip.antiAlias,
            child: FractionallySizedBox(
              alignment: Alignment.centerRight,
              widthFactor: (value / 10).clamp(0, 1),
              child: Container(color: color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 24,
          child: Text(
            '$value',
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
