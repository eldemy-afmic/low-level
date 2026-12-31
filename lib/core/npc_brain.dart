/// Pure Dart NPC AI state machine sharing the exact same rules as the player.
library;

import 'action.dart';
import 'character.dart';
import 'clock.dart';
import 'rules.dart';
import 'world.dart';

/// Current high-level intention driving an NPC housemate.
enum NpcActivity {
  idle,
  routine,
  urgentSleep,
  urgentEat,
  groceryDuty,
  outsideFetching,
  eatingMeal,
  sleeping,
}

/// Runtime AI state persisted per NPC character.
class NpcRuntimeState {
  NpcRuntimeState({
    required this.characterId,
    this.activity = NpcActivity.idle,
    this.targetRoomId,
    this.targetHotspotId,
    this.isOutside = false,
    this.outsideReturnMinute,
    this.busyRemainingMinutes = 0,
    this.currentRoutineSlot = -1,
  });

  final CharacterId characterId;
  NpcActivity activity;
  RoomId? targetRoomId;
  HotspotId? targetHotspotId;
  bool isOutside;
  int? outsideReturnMinute;
  int busyRemainingMinutes;
  int currentRoutineSlot;

  Map<String, dynamic> toJson() {
    return {
      'characterId': characterId.name,
      'activity': activity.name,
      'targetRoomId': targetRoomId?.name,
      'targetHotspotId': targetHotspotId?.name,
      'isOutside': isOutside,
      'outsideReturnMinute': outsideReturnMinute,
      'busyRemainingMinutes': busyRemainingMinutes,
      'currentRoutineSlot': currentRoutineSlot,
    };
  }

  static NpcRuntimeState fromJson(Map<String, dynamic> json) {
    final charName = json['characterId'];
    final charId = CharacterId.values.firstWhere(
      (c) => c.name == charName,
      orElse: () => CharacterId.omar,
    );
    final actName = json['activity'];
    final act = NpcActivity.values.firstWhere(
      (a) => a.name == actName,
      orElse: () => NpcActivity.idle,
    );

    RoomId? parseRoom(Object? raw) {
      if (raw is! String) return null;
      for (final r in RoomId.values) {
        if (r.name == raw) return r;
      }
      return null;
    }

    HotspotId? parseHotspot(Object? raw) {
      if (raw is! String) return null;
      for (final h in HotspotId.values) {
        if (h.name == raw) return h;
      }
      return null;
    }

    return NpcRuntimeState(
      characterId: charId,
      activity: act,
      targetRoomId: parseRoom(json['targetRoomId']),
      targetHotspotId: parseHotspot(json['targetHotspotId']),
      isOutside: json['isOutside'] == true,
      outsideReturnMinute: (json['outsideReturnMinute'] as num?)?.toInt(),
      busyRemainingMinutes: (json['busyRemainingMinutes'] as num?)?.toInt() ?? 0,
      currentRoutineSlot: (json['currentRoutineSlot'] as num?)?.toInt() ?? -1,
    );
  }
}

/// A single hourly routine directive for an NPC.
class NpcRoutineEntry {
  const NpcRoutineEntry({
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
    required this.roomId,
    this.hotspotId,
    this.preferSleep = false,
  });

  final int startMinuteOfDay;
  final int endMinuteOfDay;
  final RoomId roomId;
  final HotspotId? hotspotId;
  final bool preferSleep;

  bool covers(int minuteOfDay) {
    if (startMinuteOfDay <= endMinuteOfDay) {
      return minuteOfDay >= startMinuteOfDay && minuteOfDay < endMinuteOfDay;
    }
    return minuteOfDay >= startMinuteOfDay || minuteOfDay < endMinuteOfDay;
  }
}

/// Emitted whenever an NPC switches target or performs a visible reaction.
class NpcDecision {
  const NpcDecision({
    this.moveToRoom,
    this.moveToHotspot,
    this.bubbleText,
    this.steppedOutside = false,
    this.returnedWithGroceries = false,
    this.feedbackMessage,
  });

  final RoomId? moveToRoom;
  final HotspotId? moveToHotspot;
  final String? bubbleText;
  final bool steppedOutside;
  final bool returnedWithGroceries;
  final String? feedbackMessage;
}

