/// Pure Dart action metadata, shared meal slots and action execution results.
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

/// Runtime tracking for today's shared meals and plated leftovers.
class SharedMealState {
  SharedMealState({
    this.currentDay = 1,
    this.assignedRunnerId = CharacterId.omar,
    this.activeMealId,
    this.groceriesReady = false,
    Set<CharacterId>? platedFor,
  }) : platedFor = platedFor ?? <CharacterId>{};

  int currentDay;
  CharacterId assignedRunnerId;
  MealSlotId? activeMealId;
  bool groceriesReady;
  final Set<CharacterId> platedFor;

  bool isMealAvailableFor(CharacterId characterId) {
    return activeMealId != null || platedFor.contains(characterId);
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
  });

  final bool success;
  final String message;
  final String? bubbleText;
  final int elapsedMinutes;
  final bool triggeredFaint;
  final bool faintedInPublic;
}

