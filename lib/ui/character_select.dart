import 'package:material_ui/material_ui.dart';

import '../core/character.dart';
import '../core/world.dart';
import '../data/characters.dart';

/// Landscape 3-card Egyptian Arabic RTL character select screen.
class CharacterSelectScreen extends StatelessWidget {
  const CharacterSelectScreen({
    super.key,
    required this.onSelectCharacter,
    this.characters = allCharacters,
  });

  final List<CharacterDefinition> characters;
  final void Function(CharacterDefinition character) onSelectCharacter;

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
                          onPlay: () => onSelectCharacter(def),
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
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.definition,
    required this.onPlay,
  });

  final CharacterDefinition definition;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final accent = Color(definition.bodyColorHex);

    return Container(
      width: 240,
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
          // Placeholder cartoon silhouette until Phase 7 Rive rigs.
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
          const SizedBox(height: 14),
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
              color: const Color(0xFF1A1F26),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'مكان الحفظ: ${_saveSpotName(definition.id)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF9AA4B2),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: ElevatedButton(
                onPressed: onPlay,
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

