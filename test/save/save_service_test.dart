import 'package:com_dmy_low_level/core/action.dart';
import 'package:com_dmy_low_level/core/character.dart';
import 'package:com_dmy_low_level/core/clock.dart';
import 'package:com_dmy_low_level/core/game_state.dart';
import 'package:com_dmy_low_level/core/npc_brain.dart';
import 'package:com_dmy_low_level/core/scheduler.dart';
import 'package:com_dmy_low_level/core/social.dart';
import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/save/save_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  GameSnapshot sampleSnapshot({
    required CharacterId playerId,
    required int money,
    int totalMinutes = 600,
  }) {
    final rel = RelationshipBook()
      ..setScore(CharacterId.omar, CharacterId.sara, 25)
      ..markChatted(CharacterId.omar, CharacterId.sara, 540, 60);

    final mealState = SharedMealState(
      currentDay: 1,
      assignedRunnerId: playerId,
      activeMealId: MealSlotId.breakfast,
      groceriesReady: true,
      platedFor: {CharacterId.ali},
      eatenBy: {playerId},
    );

    final scheduler = EventScheduler()
      ..schedule(
        ScheduledEvent(
          id: 'steal_trace_test',
          triggerAtMinute: totalMinutes + 2880,
          type: ScheduledEventType.stealTrace,
          actorId: playerId,
          targetId: CharacterId.sara,
          payload: const {'amount': 50},
        ),
      );

    return GameSnapshot(
      playerCharacterId: playerId,
      totalMinutes: totalMinutes,
      characters: {
        CharacterId.omar: SavedCharacterRecord(
          state: CharacterState(id: CharacterId.omar, money: money, energy: 72),
          x: 364,
          y: 254,
        ),
        CharacterId.sara: SavedCharacterRecord(
          state: CharacterState(id: CharacterId.sara, money: 50, satiety: 40),
          x: 640,
          y: 374,
        ),
        CharacterId.ali: SavedCharacterRecord(
          state: CharacterState(id: CharacterId.ali, money: 100, reputation: 45),
          x: 917,
          y: 254,
        ),
      },
      relationshipsJson: rel.toJson(),
      sharedMealsJson: mealState.toJson(),
      npcStates: {
        CharacterId.sara: NpcRuntimeState(
          characterId: CharacterId.sara,
          activity: NpcActivity.routine,
          targetRoomId: RoomId.upperHallway,
        ),
      },
      scheduledEventsJson: scheduler.toJsonList(),
      savedAtIso: '2026-12-31T08:00:00Z',
    );
  }

  group('SaveService', () {
    test('round-trips full snapshot including scheduled steal trace & cooldowns', () async {
      final store = InMemoryKeyValueStore();
      final service = SaveService(store);

      await service.save(sampleSnapshot(playerId: CharacterId.omar, money: 150));

      final loaded = await service.load(CharacterId.omar);
      expect(loaded.hasSnapshot, isTrue);
      final snap = loaded.snapshot!;

      expect(snap.schemaVersion, GameSnapshot.currentSchemaVersion);
      expect(snap.playerCharacterId, CharacterId.omar);
      expect(snap.totalMinutes, 600);
      expect(snap.characters[CharacterId.omar]!.state.money, 150);
      expect(snap.characters[CharacterId.omar]!.x, 364);

      final clock = GameClock();
      final rel = RelationshipBook();
      final scheduler = EventScheduler();
      snap.restoreInto(clock: clock, relationships: rel, scheduler: scheduler);

      expect(rel.score(CharacterId.omar, CharacterId.sara), 25);
      expect(rel.chatCooldownRemaining(CharacterId.omar, CharacterId.sara, 560), 40);
      expect(scheduler.pending.single.type, ScheduledEventType.stealTrace);
      expect(scheduler.pending.single.triggerAtMinute, 600 + 2880);

      final meals = snap.restoreSharedMeals();
      expect(meals.eatenBy, contains(CharacterId.omar));
      expect(meals.platedFor, contains(CharacterId.ali));
    });

    test('isolates save slots per playable character', () async {
      final store = InMemoryKeyValueStore();
      final service = SaveService(store);

      await service.save(sampleSnapshot(playerId: CharacterId.omar, money: 200));
      await service.save(sampleSnapshot(playerId: CharacterId.sara, money: 350));

      final omar = await service.load(CharacterId.omar);
      final sara = await service.load(CharacterId.sara);
      final ali = await service.load(CharacterId.ali);

      expect(omar.snapshot!.characters[CharacterId.omar]!.state.money, 200);
      expect(sara.snapshot!.characters[CharacterId.omar]!.state.money, 350);
      expect(ali.hasSnapshot, isFalse);
      expect(SaveService.slotKeyFor(CharacterId.omar), 'low_level.save.v1.omar');
      expect(SaveService.slotKeyFor(CharacterId.sara), 'low_level.save.v1.sara');
      expect(SaveService.slotKeyFor(CharacterId.ali), 'low_level.save.v1.ali');
    });

    test('handles corrupted JSON and unsupported schema gracefully', () async {
      final store = InMemoryKeyValueStore();
      await store.setString(SaveService.slotKeyFor(CharacterId.omar), '{not-valid-json');
      await store.setString(
        SaveService.slotKeyFor(CharacterId.sara),
        '{"schemaVersion": 99, "playerCharacterId": "sara"}',
      );
      final service = SaveService(store);

      final badJson = await service.load(CharacterId.omar);
      expect(badJson.hasSnapshot, isFalse);
      expect(badJson.corruptedError, isNotNull);

      final futureSchema = await service.load(CharacterId.sara);
      expect(futureSchema.hasSnapshot, isFalse);
      expect(futureSchema.corruptedError, isNotNull);

      final summary = await service.loadSummary(CharacterId.omar);
      expect(summary.isCorrupted, isTrue);
    });
  });
}

