/// Pure Dart action metadata, shared meal slots and strict grocery-duty state.
library;

import 'world.dart';

/// Identifies one of the three daily shared main meals.
enum MealSlotId {
  breakfast('الفطار'),
  lunch('الغدا'),
  dinner('العشا');

  const MealSlotId(this.arabicLabel);

  final String arabicLabel;
}

/// Static definition of a daily free shared meal.
class MealSlot {
  const MealSlot({
    required this.id,
    required this.prepMinuteOfDay,
    required this.serveMinuteOfDay,
    required this.durationMinutes,
    required this.satietyGain,
    required this.moodBonusTogether,
  });

  final MealSlotId id;
  final int prepMinuteOfDay;
  final int serveMinuteOfDay;
  final int durationMinutes;
  final int satietyGain;
  final int moodBonusTogether;
}

/// Runtime tracking for today's shared meals, strict grocery duty and leftovers.
class SharedMealState {
  SharedMealState({
    this.currentDay = 1,
    this.assignedRunnerId = CharacterId.omar,
    this.activeMealId,
    this.pendingGroceryMealId,
    this.groceryDeadlineMinute,
    this.groceryAlarmFired = false,
    this.groceriesReady = false,
    this.lastMealCancelled = false,
    Set<CharacterId>? platedFor,
    Set<CharacterId>? eatenBy,
  }) : platedFor = platedFor ?? <CharacterId>{},
       eatenBy = eatenBy ?? <CharacterId>{};

  int currentDay;
  CharacterId assignedRunnerId;
  MealSlotId? activeMealId;

  /// Set 30 min before mealtime; cleared once groceries are fetched or meal is missed.
  MealSlotId? pendingGroceryMealId;

  /// Minute when the 15-minute grace window expires (triggers alarm + penalty + auto-walk).
  int? groceryDeadlineMinute;

  bool groceryAlarmFired;
  bool groceriesReady;
  bool lastMealCancelled;
  final Set<CharacterId> platedFor;
  final Set<CharacterId> eatenBy;

  bool isMealAvailableFor(CharacterId characterId) {
    return platedFor.contains(characterId) ||
        (activeMealId != null && !eatenBy.contains(characterId));
  }

  void startMeal(MealSlotId mealId) {
    activeMealId = mealId;
    eatenBy.clear();
    lastMealCancelled = false;
  }

  void beginGroceryDuty(MealSlotId mealId, int prepMinute, int graceMinutes) {
    pendingGroceryMealId = mealId;
    groceryDeadlineMinute = prepMinute + graceMinutes;
    groceryAlarmFired = false;
    groceriesReady = false;
    lastMealCancelled = false;
  }

  void markGroceriesFetched() {
    groceriesReady = true;
    pendingGroceryMealId = null;
    groceryDeadlineMinute = null;
    groceryAlarmFired = false;
  }

  void cancelMissedMeal() {
    activeMealId = null;
    eatenBy.clear();
    pendingGroceryMealId = null;
    groceryDeadlineMinute = null;
    groceryAlarmFired = false;
    groceriesReady = false;
    lastMealCancelled = true;
  }

  Map<String, dynamic> toJson() {
    return {
      'currentDay': currentDay,
      'assignedRunnerId': assignedRunnerId.name,
      'activeMealId': activeMealId?.name,
      'pendingGroceryMealId': pendingGroceryMealId?.name,
      'groceryDeadlineMinute': groceryDeadlineMinute,
      'groceryAlarmFired': groceryAlarmFired,
      'groceriesReady': groceriesReady,
      'lastMealCancelled': lastMealCancelled,
      'platedFor': platedFor.map((id) => id.name).toList(),
      'eatenBy': eatenBy.map((id) => id.name).toList(),
    };
  }

  static SharedMealState fromJson(Map<String, dynamic> json) {
    CharacterId parseChar(Object? raw, CharacterId fallback) {
      return CharacterId.values.firstWhere(
        (c) => c.name == raw,
        orElse: () => fallback,
      );
    }

    MealSlotId? parseMeal(Object? raw) {
      if (raw is! String) return null;
      for (final slot in MealSlotId.values) {
        if (slot.name == raw) return slot;
      }
      return null;
    }

    final plated = <CharacterId>{};
    if (json['platedFor'] is List) {
      for (final item in json['platedFor'] as List) {
        if (item is String) {
          for (final c in CharacterId.values) {
            if (c.name == item) plated.add(c);
          }
        }
      }
    }

    final eaten = <CharacterId>{};
    if (json['eatenBy'] is List) {
      for (final item in json['eatenBy'] as List) {
        if (item is String) {
          for (final c in CharacterId.values) {
            if (c.name == item) eaten.add(c);
          }
        }
      }
    }

    return SharedMealState(
      currentDay: (json['currentDay'] as num?)?.toInt() ?? 1,
      assignedRunnerId: parseChar(json['assignedRunnerId'], CharacterId.omar),
      activeMealId: parseMeal(json['activeMealId']),
      pendingGroceryMealId: parseMeal(json['pendingGroceryMealId']),
      groceryDeadlineMinute: (json['groceryDeadlineMinute'] as num?)?.toInt(),
      groceryAlarmFired: json['groceryAlarmFired'] == true,
      groceriesReady: json['groceriesReady'] == true,
      lastMealCancelled: json['lastMealCancelled'] == true,
      platedFor: plated,
      eatenBy: eaten,
    );
  }
}

/// Static metadata driving validation, labels and timing of each action.
class ActionDefinition {
  const ActionDefinition({
    required this.id,
    required this.label,
    required this.durationMinutes,
    this.energyCostRequirement = 0,
    this.requiresSnack = false,
  });

  final ActionId id;
  final String label;
  final int durationMinutes;
  final int energyCostRequirement;
  final bool requiresSnack;
}

/// Outcome returned after attempting or executing an action in pure Dart.
class ActionResult {
  const ActionResult({
    required this.success,
    required this.message,
    this.bubbleText,
    this.elapsedMinutes = 0,
    this.triggeredFaint = false,
    this.faintedInPublic = false,
    this.isAlarm = false,
    this.targetBubbleText,
    this.relationshipDelta = 0,
  });

  final bool success;
  final String message;
  final String? bubbleText;
  final String? targetBubbleText;
  final int elapsedMinutes;
  final bool triggeredFaint;
  final bool faintedInPublic;
  final bool isAlarm;
  final int relationshipDelta;
}
