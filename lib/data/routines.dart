/// Data-driven daily meal schedule and rotating grocery runner helper.
library;

import '../core/action.dart';
import '../core/clock.dart';
import '../core/rules.dart';
import '../core/scheduler.dart';
import '../core/world.dart';

/// Three daily free shared meals: 09:00 AM, 02:30 PM, 07:00 PM (prep 30m prior).
const List<MealSlot> dailyMealSlots = [
  MealSlot(
    id: MealSlotId.breakfast,
    prepMinuteOfDay: 510, // 08:30 AM
    serveMinuteOfDay: 540, // 09:00 AM
    durationMinutes: GameRules.sharedMealDurationMinutes,
    satietyGain: GameRules.sharedMealSatietyGain,
    moodBonusTogether: GameRules.sharedMealMoodTogetherBonus,
  ),
  MealSlot(
    id: MealSlotId.lunch,
    prepMinuteOfDay: 840, // 02:00 PM
    serveMinuteOfDay: 870, // 02:30 PM
    durationMinutes: GameRules.sharedMealDurationMinutes,
    satietyGain: GameRules.sharedMealSatietyGain,
    moodBonusTogether: GameRules.sharedMealMoodTogetherBonus,
  ),
  MealSlot(
    id: MealSlotId.dinner,
    prepMinuteOfDay: 1110, // 06:30 PM
    serveMinuteOfDay: 1140, // 07:00 PM
    durationMinutes: GameRules.sharedMealDurationMinutes,
    satietyGain: GameRules.sharedMealSatietyGain,
    moodBonusTogether: GameRules.sharedMealMoodTogetherBonus,
  ),
];

/// Rotates grocery duty across the three housemates day by day.
CharacterId groceryRunnerForDay(int day) {
  const order = [CharacterId.omar, CharacterId.sara, CharacterId.ali];
  final index = (day - 1) % order.length;
  return order[index < 0 ? 0 : index];
}

/// Schedules the 3 daily meal prep & serve events for [day].
void scheduleMealsForDay(EventScheduler scheduler, int day) {
  final dayBaseMinute = (day - 1) * GameClock.minutesPerDay;
  final runner = groceryRunnerForDay(day);

  for (final slot in dailyMealSlots) {
    scheduler.schedule(
      ScheduledEvent(
        id: 'meal_prep_${day}_${slot.id.name}',
        triggerAtMinute: dayBaseMinute + slot.prepMinuteOfDay,
        type: ScheduledEventType.mealPrep,
        actorId: runner,
        payload: {'meal': slot.id.name},
      ),
    );
    scheduler.schedule(
      ScheduledEvent(
        id: 'meal_start_${day}_${slot.id.name}',
        triggerAtMinute: dayBaseMinute + slot.serveMinuteOfDay,
        type: ScheduledEventType.mealStart,
        actorId: runner,
        payload: {'meal': slot.id.name},
      ),
    );
  }
}

