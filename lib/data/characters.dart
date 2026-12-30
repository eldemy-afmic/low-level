/// Data-driven definitions for the three original housemates.
library;

import '../core/character.dart';
import '../core/world.dart';

const CharacterDefinition omarDefinition = CharacterDefinition(
  id: CharacterId.omar,
  name: 'أبو علي',
  personality: 'مجتهد',
  work: 8,
  charm: 3,
  stealth: 4,
  bedroomRoomId: RoomId.omarBedroom,
  saveSpotHotspotId: HotspotId.omarDesk,
  bodyColorHex: 0xFF2F80ED,
);

const CharacterDefinition saraDefinition = CharacterDefinition(
  id: CharacterId.sara,
  name: 'بكرية',
  personality: 'دمها خفيف',
  work: 5,
  charm: 9,
  stealth: 4,
  bedroomRoomId: RoomId.saraBedroom,
  saveSpotHotspotId: HotspotId.saraVanity,
  bodyColorHex: 0xFFD65A8A,
  gender: CharacterGender.female,
);

const CharacterDefinition aliDefinition = CharacterDefinition(
  id: CharacterId.ali,
  name: 'سيف',
  personality: 'شقي ومكار',
  work: 4,
  charm: 5,
  stealth: 9,
  bedroomRoomId: RoomId.aliBedroom,
  saveSpotHotspotId: HotspotId.aliStash,
  bodyColorHex: 0xFF4F9A65,
);

const List<CharacterDefinition> allCharacters = [
  omarDefinition,
  saraDefinition,
  aliDefinition,
];

CharacterDefinition characterById(CharacterId id) {
  return allCharacters.firstWhere((c) => c.id == id);
}

