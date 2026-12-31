/// Pure Dart character definitions and runtime state with strict clamping.
library;

import 'appearance.dart';
import 'world.dart';

/// Grammatical gender used for natural Egyptian Arabic dialogue & reactions.
enum CharacterGender {
  male,
  female,
}

/// Static data-driven definition for a playable/NPC housemate.
class CharacterDefinition {
  const CharacterDefinition({
    required this.id,
    required this.name,
    required this.personality,
    required this.work,
    required this.charm,
    required this.stealth,
    required this.bedroomRoomId,
    required this.saveSpotHotspotId,
    required this.bodyColorHex,
    this.gender = CharacterGender.male,
    this.appearance,
  });

  final CharacterId id;
  final String name;
  final String personality;
  final int work;
  final int charm;
  final int stealth;
  final RoomId bedroomRoomId;
  final HotspotId saveSpotHotspotId;
  final int bodyColorHex;
  final CharacterGender gender;
  final CharacterAppearance? appearance;

  bool get isFemale => gender == CharacterGender.female;
}

/// Live mutable/copyable state for a single character.
class CharacterState {
  CharacterState({
    required this.id,
    this.energy = 80,
    this.satiety = 70,
    this.mood = 60,
    this.money = 100,
    this.reputation = 50,
    this.snacks = 1,
    this.isSleeping = false,
    this.isFainted = false,
    this.energyDrainCarry = 0,
    this.satietyDrainCarry = 0,
    this.moodDrainCarry = 0,
    this.roomId = RoomId.livingRoom,
  }) {
    clampAll();
  }

  static const int minStat = 0;
  static const int maxStat = 100;
  static const int minRelationship = -100;
  static const int maxRelationship = 100;

  final CharacterId id;
  int energy;
  int satiety;
  int mood;
  int money;
  int reputation;
  int snacks;
  bool isSleeping;
  bool isFainted;
  RoomId roomId;

  /// Exact integer numerator (out of 60) so minute ticks never drift.
  int energyDrainCarry;
  int satietyDrainCarry;
  int moodDrainCarry;

  void clampAll() {
    energy = clampStat(energy);
    satiety = clampStat(satiety);
    mood = clampStat(mood);
    reputation = clampStat(reputation);
    if (money < 0) money = 0;
    if (snacks < 0) snacks = 0;
  }

  static int clampStat(int value) => value.clamp(minStat, maxStat).toInt();

  static int clampRelationship(int value) =>
      value.clamp(minRelationship, maxRelationship).toInt();
}
