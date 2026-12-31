/// Pure Dart gameplay rules: uniform hourly drain, clamping, failures and actions.
library;

import 'action.dart';
import 'character.dart';
import 'clock.dart';
import 'rng.dart';
import 'scheduler.dart';
import 'social.dart';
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
  static const int chatDurationMinutes = 15;
  static const int chatMoodGain = 10;
  static const int chatCooldownMinutes = 60;
  static const int groceryGraceMinutes = 15;
  static const int groceryLateRepPenalty = 5;
  static const int groceryLateMoodPenalty = 5;
  static const int stealCatchRelationshipPenalty = -30;
  static const int stealCatchReputationPenalty = -20;
  static const int stealAmount = 50;
  static const int stealDurationMinutes = 5;
  static const int stealTraceDelayMinutes = 2 * GameClock.minutesPerDay; // 2880 min
  static const int stealTraceMoneyPenalty = 100;
  static const int repZeroExtraTracePercent = 20;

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
    final mealReady =
        mealState.activeMealId != null &&
        !mealState.eatenBy.contains(state.id);

    if (!mealReady && !hadPlate) {
      final alreadyAte =
          mealState.activeMealId != null &&
          mealState.eatenBy.contains(state.id);
      return ActionResult(
        success: false,
        bubbleText: alreadyAte ? 'شبعت خلاص!' : 'مفيش أكل لسه',
        message: alreadyAte
            ? 'أنت أكلت الوجبة دي خلاص — استنى الوجبة الجاية!'
            : 'الوجبات المشتركة الساعة 09:00 ص · 02:30 م · 07:00 م',
      );
    }

    final label = mealState.activeMealId?.arabicLabel ?? 'وجبة متشالة';
    if (hadPlate) {
      mealState.platedFor.remove(state.id);
    }
    if (mealState.activeMealId != null) {
      mealState.eatenBy.add(state.id);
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

  /// Executes Chat between [actor] and [target] in the same room.
  ///
  /// Both gain the **actor's `charm`** (halved when actor `mood == 0`),
  /// actor gets `mood +10`, and the pair enters a 60-minute cooldown.
  static ActionResult executeChat({
    required CharacterState actor,
    required CharacterDefinition actorDefinition,
    required CharacterState target,
    required CharacterDefinition targetDefinition,
    required RelationshipBook relationships,
    required GameClock clock,
    required RoomDefinition currentRoom,
  }) {
    if (actor.id == target.id) {
      return const ActionResult(
        success: false,
        message: 'مينفعش تدردش مع نفسك!',
      );
    }
    if (actor.roomId != target.roomId) {
      return ActionResult(
        success: false,
        message: '${targetDefinition.name} مش في نفس الأوضة دلوقتي',
      );
    }

    final remaining = relationships.chatCooldownRemaining(
      actor.id,
      target.id,
      clock.totalMinutes,
    );
    if (remaining > 0) {
      return ActionResult(
        success: false,
        bubbleText: 'لسه مرغيّين!',
        message: 'استنى $remaining دقيقة قبل ما تدردش مع ${targetDefinition.name} تاني',
      );
    }

    // Compute gain before adding mood +10 so mood == 0 genuinely halves gain.
    final relGain = calculateChatGain(
      charmTrait: actorDefinition.charm,
      actorMood: actor.mood,
    );
    actor.mood += chatMoodGain;
    actor.clampAll();

    final newScore = relationships.addMutual(actor.id, target.id, relGain);
    relationships.markChatted(
      actor.id,
      target.id,
      clock.totalMinutes,
      chatCooldownMinutes,
    );

    clock.advanceMinutes(chatDurationMinutes);
    final fainted = applyUniformDrain(actor, chatDurationMinutes);
    if (fainted) {
      return applyFaint(state: actor, clock: clock, currentRoom: currentRoom);
    }

    final actorFemale = actorDefinition.isFemale;
    final targetFemale = targetDefinition.isFemale;
    final String actorBubble;
    final String targetBubble;

    if (actorFemale && targetFemale) {
      actorBubble = 'إزيك يا قمر؟';
      targetBubble = 'منورة يا ${actorDefinition.name}!';
    } else if (actorFemale && !targetFemale) {
      actorBubble = 'إزيك يا ${targetDefinition.name}؟ منور!';
      targetBubble = 'أهلاً بيكي يا ${actorDefinition.name}! منورة';
    } else if (!actorFemale && targetFemale) {
      actorBubble = 'إزيك يا ${targetDefinition.name}؟ منورة!';
      targetBubble = 'أهلاً بيك يا ${actorDefinition.name}! منور';
    } else {
      actorBubble = 'أحلى قعدة يا صاحبي!';
      targetBubble = 'منور يا ${actorDefinition.name}!';
    }

    return ActionResult(
      success: true,
      elapsedMinutes: chatDurationMinutes,
      relationshipDelta: relGain,
      bubbleText: actorBubble,
      targetBubbleText: targetBubble,
      message:
          'دردشت مع ${targetDefinition.name}! (المزاج +10 · العلاقة +$relGain ← $newScore)',
    );
  }

  /// Applies penalty when a character misses the 15-minute grocery departure grace window.
  static ActionResult applyGroceryLatePenalty({
    required CharacterState runner,
    required CharacterDefinition runnerDefinition,
    required MealSlotId mealId,
  }) {
    runner.reputation -= groceryLateRepPenalty;
    runner.mood -= groceryLateMoodPenalty;
    runner.clampAll();

    final lateWord = runnerDefinition.isFemale ? 'اتأخرت' : 'اتأخر';
    final goingWord = runnerDefinition.isFemale ? 'رايحة' : 'رايح';
    final forcedWord = runnerDefinition.isFemale ? 'غصب عنها' : 'غصب عنه';
    return ActionResult(
      success: true,
      isAlarm: true,
      bubbleText: 'يا لهوي! اتأخرت!',
      message:
          'إنذار! ${runnerDefinition.name} $lateWord على حاجات ${mealId.arabicLabel} (سمعة -$groceryLateRepPenalty · مزاج -$groceryLateMoodPenalty) — $goingWord عالباب $forcedWord!',
    );
  }

  /// Phase 6 prep helper: third-party witness catch drops `-30` with the witness
  /// immediately, `-30` with the victim once informed, and `-20` thief reputation.
  static ActionResult applyThirdPartyWitnessCatch({
    required CharacterState thief,
    required CharacterId witnessId,
    required CharacterId victimId,
    required RelationshipBook relationships,
    bool victimInformed = true,
  }) {
    thief.reputation += stealCatchReputationPenalty;
    thief.clampAll();
    relationships.addMutual(thief.id, witnessId, stealCatchRelationshipPenalty);
    if (victimInformed && victimId != witnessId) {
      relationships.addMutual(thief.id, victimId, stealCatchRelationshipPenalty);
    }

    return ActionResult(
      success: true,
      isAlarm: true,
      bubbleText: 'متمسكت!',
      message: victimInformed
          ? 'اتمسكت! سمعة -20 · العلاقة مع الشاهد -30 ومع الضحية -30'
          : 'الشاهد شافك! سمعة -20 · العلاقة مع الشاهد -30',
    );
  }

  /// Calculates delayed trace percentage `(10 - stealth) * 10%`,
  /// plus `+20%` when [reputation] is `0` (capped at `100%`).
  static int calculateStealTraceChancePercent({
    required int stealthTrait,
    required int reputation,
  }) {
    final base = ((10 - stealthTrait) * 10).clamp(0, 100);
    final bonus = reputation == 0 ? repZeroExtraTracePercent : 0;
    return (base + bonus).clamp(0, 100).toInt();
  }

  /// Executes stealing `50` from [victim] inside [victim]'s bedroom.
  ///
  /// - If the **victim** is in the room and awake: immediate interrupt (`0 min`),
  ///   money returned, `reputation -20`, victim relationship `-30`.
  /// - If a **third-party witness** is in the room and awake: immediate interrupt
  ///   (`0 min`), money returned, `reputation -20`, `-30` with witness and `-30`
  ///   with victim.
  /// - Otherwise (unwitnessed): thief takes `50`, waits `5 min`, and schedules
  ///   a `stealTrace` event exactly 2 game days (`2880 min`) later.
  static ActionResult executeSteal({
    required CharacterState thief,
    required CharacterDefinition thiefDefinition,
    required CharacterState victim,
    required CharacterDefinition victimDefinition,
    required Iterable<CharacterState> allCharacters,
    required Map<CharacterId, CharacterDefinition> definitions,
    required RelationshipBook relationships,
    required EventScheduler scheduler,
    required GameClock clock,
    required RoomDefinition currentRoom,
  }) {
    if (thief.id == victim.id) {
      return const ActionResult(
        success: false,
        message: 'مينفعش تسرق نفسك!',
      );
    }
    if (currentRoom.ownerCharacterId != victim.id) {
      return const ActionResult(
        success: false,
        message: 'السرقة بتحصل من أوضة صاحب الحاجة بس',
      );
    }
    if (victim.money < stealAmount) {
      final pronoun = victimDefinition.isFemale ? 'معاهاش' : 'معاهوش';
      return ActionResult(
        success: false,
        bubbleText: 'مفيش فلوس!',
        message: '${victimDefinition.name} $pronoun $stealAmount ج عشان تسرقهم',
      );
    }

    // Immediate catch by victim (awake in room).
    final victimAwakeHere =
        victim.roomId == currentRoom.id && !victim.isSleeping && !victim.isFainted;
    if (victimAwakeHere) {
      thief.reputation += stealCatchReputationPenalty;
      thief.clampAll();
      relationships.addMutual(
        thief.id,
        victim.id,
        stealCatchRelationshipPenalty,
      );
      final caughtWord = victimDefinition.isFemale ? 'مسكتك' : 'مسكك';
      return ActionResult(
        success: false,
        isAlarm: true,
        bubbleText: 'يا لهوي!',
        targetBubbleText: 'بتعمل إيه هنا؟! حرامي!',
        message:
            'انكشفت فورًا! ${victimDefinition.name} $caughtWord والفلوس رجعت (سمعة -20 · علاقة -30)',
      );
    }

    // Immediate catch by any awake third-party witness in the room.
    for (final other in allCharacters) {
      if (other.id == thief.id || other.id == victim.id) continue;
      final awakeHere =
          other.roomId == currentRoom.id && !other.isSleeping && !other.isFainted;
      if (awakeHere) {
        final witnessDef = definitions[other.id];
        final witnessName = witnessDef?.name ?? other.id.name;
        final caughtWord = witnessDef?.isFemale == true ? 'شافتك' : 'شافك';
        final catchResult = applyThirdPartyWitnessCatch(
          thief: thief,
          witnessId: other.id,
          victimId: victim.id,
          relationships: relationships,
        );
        return ActionResult(
          success: false,
          isAlarm: true,
          bubbleText: 'اتقفشت!',
          targetBubbleText: 'أنا شايفك! هقول!',
          message:
              '${catchResult.message} ($witnessName $caughtWord والفلوس رجعت)',
        );
      }
    }

    // Unwitnessed theft: transfer 50 and schedule delayed 2-day trace check.
    victim.money -= stealAmount;
    thief.money += stealAmount;
    victim.clampAll();
    thief.clampAll();

    final triggerAt = clock.totalMinutes + stealTraceDelayMinutes;
    scheduler.schedule(
      ScheduledEvent(
        id: 'steal_trace_${thief.id.name}_${victim.id.name}_${clock.totalMinutes}',
        triggerAtMinute: triggerAt,
        type: ScheduledEventType.stealTrace,
        actorId: thief.id,
        targetId: victim.id,
        payload: {'amount': stealAmount},
      ),
    );

    clock.advanceMinutes(stealDurationMinutes);
    final fainted = applyUniformDrain(thief, stealDurationMinutes);
    if (fainted) {
      return applyFaint(state: thief, clock: clock, currentRoom: currentRoom);
    }

    final fromWord = victimDefinition.isFemale ? 'منها' : 'منه';
    return ActionResult(
      success: true,
      elapsedMinutes: stealDurationMinutes,
      bubbleText: 'هشش! +$stealAmount ج',
      message:
          'سرقت $stealAmount ج من ${victimDefinition.name}! (خد بالك ممكن تتكشف $fromWord بعد يومين)',
    );
  }

  /// Resolves a delayed `stealTrace` scheduled event using an injectable [RngSource].
  ///
  /// If traced: thief loses `100` money (clamped `>= 0`), `20` reputation, and
  /// `-30` relationship with the victim.
  static ActionResult resolveStealTrace({
    required CharacterState thief,
    required CharacterDefinition thiefDefinition,
    required CharacterDefinition victimDefinition,
    required RelationshipBook relationships,
    required RngSource rng,
  }) {
    final chancePercent = calculateStealTraceChancePercent(
      stealthTrait: thiefDefinition.stealth,
      reputation: thief.reputation,
    );
    final roll = rng.nextDouble() * 100.0;
    final traced = roll < chancePercent;

    if (!traced) {
      final knewWord = victimDefinition.isFemale ? 'عرفت' : 'عرف';
      return ActionResult(
        success: true,
        bubbleText: 'الحمد لله عدّت!',
        message: 'عدّت على خير! ${victimDefinition.name} ما $knewWord حاجة عن السرقة',
      );
    }

    thief.money -= stealTraceMoneyPenalty;
    thief.reputation += stealCatchReputationPenalty;
    thief.clampAll();
    relationships.addMutual(
      thief.id,
      victimDefinition.id,
      stealCatchRelationshipPenalty,
    );

    final knewWord = victimDefinition.isFemale ? 'عرفت' : 'عرف';
    final fromWord = victimDefinition.isFemale ? 'منها' : 'منه';
    return ActionResult(
      success: true,
      isAlarm: true,
      bubbleText: 'انكشفت!',
      message:
          'انكشفت بعد يومين! ${victimDefinition.name} $knewWord إنك سرقت $fromWord — خسرت $stealTraceMoneyPenalty ج · سمعة -20 · علاقة -30',
    );
  }
}
