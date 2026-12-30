/// Pure Dart gameplay rules: uniform hourly drain, clamping, failures and actions.
library;

import 'action.dart';
import 'character.dart';
import 'clock.dart';
import 'world.dart';

/// Enforces all confirmed gameplay rules with zero Flutter/Flame imports.
class GameRules {
  const GameRules._();

  // --- Uniform hourly drain rates (exact integer numerators out of 60) ---
  static const int satietyDrainPerHour = 5;
  static const int energyDrainPerHour = 4;
  static const int lowNeedMoodDrainPerHour = 5;
  static const int lowNeedThreshold = 20;

  // --- Failure rule constants (confirmed) ---
  static const int faintDurationMinutes = 120;
  static const int faintWakeEnergy = 25;
  static const int faintMoodPenalty = 10;
  static const int faintPublicReputationPenalty = 5;

  // --- Action constants (confirmed) ---
  static const int eatSnackDurationMinutes = 20;
  static const int eatSnackSatietyGain = 40;
  static const int sleepDurationMinutes = 360; // 6 hours
  static const int sleepEnergyGain = 60; // net +36 after 6h * -4 = -24 drain
  static const int workDurationMinutes = 240; // 4 hours
  static const int workMinEnergy = 30;
  static const int workEnergyActionDelta = -14; // total -30 with -16 drain
  static const int baseShopPrice = 20;
  static const int repZeroShopPrice = 25; // +25%
  static const int sharedMealDurationMinutes = 30;
  static const int sharedMealSatietyGain = 50;
  static const int sharedMealMoodTogetherBonus = 5;

  /// Applies uniform hourly drain across [minutes] using exact integer carry
  /// (zero floating-point drift over long sessions or time skips).
  ///
  /// Returns `true` if `energy` hit `0` and the character should faint.
  static bool applyUniformDrain(CharacterState state, int minutes) {
    if (minutes <= 0) return false;

    for (var i = 0; i < minutes; i++) {
      state.satietyDrainCarry += satietyDrainPerHour;
      while (state.satietyDrainCarry >= 60) {
        state.satietyDrainCarry -= 60;
        state.satiety -= 1;
      }

      state.energyDrainCarry += energyDrainPerHour;
      while (state.energyDrainCarry >= 60) {
        state.energyDrainCarry -= 60;
        state.energy -= 1;
      }

      final clampedSatiety = CharacterState.clampStat(state.satiety);
      final clampedEnergy = CharacterState.clampStat(state.energy);
      if (clampedSatiety < lowNeedThreshold || clampedEnergy < lowNeedThreshold) {
        state.moodDrainCarry += lowNeedMoodDrainPerHour;
        while (state.moodDrainCarry >= 60) {
          state.moodDrainCarry -= 60;
          state.mood -= 1;
        }
      }

      state.clampAll();
    }

    return state.energy == 0;
  }

  /// Resolves fainting when `energy == 0`.
  ///
  /// Faints for 2 hours, wakes with `energy = 25`, `mood -10`, and applies
  /// `reputation -5` if fainting outside the character's own bedroom.
  static ActionResult applyFaint({
    required CharacterState state,
    required GameClock clock,
    required RoomDefinition currentRoom,
  }) {
    final inPublic = currentRoom.ownerCharacterId != state.id;
    state.isFainted = true;
    clock.advanceMinutes(faintDurationMinutes);
    state.energy = faintWakeEnergy;
    state.mood -= faintMoodPenalty;
    if (inPublic) {
      state.reputation -= faintPublicReputationPenalty;
    }
    state.isFainted = false;
    state.clampAll();

    return ActionResult(
      success: true,
      elapsedMinutes: faintDurationMinutes,
      triggeredFaint: true,
      faintedInPublic: inPublic,
      bubbleText: 'أغمى عليا!',
      message: inPublic
          ? 'وقعت من التعب قدام الكل! صحيت بعد ساعتين (طاقة 25 · مزاج -10 · سمعة -5)'
          : 'وقعت من التعب! صحيت بعد ساعتين (طاقة 25 · مزاج -10)',
    );
  }

  /// Computes shop price after reputation-0 penalty (`+25%`).
  static int calculateShopPrice(int reputation, {int basePrice = baseShopPrice}) {
    if (reputation == 0) {
      return (basePrice * 1.25).round();
    }
    return basePrice;
  }

  /// Computes Work pay with multiplicative satiety and mood penalties.
  static int calculateWorkPay({
    required int workTrait,
    required int satiety,
    required int mood,
  }) {
    final basePay = 80 + (5 * workTrait);
    final satietyMult = satiety == 0
        ? 0.5
        : (satiety < lowNeedThreshold ? 0.75 : 1.0);
    final moodMult = mood == 0 ? 0.8 : 1.0;
    return (basePay * satietyMult * moodMult).round();
  }

  /// Computes Chat relationship gain (halved when actor `mood == 0`).
  static int calculateChatGain({
    required int charmTrait,
    required int actorMood,
  }) {
    if (actorMood == 0) {
      return (charmTrait / 2).floor();
    }
    return charmTrait;
  }

