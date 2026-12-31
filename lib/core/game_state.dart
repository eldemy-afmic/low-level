/// Pure Dart versioned save snapshot for full game persistence.
library;

import 'action.dart';
import 'character.dart';
import 'clock.dart';
import 'npc_brain.dart';
import 'scheduler.dart';
import 'social.dart';
import 'world.dart';

/// Saved state for a single character including coordinates & drain carry.
class SavedCharacterRecord {
  const SavedCharacterRecord({
    required this.state,
    required this.x,
    required this.y,
  });

  final CharacterState state;
  final double x;
  final double y;

  Map<String, dynamic> toJson() {
    return {
      'id': state.id.name,
      'energy': state.energy,
      'satiety': state.satiety,
      'mood': state.mood,
      'money': state.money,
      'reputation': state.reputation,
      'snacks': state.snacks,
      'isSleeping': state.isSleeping,
      'isFainted': state.isFainted,
      'roomId': state.roomId.name,
      'energyDrainCarry': state.energyDrainCarry,
      'satietyDrainCarry': state.satietyDrainCarry,
      'moodDrainCarry': state.moodDrainCarry,
      'x': x,
      'y': y,
    };
  }

  static SavedCharacterRecord fromJson(Map<String, dynamic> json) {
    final id = CharacterId.values.firstWhere(
      (c) => c.name == json['id'],
      orElse: () => CharacterId.omar,
    );
    final roomId = RoomId.values.firstWhere(
      (r) => r.name == json['roomId'],
      orElse: () => RoomId.livingRoom,
    );

    final state = CharacterState(
      id: id,
      energy: (json['energy'] as num?)?.toInt() ?? 80,
      satiety: (json['satiety'] as num?)?.toInt() ?? 70,
      mood: (json['mood'] as num?)?.toInt() ?? 60,
      money: (json['money'] as num?)?.toInt() ?? 100,
      reputation: (json['reputation'] as num?)?.toInt() ?? 50,
      snacks: (json['snacks'] as num?)?.toInt() ?? 1,
      isSleeping: json['isSleeping'] == true,
      isFainted: json['isFainted'] == true,
      energyDrainCarry: (json['energyDrainCarry'] as num?)?.toInt() ?? 0,
      satietyDrainCarry: (json['satietyDrainCarry'] as num?)?.toInt() ?? 0,
      moodDrainCarry: (json['moodDrainCarry'] as num?)?.toInt() ?? 0,
      roomId: roomId,
    );

    return SavedCharacterRecord(
      state: state,
      x: (json['x'] as num?)?.toDouble() ?? 684,
      y: (json['y'] as num?)?.toDouble() ?? 586,
    );
  }
}

/// Complete serializable snapshot of a playthrough stored per character slot.
class GameSnapshot {
  const GameSnapshot({
    this.schemaVersion = currentSchemaVersion,
    required this.playerCharacterId,
    required this.totalMinutes,
    required this.characters,
    required this.relationshipsJson,
    required this.sharedMealsJson,
    required this.npcStates,
    required this.scheduledEventsJson,
    required this.savedAtIso,
  });

  static const int currentSchemaVersion = 1;

  final int schemaVersion;
  final CharacterId playerCharacterId;
  final int totalMinutes;
  final Map<CharacterId, SavedCharacterRecord> characters;
  final Map<String, dynamic> relationshipsJson;
  final Map<String, dynamic> sharedMealsJson;
  final Map<CharacterId, NpcRuntimeState> npcStates;
  final List<Map<String, dynamic>> scheduledEventsJson;
  final String savedAtIso;

  /// Short Arabic summary rendered on character select save cards.
  String summaryArabic() {
    final clock = GameClock(totalMinutes: totalMinutes);
    final playerMoney = characters[playerCharacterId]?.state.money ?? 0;
    return '${clock.formatArabic()} · $playerMoney ج';
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'playerCharacterId': playerCharacterId.name,
      'totalMinutes': totalMinutes,
      'characters': {
        for (final entry in characters.entries)
          entry.key.name: entry.value.toJson(),
      },
      'relationships': relationshipsJson,
      'sharedMeals': sharedMealsJson,
      'npcStates': {
        for (final entry in npcStates.entries)
          entry.key.name: entry.value.toJson(),
      },
      'scheduledEvents': scheduledEventsJson,
      'savedAtIso': savedAtIso,
    };
  }

  static GameSnapshot fromJson(Map<String, dynamic> json) {
    final version = (json['schemaVersion'] as num?)?.toInt();
    if (version == null || version > currentSchemaVersion) {
      throw FormatException('Unsupported save schema version: $version');
    }

    final playerName = json['playerCharacterId'];
    final playerId = CharacterId.values.firstWhere(
      (c) => c.name == playerName,
      orElse: () => throw FormatException('Invalid playerCharacterId: $playerName'),
    );

    final totalMinutes = (json['totalMinutes'] as num?)?.toInt();
    if (totalMinutes == null || totalMinutes < 0) {
      throw const FormatException('Missing or invalid totalMinutes');
    }

    final rawChars = json['characters'];
    if (rawChars is! Map) {
      throw const FormatException('Missing characters map');
    }
    final characters = <CharacterId, SavedCharacterRecord>{};
    for (final entry in rawChars.entries) {
      if (entry.value is Map) {
        final rec = SavedCharacterRecord.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
        );
        characters[rec.state.id] = rec;
      }
    }

    final rawNpc = json['npcStates'];
    final npcStates = <CharacterId, NpcRuntimeState>{};
    if (rawNpc is Map) {
      for (final entry in rawNpc.entries) {
        if (entry.value is Map) {
          final npc = NpcRuntimeState.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          npcStates[npc.characterId] = npc;
        }
      }
    }

    final rawRel = json['relationships'];
    final relationshipsJson = rawRel is Map
        ? Map<String, dynamic>.from(rawRel)
        : <String, dynamic>{};

    final rawMeals = json['sharedMeals'];
    final sharedMealsJson = rawMeals is Map
        ? Map<String, dynamic>.from(rawMeals)
        : <String, dynamic>{};

    final rawEvents = json['scheduledEvents'];
    final eventsList = <Map<String, dynamic>>[];
    if (rawEvents is List) {
      for (final item in rawEvents) {
        if (item is Map) {
          eventsList.add(Map<String, dynamic>.from(item));
        }
      }
    }

    return GameSnapshot(
      schemaVersion: version,
      playerCharacterId: playerId,
      totalMinutes: totalMinutes,
      characters: characters,
      relationshipsJson: relationshipsJson,
      sharedMealsJson: sharedMealsJson,
      npcStates: npcStates,
      scheduledEventsJson: eventsList,
      savedAtIso: json['savedAtIso'] is String
          ? json['savedAtIso'] as String
          : '',
    );
  }

  /// Convenience helper to rehydrate core runtime helpers inside tests & game.
  void restoreInto({
    required GameClock clock,
    required RelationshipBook relationships,
    required EventScheduler scheduler,
  }) {
    final diff = totalMinutes - clock.totalMinutes;
    if (diff > 0) clock.advanceMinutes(diff);
    relationships.loadFromJson(relationshipsJson);
    scheduler.loadFromJsonList(scheduledEventsJson);
  }

  SharedMealState restoreSharedMeals() => SharedMealState.fromJson(sharedMealsJson);
}

