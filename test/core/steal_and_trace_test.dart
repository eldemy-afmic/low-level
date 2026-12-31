import 'package:com_dmy_low_level/core/character.dart';
import 'package:com_dmy_low_level/core/clock.dart';
import 'package:com_dmy_low_level/core/rng.dart';
import 'package:com_dmy_low_level/core/rules.dart';
import 'package:com_dmy_low_level/core/scheduler.dart';
import 'package:com_dmy_low_level/core/social.dart';
import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/characters.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final defs = {for (final d in allCharacters) d.id: d};

  group('Steal trace chance', () {
    test('uses (10 - stealth) * 10% plus +20% at reputation 0 (capped at 100)', () {
      expect(GameRules.calculateStealTraceChancePercent(stealthTrait: 4, reputation: 50), 60);
      expect(GameRules.calculateStealTraceChancePercent(stealthTrait: 9, reputation: 50), 10);
      expect(GameRules.calculateStealTraceChancePercent(stealthTrait: 4, reputation: 0), 80);
      expect(GameRules.calculateStealTraceChancePercent(stealthTrait: 9, reputation: 0), 30);
      expect(GameRules.calculateStealTraceChancePercent(stealthTrait: 1, reputation: 0), 100);
    });
  });

  group('Immediate catch & unwitnessed theft', () {
    test('victim awake in bedroom interrupts immediately and returns money', () {
      final thief = CharacterState(id: CharacterId.omar, roomId: RoomId.saraBedroom, money: 100, reputation: 50);
      final victim = CharacterState(id: CharacterId.sara, roomId: RoomId.saraBedroom, money: 100);
      final other = CharacterState(id: CharacterId.ali, roomId: RoomId.livingRoom);
      final rel = RelationshipBook();
      final scheduler = EventScheduler();
      final clock = GameClock(totalMinutes: 600);

      final result = GameRules.executeSteal(
        thief: thief,
        thiefDefinition: omarDefinition,
        victim: victim,
        victimDefinition: saraDefinition,
        allCharacters: [thief, victim, other],
        definitions: defs,
        relationships: rel,
        scheduler: scheduler,
        clock: clock,
        currentRoom: saraBedroom,
      );

      expect(result.success, isFalse);
      expect(result.isAlarm, isTrue);
      expect(result.elapsedMinutes, 0);
      expect(thief.money, 100);
      expect(victim.money, 100);
      expect(thief.reputation, 30);
      expect(rel.score(CharacterId.omar, CharacterId.sara), -30);
      expect(scheduler.pending, isEmpty);
      expect(result.message, contains('مسكتك')); // female victim wording
    });

    test('third-party witness awake in room interrupts immediately and penalizes both rels', () {
      final thief = CharacterState(id: CharacterId.ali, roomId: RoomId.omarBedroom, money: 100, reputation: 50);
      final victim = CharacterState(id: CharacterId.omar, roomId: RoomId.livingRoom, money: 100);
      final witness = CharacterState(id: CharacterId.sara, roomId: RoomId.omarBedroom);
      final rel = RelationshipBook();
      final scheduler = EventScheduler();
      final clock = GameClock(totalMinutes: 600);

      final result = GameRules.executeSteal(
        thief: thief,
        thiefDefinition: aliDefinition,
        victim: victim,
        victimDefinition: omarDefinition,
        allCharacters: [thief, victim, witness],
        definitions: defs,
        relationships: rel,
        scheduler: scheduler,
        clock: clock,
        currentRoom: omarBedroom,
      );

      expect(result.success, isFalse);
      expect(result.isAlarm, isTrue);
      expect(thief.money, 100);
      expect(victim.money, 100);
      expect(thief.reputation, 30);
      expect(rel.score(CharacterId.ali, CharacterId.sara), -30);
      expect(rel.score(CharacterId.ali, CharacterId.omar), -30);
      expect(result.message, contains('شافتك')); // female witness wording
    });

    test('unwitnessed theft transfers 50 and schedules trace 2 days later', () {
      final thief = CharacterState(id: CharacterId.ali, roomId: RoomId.omarBedroom, money: 100);
      final victim = CharacterState(id: CharacterId.omar, roomId: RoomId.livingRoom, money: 100);
      final other = CharacterState(id: CharacterId.sara, roomId: RoomId.kitchen);
      final rel = RelationshipBook();
      final scheduler = EventScheduler();
      final clock = GameClock(totalMinutes: 600);

      final result = GameRules.executeSteal(
        thief: thief,
        thiefDefinition: aliDefinition,
        victim: victim,
        victimDefinition: omarDefinition,
        allCharacters: [thief, victim, other],
        definitions: defs,
        relationships: rel,
        scheduler: scheduler,
        clock: clock,
        currentRoom: omarBedroom,
      );

      expect(result.success, isTrue);
      expect(thief.money, 150);
      expect(victim.money, 50);
      expect(clock.totalMinutes, 605);
      expect(scheduler.pending.length, 1);
      final event = scheduler.pending.single;
      expect(event.type, ScheduledEventType.stealTrace);
      expect(event.triggerAtMinute, 600 + 2880);
    });
  });

  group('Delayed trace resolution (deterministic RNG)', () {
    test('traced roll deducts 100 money (clamped >= 0), -20 rep, -30 rel', () {
      final thief = CharacterState(id: CharacterId.omar, money: 80, reputation: 50);
      final rel = RelationshipBook();

      // Omar stealth 4 -> 60% chance; roll 0.59 -> 59 < 60 -> traced!
      final result = GameRules.resolveStealTrace(
        thief: thief,
        thiefDefinition: omarDefinition,
        victimDefinition: saraDefinition,
        relationships: rel,
        rng: FixedRngSource([0.59]),
      );

      expect(result.isAlarm, isTrue);
      expect(thief.money, 0); // clamped from 80 - 100
      expect(thief.reputation, 30);
      expect(rel.score(CharacterId.omar, CharacterId.sara), -30);
      expect(result.message, contains('عرفت')); // female victim wording
    });

    test('safe roll applies zero penalty', () {
      final thief = CharacterState(id: CharacterId.ali, money: 150, reputation: 50);
      final rel = RelationshipBook();

      // Ali stealth 9 -> 10% chance; roll 0.50 -> 50 >= 10 -> safe!
      final result = GameRules.resolveStealTrace(
        thief: thief,
        thiefDefinition: aliDefinition,
        victimDefinition: omarDefinition,
        relationships: rel,
        rng: FixedRngSource([0.50]),
      );

      expect(result.isAlarm, isFalse);
      expect(thief.money, 150);
      expect(thief.reputation, 50);
      expect(rel.score(CharacterId.ali, CharacterId.omar), 0);
    });
  });
}