  /// Executes Work math (energy delta `-14` + 4h drain `-16` = `-30` total).
  static ActionResult executeWork({
    required CharacterState state,
    required CharacterDefinition definition,
    required GameClock clock,
    required RoomDefinition currentRoom,
  }) {
    if (state.energy < workMinEnergy) {
      return const ActionResult(
        success: false,
        bubbleText: 'تعبان أوي',
        message: 'مش قادر أشتغل — محتاج طاقة 30 على الأقل',
      );
    }

    final pay = calculateWorkPay(
      workTrait: definition.work,
      satiety: state.satiety,
      mood: state.mood,
    );
    state.money += pay;
    state.energy += workEnergyActionDelta;
    state.clampAll();

    clock.advanceMinutes(workDurationMinutes);
    final fainted = applyUniformDrain(state, workDurationMinutes);
    if (fainted) {
      return applyFaint(state: state, clock: clock, currentRoom: currentRoom);
    }

    return ActionResult(
      success: true,
      elapsedMinutes: workDurationMinutes,
      bubbleText: '+$pay ج',
      message: 'خلصت شغل! كسبت $pay ج (طاقة -30)',
    );
  }

  /// Executes Eat Snack (`20 min`, `-1` snack, `+40` satiety, then 20m drain).
  static ActionResult executeEatSnack({
    required CharacterState state,
    required GameClock clock,
    required RoomDefinition currentRoom,
  }) {
    if (state.snacks <= 0) {
      return const ActionResult(
        success: false,
        bubbleText: 'مفيش سناكس!',
        message: 'معندكش سناكس دلوقتي — اشتري من المحل أو استنى الوجبة',
      );
    }

    state.snacks -= 1;
    state.satiety += eatSnackSatietyGain;
    state.clampAll();

    clock.advanceMinutes(eatSnackDurationMinutes);
    final fainted = applyUniformDrain(state, eatSnackDurationMinutes);
    if (fainted) {
      return applyFaint(state: state, clock: clock, currentRoom: currentRoom);
    }

    return const ActionResult(
      success: true,
      elapsedMinutes: eatSnackDurationMinutes,
      bubbleText: 'يا سلام!',
      message: 'كلت سناك! (الشبع +40 بعد الخصم الطبيعي)',
    );
  }

  /// Executes Sleep on any `sleepSpot` hotspot at any hour (`6h`, `+60` energy before `-24` drain = `+36` net).
  static ActionResult executeSleep({
    required CharacterState state,
    required GameClock clock,
    required RoomDefinition currentRoom,
    required Hotspot hotspot,
  }) {
    if (!hotspot.sleepSpot) {
      return const ActionResult(
        success: false,
        message: 'المكان ده مينفعش تنام فيه',
      );
    }

    state.isSleeping = true;
    state.energy += sleepEnergyGain;
    state.clampAll();

    clock.advanceMinutes(sleepDurationMinutes);
    final fainted = applyUniformDrain(state, sleepDurationMinutes);
    state.isSleeping = false;
    if (fainted) {
      return applyFaint(state: state, clock: clock, currentRoom: currentRoom);
    }

    return const ActionResult(
      success: true,
      elapsedMinutes: sleepDurationMinutes,
      bubbleText: 'أحلى نومة',
      message: 'نمت 6 ساعات! (الطاقة +36 صافي)',
    );
  }

  /// Executes eating a free daily shared meal or plated leftover (`30 min`, `+50` satiety).
  static ActionResult executeSharedMeal({
    required CharacterState state,
    required GameClock clock,
    required RoomDefinition currentRoom,
    required SharedMealState mealState,
    bool eatingTogether = false,
  }) {
    final hadPlate = mealState.platedFor.contains(state.id);
    final mealReady = mealState.activeMealId != null;

    if (!mealReady && !hadPlate) {
      return const ActionResult(
        success: false,
        bubbleText: 'مفيش أكل لسه',
        message: 'الوجبات المشتركة الساعة 09:00 ص · 02:30 م · 07:00 م',
      );
    }

    final label = mealState.activeMealId?.arabicLabel ?? 'وجبة متشالة';
    if (hadPlate) {
      mealState.platedFor.remove(state.id);
    }

    state.satiety += sharedMealSatietyGain;
    if (eatingTogether) {
      state.mood += sharedMealMoodTogetherBonus;
    }
    state.clampAll();

    clock.advanceMinutes(sharedMealDurationMinutes);
    final fainted = applyUniformDrain(state, sharedMealDurationMinutes);
    if (fainted) {
      return applyFaint(state: state, clock: clock, currentRoom: currentRoom);
    }

    return ActionResult(
      success: true,
      elapsedMinutes: sharedMealDurationMinutes,
      bubbleText: 'تسلم إيدك!',
      message: hadPlate
          ? 'كلت $label من الطبق المتشال! (الشبع +50)'
          : 'كلت $label! (الشبع +50)',
    );
  }
}
