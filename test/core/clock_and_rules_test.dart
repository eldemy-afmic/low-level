import 'package:com_dmy_low_level/core/action.dart';
import 'package:com_dmy_low_level/core/character.dart';
import 'package:com_dmy_low_level/core/clock.dart';
import 'package:com_dmy_low_level/core/rules.dart';
import 'package:com_dmy_low_level/core/scheduler.dart';
import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/characters.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:com_dmy_low_level/data/routines.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameClock', () {
    test('starts at Day 1, 06:00 AM and formats Arabic 12-hour AM/PM', () {
      final clock = GameClock();
      expect(clock.day, 1);
      expect(clock.formatArabic(), 'اليوم 1 · 06:00 ص');
      expect(clock.formatEnglish(), 'Day 1 · 06:00 AM');
    });

    test('handles midnight, noon, meal times and day rollover', () {
      expect(GameClock(totalMinutes: 0).formatArabic(), 'اليوم 1 · 12:00 ص');
      expect(GameClock(totalMinutes: 540).formatArabic(), 'اليوم 1 · 09:00 ص');
      expect(GameClock(totalMinutes: 720).formatArabic(), 'اليوم 1 · 12:00 م');
      expect(GameClock(totalMinutes: 870).formatArabic(), 'اليوم 1 · 02:30 م');
      expect(GameClock(totalMinutes: 1140).formatArabic(), 'اليوم 1 · 07:00 م');
      expect(GameClock(totalMinutes: 1439).formatArabic(), 'اليوم 1 · 11:59 م');
      expect(GameClock(totalMinutes: 1440).formatArabic(), 'اليوم 2 · 12:00 ص');
    });
  });

  group('Uniform drain & clamping', () {
    test('drains satiety -5/h and energy -4/h without mood loss when >= 20', () {
      final state = CharacterState(id: CharacterId.omar);
      final fainted = GameRules.applyUniformDrain(state, 60);

      expect(fainted, isFalse);
      expect(state.satiety, 65);
      expect(state.energy, 76);
      expect(state.mood, 60);
    });

    test('drains mood -5/h when energy or satiety is below 20', () {
      final state = CharacterState(
        id: CharacterId.omar,
        energy: 18,
        satiety: 60,
        mood: 60,
      );
      GameRules.applyUniformDrain(state, 60);

      expect(state.mood, 55);
      expect(state.energy, 14);
      expect(state.satiety, 55);
    });

    test('clamps stats strictly inside bounds', () {
      final state = CharacterState(
        id: CharacterId.omar,
        energy: 999,
        satiety: -50,
        mood: 120,
        reputation: -10,
        money: -200,
      );
      expect(state.energy, 100);
      expect(state.satiety, 0);
      expect(state.mood, 100);
      expect(state.reputation, 0);
      expect(state.money, 0);
    });
  });

  group('Confirmed actions & state-specific failures', () {
    test('Work yields +120 money and -30 energy total for Omar', () {
      final state = CharacterState(id: CharacterId.omar);
      final clock = GameClock();
      final result = GameRules.executeWork(
        state: state,
        definition: omarDefinition,
        clock: clock,
        currentRoom: livingRoom,
      );

      expect(result.success, isTrue);
      expect(state.money, 220); // 100 + (80 + 5*8)
      expect(state.energy, 50); // 80 - 14 - 16
      expect(clock.totalMinutes, GameClock.defaultStartMinutes + 240);
    });

    test('Work pay penalties stack multiplicatively', () {
      // Omar base = 120. satiety 0 -> *0.5 = 60. mood 0 -> *0.8 = 48.
      expect(
        GameRules.calculateWorkPay(workTrait: 8, satiety: 0, mood: 0),
        48,
      );
      // satiety < 20 -> *0.75 = 90.
      expect(
        GameRules.calculateWorkPay(workTrait: 8, satiety: 15, mood: 50),
        90,
      );
    });

    test('Sleep gives +36 net energy at any hour on any sleepSpot', () {
      final state = CharacterState(id: CharacterId.omar, energy: 20);
      final clock = GameClock(totalMinutes: 840); // 02:00 PM
      final bed = houseScene.hotspotById(HotspotId.omarBed);

      final result = GameRules.executeSleep(
        state: state,
        clock: clock,
        currentRoom: omarBedroom,
        hotspot: bed,
      );

      expect(result.success, isTrue);
      expect(state.energy, 56); // 20 + 60 - 24
      expect(clock.totalMinutes, 840 + 360);
    });

    test('Eat Snack consumes 1 snack and adds +40 satiety minus 20m drain', () {
      final state = CharacterState(id: CharacterId.omar, satiety: 30, snacks: 1);
      final clock = GameClock();
      final result = GameRules.executeEatSnack(
        state: state,
        clock: clock,
        currentRoom: kitchenRoom,
      );

      expect(result.success, isTrue);
      expect(state.snacks, 0);
      expect(state.satiety, 69); // 30 + 40 - floor(20 * 5/60 = 1.66)
      expect(clock.totalMinutes, GameClock.defaultStartMinutes + 20);

      final empty = GameRules.executeEatSnack(
        state: state,
        clock: clock,
        currentRoom: kitchenRoom,
      );
      expect(empty.success, isFalse);
    });

    test('Faint in public applies reputation -5; own bedroom does not', () {
      final publicState = CharacterState(
        id: CharacterId.omar,
        energy: 0,
        mood: 50,
        reputation: 50,
      );
      final publicResult = GameRules.applyFaint(
        state: publicState,
        clock: GameClock(),
        currentRoom: livingRoom,
      );
      expect(publicResult.faintedInPublic, isTrue);
      expect(publicState.energy, 25);
      expect(publicState.mood, 40);
      expect(publicState.reputation, 45);

      final privateState = CharacterState(
        id: CharacterId.omar,
        energy: 0,
        mood: 50,
        reputation: 50,
      );
      final privateResult = GameRules.applyFaint(
        state: privateState,
        clock: GameClock(),
        currentRoom: omarBedroom,
      );
      expect(privateResult.faintedInPublic, isFalse);
      expect(privateState.energy, 25);
      expect(privateState.mood, 40);
      expect(privateState.reputation, 50);
    });

    test('mood 0 halves Chat gain and reputation 0 raises shop price to 25', () {
      expect(GameRules.calculateChatGain(charmTrait: 9, actorMood: 0), 4);
      expect(GameRules.calculateChatGain(charmTrait: 9, actorMood: 50), 9);
      expect(GameRules.calculateShopPrice(50), 20);
      expect(GameRules.calculateShopPrice(0), 25);
    });
  });

  group('Shared meal rotation & scheduler', () {
    test('rotates grocery runner each day across Omar, Sara and Ali', () {
      expect(groceryRunnerForDay(1), CharacterId.omar);
      expect(groceryRunnerForDay(2), CharacterId.sara);
      expect(groceryRunnerForDay(3), CharacterId.ali);
      expect(groceryRunnerForDay(4), CharacterId.omar);
    });

    test('schedules 3 daily prep & serve events and drains due events in order', () {
      final scheduler = EventScheduler();
      scheduleMealsForDay(scheduler, 1);
      expect(scheduler.pending.length, 6);

      final early = scheduler.drainDue(509);
      expect(early, isEmpty);

      final prep = scheduler.drainDue(510);
      expect(prep.single.type, ScheduledEventType.mealPrep);
      expect(prep.single.actorId, CharacterId.omar);
    });

    test('eats plated leftover meal when saved for busy character', () {
      final mealState = SharedMealState(
        platedFor: {CharacterId.omar},
      );
      final state = CharacterState(id: CharacterId.omar, satiety: 30);
      final clock = GameClock();

      final result = GameRules.executeSharedMeal(
        state: state,
        clock: clock,
        currentRoom: livingRoom,
        mealState: mealState,
      );

      expect(result.success, isTrue);
      expect(mealState.platedFor, isEmpty);
      expect(state.satiety, 78); // 30 + 50 - floor(30 * 5/60 = 2.5)
    });

    test('each character can eat only once per shared meal until next meal starts', () {
      final mealState = SharedMealState();
      mealState.startMeal(MealSlotId.breakfast);

      final state = CharacterState(id: CharacterId.omar, satiety: 30);
      final clock = GameClock(totalMinutes: 540);

      final first = GameRules.executeSharedMeal(
        state: state,
        clock: clock,
        currentRoom: livingRoom,
        mealState: mealState,
      );
      expect(first.success, isTrue);
      expect(mealState.isMealAvailableFor(CharacterId.omar), isFalse);

      // Trying to eat the same meal again is rejected.
      final second = GameRules.executeSharedMeal(
        state: state,
        clock: clock,
        currentRoom: livingRoom,
        mealState: mealState,
      );
      expect(second.success, isFalse);

      // Starting the next meal (lunch) makes food available again.
      mealState.startMeal(MealSlotId.lunch);
      expect(mealState.isMealAvailableFor(CharacterId.omar), isTrue);
    });
  });
}

