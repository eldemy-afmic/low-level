import 'package:com_dmy_low_level/core/action.dart';
import 'package:com_dmy_low_level/core/character.dart';
import 'package:com_dmy_low_level/core/clock.dart';
import 'package:com_dmy_low_level/core/npc_brain.dart';
import 'package:com_dmy_low_level/core/rules.dart';
import 'package:com_dmy_low_level/core/social.dart';
import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/characters.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:com_dmy_low_level/data/routines.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Chat & RelationshipBook', () {
    test('grants mutual actor charm gain and enforces 60m pair cooldown', () {
      final relationships = RelationshipBook();
      final clock = GameClock();
      final sara = CharacterState(id: CharacterId.sara, roomId: RoomId.livingRoom);
      final omar = CharacterState(id: CharacterId.omar, roomId: RoomId.livingRoom);
      final ali = CharacterState(id: CharacterId.ali, roomId: RoomId.livingRoom);

      // Sara (charm 9) chats with Omar.
      final first = GameRules.executeChat(
        actor: sara,
        actorDefinition: saraDefinition,
        target: omar,
        targetDefinition: omarDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(first.success, isTrue);
      expect(first.relationshipDelta, 9);
      expect(relationships.score(CharacterId.sara, CharacterId.omar), 9);
      expect(relationships.score(CharacterId.omar, CharacterId.sara), 9);
      expect(sara.mood, 70); // 60 + 10

      // Repeat with Omar before 60m cooldown expires is blocked.
      final blocked = GameRules.executeChat(
        actor: sara,
        actorDefinition: saraDefinition,
        target: omar,
        targetDefinition: omarDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(blocked.success, isFalse);

      // Chatting with Ali during Omar's cooldown still works!
      final thirdParty = GameRules.executeChat(
        actor: sara,
        actorDefinition: saraDefinition,
        target: ali,
        targetDefinition: aliDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(thirdParty.success, isTrue);
      expect(relationships.score(CharacterId.sara, CharacterId.ali), 9);

      // Advance past 60m cooldown from the first chat.
      clock.advanceMinutes(60);
      final again = GameRules.executeChat(
        actor: sara,
        actorDefinition: saraDefinition,
        target: omar,
        targetDefinition: omarDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(again.success, isTrue);
      expect(relationships.score(CharacterId.sara, CharacterId.omar), 18);
    });

    test('halves relationship gain when actor mood is 0', () {
      final relationships = RelationshipBook();
      final clock = GameClock();
      final sara = CharacterState(
        id: CharacterId.sara,
        mood: 0,
        roomId: RoomId.livingRoom,
      );
      final omar = CharacterState(id: CharacterId.omar, roomId: RoomId.livingRoom);

      final result = GameRules.executeChat(
        actor: sara,
        actorDefinition: saraDefinition,
        target: omar,
        targetDefinition: omarDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(result.success, isTrue);
      expect(result.relationshipDelta, 4); // floor(9 / 2)
    });

    test('uses gendered Egyptian Arabic chat text for male <-> female vs male <-> male', () {
      final relationships = RelationshipBook();
      final clock = GameClock();
      final abuAli = CharacterState(id: CharacterId.omar, roomId: RoomId.livingRoom);
      final bakriya = CharacterState(id: CharacterId.sara, roomId: RoomId.livingRoom);
      final seif = CharacterState(id: CharacterId.ali, roomId: RoomId.livingRoom);

      final mToF = GameRules.executeChat(
        actor: abuAli,
        actorDefinition: omarDefinition,
        target: bakriya,
        targetDefinition: saraDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(mToF.bubbleText, contains('منورة'));
      expect(mToF.targetBubbleText, contains('منور'));

      final fToM = GameRules.executeChat(
        actor: bakriya,
        actorDefinition: saraDefinition,
        target: seif,
        targetDefinition: aliDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(fToM.bubbleText, contains('منور'));
      expect(fToM.targetBubbleText, contains('أهلاً بيكي'));

      final mToM = GameRules.executeChat(
        actor: abuAli,
        actorDefinition: omarDefinition,
        target: seif,
        targetDefinition: aliDefinition,
        relationships: relationships,
        clock: clock,
        currentRoom: livingRoom,
      );
      expect(mToM.bubbleText, contains('صاحبي'));
    });
  });

  group('Strict grocery duty & third-party witness prep', () {
    test('late penalty reduces reputation and mood and flags alarm', () {
      final omar = CharacterState(id: CharacterId.omar, reputation: 50, mood: 60);
      final alarm = GameRules.applyGroceryLatePenalty(
        runner: omar,
        runnerDefinition: omarDefinition,
        mealId: MealSlotId.breakfast,
      );
      expect(alarm.isAlarm, isTrue);
      expect(omar.reputation, 45);
      expect(omar.mood, 55);
    });

    test('cancelMissedMeal clears meal and leaves no food ready', () {
      final mealState = SharedMealState();
      mealState.beginGroceryDuty(MealSlotId.breakfast, 510, 15);
      expect(mealState.groceryDeadlineMinute, 525);
      expect(mealState.groceriesReady, isFalse);

      mealState.cancelMissedMeal();
      expect(mealState.activeMealId, isNull);
      expect(mealState.lastMealCancelled, isTrue);
      expect(mealState.pendingGroceryMealId, isNull);
    });

    test('third-party witness catch drops rep -20 and both relationships -30', () {
      final rel = RelationshipBook();
      final ali = CharacterState(id: CharacterId.ali, reputation: 50);

      final result = GameRules.applyThirdPartyWitnessCatch(
        thief: ali,
        witnessId: CharacterId.sara,
        victimId: CharacterId.omar,
        relationships: rel,
      );
      expect(result.isAlarm, isTrue);
      expect(ali.reputation, 30);
      expect(rel.score(CharacterId.ali, CharacterId.sara), -30);
      expect(rel.score(CharacterId.ali, CharacterId.omar), -30);
    });
  });

  group('NpcBrain', () {
    test('prioritizes urgent sleep in own bedroom when energy is low', () {
      final sara = CharacterState(
        id: CharacterId.sara,
        energy: 12,
        roomId: RoomId.livingRoom,
      );
      final npc = NpcRuntimeState(characterId: CharacterId.sara);
      final decision = NpcBrain.evaluateMinute(
        state: sara,
        definition: saraDefinition,
        npc: npc,
        clock: GameClock(totalMinutes: 600),
        mealState: SharedMealState(assignedRunnerId: CharacterId.omar),
        routine: routineForCharacter(CharacterId.sara, RoomId.saraBedroom),
        scene: houseScene,
      );

      expect(npc.activity, NpcActivity.urgentSleep);
      expect(decision.moveToRoom, RoomId.saraBedroom);
      expect(decision.moveToHotspot, HotspotId.saraBed);
    });

    test('assigned NPC fetches groceries through front door and returns', () {
      final sara = CharacterState(
        id: CharacterId.sara,
        roomId: RoomId.livingRoom,
      );
      final npc = NpcRuntimeState(characterId: CharacterId.sara);
      final mealState = SharedMealState(assignedRunnerId: CharacterId.sara);
      mealState.beginGroceryDuty(MealSlotId.breakfast, 510, 15);
      final clock = GameClock(totalMinutes: 510);

      final goDoor = NpcBrain.evaluateMinute(
        state: sara,
        definition: saraDefinition,
        npc: npc,
        clock: clock,
        mealState: mealState,
        routine: routineForCharacter(CharacterId.sara, RoomId.saraBedroom),
        scene: houseScene,
      );
      expect(goDoor.moveToHotspot, HotspotId.livingFrontDoor);

      // Arrives at front door -> steps outside.
      final exit = NpcBrain.evaluateMinute(
        state: sara,
        definition: saraDefinition,
        npc: npc,
        clock: clock,
        mealState: mealState,
        routine: routineForCharacter(CharacterId.sara, RoomId.saraBedroom),
        scene: houseScene,
        atTarget: true,
      );
      expect(exit.steppedOutside, isTrue);
      expect(npc.isOutside, isTrue);

      // Returns 10 minutes later with groceries ready!
      clock.advanceMinutes(NpcBrain.groceryOutsideDurationMinutes);
      final returned = NpcBrain.evaluateMinute(
        state: sara,
        definition: saraDefinition,
        npc: npc,
        clock: clock,
        mealState: mealState,
        routine: routineForCharacter(CharacterId.sara, RoomId.saraBedroom),
        scene: houseScene,
      );
      expect(returned.returnedWithGroceries, isTrue);
      expect(mealState.groceriesReady, isTrue);
    });
  });
}