/// Evaluates NPC behavior priority-by-priority each game minute:
/// 1. Outside grocery trip return
/// 2. Active timed action countdown (sleep / eat)
/// 3. Urgent needs override (low energy -> sleep, low satiety -> snack/plate)
/// 4. Strict grocery duty (when assigned for today's meal)
/// 5. Shared meal time at the dining table
/// 6. Hourly daily routine
class NpcBrain {
  const NpcBrain._();

  static const int urgentEnergyThreshold = 16;
  static const int urgentSatietyThreshold = 20;
  static const int groceryOutsideDurationMinutes = 10;

  static NpcDecision evaluateMinute({
    required CharacterState state,
    required CharacterDefinition definition,
    required NpcRuntimeState npc,
    required GameClock clock,
    required SharedMealState mealState,
    required List<NpcRoutineEntry> routine,
    required SceneDefinition scene,
    bool atTarget = false,
  }) {
    // 1. Currently outside fetching groceries — return with food when timer expires.
    if (npc.isOutside) {
      final returnAt = npc.outsideReturnMinute;
      if (returnAt != null && clock.totalMinutes >= returnAt) {
        npc.isOutside = false;
        npc.outsideReturnMinute = null;
        npc.activity = NpcActivity.idle;
        final mealLabel =
            mealState.pendingGroceryMealId?.arabicLabel ?? 'الوجبة';
        mealState.markGroceriesFetched();
        final returnedWord = definition.isFemale ? 'رجعت' : 'رجع';
        return NpcDecision(
          moveToRoom: RoomId.livingRoom,
          returnedWithGroceries: true,
          bubbleText: 'جبت الأكل!',
          feedbackMessage: '${definition.name} $returnedWord بحاجات $mealLabel!',
        );
      }
      return const NpcDecision();
    }

    // 2. Currently finishing an in-progress action (sleeping/eating).
    if (npc.busyRemainingMinutes > 0) {
      npc.busyRemainingMinutes -= 1;
      if (npc.busyRemainingMinutes == 0) {
        state.isSleeping = false;
        npc.activity = NpcActivity.idle;
      }
      return const NpcDecision();
    }

    // 3. Strict grocery duty — NO replacement allowed!
    if (mealState.assignedRunnerId == state.id &&
        mealState.pendingGroceryMealId != null &&
        !mealState.groceriesReady) {
      if (npc.activity != NpcActivity.groceryDuty) {
        npc.activity = NpcActivity.groceryDuty;
        npc.targetRoomId = RoomId.livingRoom;
        npc.targetHotspotId = HotspotId.livingFrontDoor;
        return NpcDecision(
          moveToRoom: RoomId.livingRoom,
          moveToHotspot: HotspotId.livingFrontDoor,
          bubbleText: definition.isFemale ? 'رايحة أجيب الأكل' : 'رايح أجيب الأكل',
        );
      }
      if (atTarget && state.roomId == RoomId.livingRoom) {
        npc.isOutside = true;
        npc.outsideReturnMinute =
            clock.totalMinutes + groceryOutsideDurationMinutes;
        npc.activity = NpcActivity.outsideFetching;
        npc.targetHotspotId = null;
        return const NpcDecision(steppedOutside: true);
      }
      return const NpcDecision();
    }

    // 4. Urgent energy override -> sleep in own bedroom bed.
    if (state.energy <= urgentEnergyThreshold) {
      final bedHotspot = _bedroomBedFor(state.id, scene);
      if (npc.activity != NpcActivity.urgentSleep) {
        npc.activity = NpcActivity.urgentSleep;
        npc.targetRoomId = definition.bedroomRoomId;
        npc.targetHotspotId = bedHotspot.id;
        return NpcDecision(
          moveToRoom: definition.bedroomRoomId,
          moveToHotspot: bedHotspot.id,
          bubbleText: definition.isFemale ? 'هلكانة! هنام' : 'هلكان! هنام',
        );
      }
      if (atTarget && state.roomId == definition.bedroomRoomId) {
        state.isSleeping = true;
        state.energy = CharacterState.clampStat(
          state.energy + GameRules.sleepEnergyGain,
        );
        npc.busyRemainingMinutes = 25; // keeps NPCs lively instead of stuck for 2 real minutes
        npc.activity = NpcActivity.sleeping;
        return const NpcDecision(bubbleText: 'Zzz...');
      }
      return const NpcDecision();
    }

    // 5. Urgent satiety override -> plated leftover or personal snack.
    if (state.satiety <= urgentSatietyThreshold) {
      if (mealState.platedFor.contains(state.id)) {
        if (npc.activity != NpcActivity.urgentEat) {
          npc.activity = NpcActivity.urgentEat;
          npc.targetRoomId = RoomId.livingRoom;
          npc.targetHotspotId = HotspotId.livingDiningTable;
          return NpcDecision(
            moveToRoom: RoomId.livingRoom,
            moveToHotspot: HotspotId.livingDiningTable,
            bubbleText: definition.isFemale ? 'جعانة أوي!' : 'جعان أوي!',
          );
        }
        if (atTarget && state.roomId == RoomId.livingRoom) {
          mealState.platedFor.remove(state.id);
          state.satiety = CharacterState.clampStat(
            state.satiety + GameRules.sharedMealSatietyGain,
          );
          npc.busyRemainingMinutes = 15;
          npc.activity = NpcActivity.eatingMeal;
          return const NpcDecision(bubbleText: 'يا سلام!');
        }
        return const NpcDecision();
      } else if (state.snacks > 0) {
        if (npc.activity != NpcActivity.urgentEat) {
          npc.activity = NpcActivity.urgentEat;
          npc.targetRoomId = RoomId.kitchen;
          npc.targetHotspotId = HotspotId.kitchenFridge;
          return const NpcDecision(
            moveToRoom: RoomId.kitchen,
            moveToHotspot: HotspotId.kitchenFridge,
            bubbleText: 'هاكل سناك',
          );
        }
        if (atTarget && state.roomId == RoomId.kitchen) {
          state.snacks -= 1;
          state.satiety = CharacterState.clampStat(
            state.satiety + GameRules.eatSnackSatietyGain,
          );
          npc.busyRemainingMinutes = 10;
          npc.activity = NpcActivity.eatingMeal;
          return const NpcDecision(bubbleText: 'يمي!');
        }
        return const NpcDecision();
      }
    }

    // 6. Active shared meal -> head to Dining Table (once per meal).
    if (mealState.activeMealId != null &&
        !mealState.eatenBy.contains(state.id) &&
        state.satiety < 85) {
      if (npc.activity != NpcActivity.eatingMeal) {
        npc.activity = NpcActivity.eatingMeal;
        npc.targetRoomId = RoomId.livingRoom;
        npc.targetHotspotId = HotspotId.livingDiningTable;
        return const NpcDecision(
          moveToRoom: RoomId.livingRoom,
          moveToHotspot: HotspotId.livingDiningTable,
          bubbleText: 'يلا ناكل!',
        );
      }
      if (atTarget && state.roomId == RoomId.livingRoom) {
        mealState.eatenBy.add(state.id);
        state.satiety = CharacterState.clampStat(
          state.satiety + GameRules.sharedMealSatietyGain,
        );
        state.mood = CharacterState.clampStat(
          state.mood + GameRules.sharedMealMoodTogetherBonus,
        );
        npc.busyRemainingMinutes = GameRules.sharedMealDurationMinutes;
        return const NpcDecision(bubbleText: 'تسلم إيدك!');
      }
      return const NpcDecision();
    }

    // 7. Follow hourly routine entry.
    final slotIndex = routine.indexWhere((e) => e.covers(clock.minuteOfDay));
    if (slotIndex != -1 &&
        (slotIndex != npc.currentRoutineSlot ||
            npc.activity == NpcActivity.idle)) {
      npc.currentRoutineSlot = slotIndex;
      npc.activity = NpcActivity.routine;
      final entry = routine[slotIndex];
      final targetRoom = entry.roomId;
      npc.targetRoomId = targetRoom;
      npc.targetHotspotId = entry.hotspotId;
      return NpcDecision(
        moveToRoom: targetRoom,
        moveToHotspot: entry.hotspotId,
        bubbleText: entry.preferSleep ? 'تصبحوا على خير' : null,
      );
    }

    return const NpcDecision();
  }

  static Hotspot _bedroomBedFor(CharacterId id, SceneDefinition scene) {
    return scene.hotspots.firstWhere(
      (h) => h.sleepSpot && h.ownerCharacterId == id,
      orElse: () => scene.hotspots.firstWhere((h) => h.sleepSpot),
    );
  }
}

