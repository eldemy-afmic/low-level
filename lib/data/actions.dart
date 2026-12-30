/// Data-driven action metadata matching confirmed gameplay rules.
library;

import '../core/action.dart';
import '../core/rules.dart';
import '../core/world.dart';

const Map<ActionId, ActionDefinition> actionDefinitions = {
  ActionId.sleep: ActionDefinition(
    id: ActionId.sleep,
    label: 'نام',
    durationMinutes: GameRules.sleepDurationMinutes,
  ),
  ActionId.eatSnack: ActionDefinition(
    id: ActionId.eatSnack,
    label: 'كل سناك',
    durationMinutes: GameRules.eatSnackDurationMinutes,
    requiresSnack: true,
  ),
  ActionId.sharedMeal: ActionDefinition(
    id: ActionId.sharedMeal,
    label: 'كل الوجبة',
    durationMinutes: GameRules.sharedMealDurationMinutes,
  ),
  ActionId.saveGame: ActionDefinition(
    id: ActionId.saveGame,
    label: 'احفظ',
    durationMinutes: 0,
  ),
  ActionId.steal: ActionDefinition(
    id: ActionId.steal,
    label: 'اسرق',
    durationMinutes: 5,
  ),
  ActionId.goOutside: ActionDefinition(
    id: ActionId.goOutside,
    label: 'انزل الشارع',
    durationMinutes: 0,
  ),
};

