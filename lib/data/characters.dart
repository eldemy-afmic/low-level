/// Data-driven definitions for the three original housemates.
///
/// Both `أبو علي` and `سيف` share the exact same sliced `base_male` PNG layers
/// customized purely through [CharacterAppearance] below.
library;

import '../core/appearance.dart';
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
  appearance: CharacterAppearance(
    skinColorHex: 0xFFFCD0B2, // Fair white 25yo skin
    topColorHex: 0xFF36383C, // Black hoodie
    trousersColorHex: 0xFF585C66, // Slate-gray home trousers
    footwearStyle: FootwearStyle.flipFlops, // شبشب بصباع
    footwearColorHex: 0xFF3A4250,
    showCap: true,
    capColorHex: 0xFF323438, // Black cap
    hairColorHex: 0xFF3A2A22,
    browColorHex: 0xFF2B201A,
    browThickness: BrowThickness.normal,
    eyeStyle: EyeStyle.normal,
    mouthStyle: MouthStyle.smile,
    beardStyle: BeardStyle.douglas, // Clean lighter Douglas beard
    beardColorHex: 0xFF3A2A22,
    heightScale: 1.0,
    usesMaleBase: true,
  ),
);

/// Bakriya — tall, fair, charming sprite with code-editable `bakriya_layers/`
/// (hijab, brown hoodie, black-blue pants, white كوتشي sneakers).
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
  appearance: CharacterAppearance(
    skinColorHex: 0xFFF8CEB2, // Fair white skin tone
    topColorHex: 0xFF805638, // Warm chocolate-brown hoodie
    trousersColorHex: 0xFF2A364A, // Black-blue / midnight-indigo pants
    footwearStyle: FootwearStyle.sneakers, // White كوتشي sneakers
    footwearColorHex: 0xFFF8F8F8,
    showCap: true, // Uses hijabLayer as headscarf color
    capColorHex: 0xFFCC989E, // Dusty-rose hijab (editable in code!)
    hairColorHex: 0xFF30241E,
    browColorHex: 0xFF30241E,
    browThickness: BrowThickness.normal,
    eyeStyle: EyeStyle.normal,
    mouthStyle: MouthStyle.smile,
    beardStyle: BeardStyle.none,
    heightScale: 1.04, // Tall & graceful
    usesMaleBase: true,
    layerSet: CharacterLayerSet.bakriyaHijabHoodie,
  ),
);

/// Saif — code-editable layered PNG set (`saif_layers/`) with long-sleeve
/// brown quarter-zip polo (`الياقة` & `سوستة`), black trousers, white كوتشي
/// sneakers, and slightly fuller short dark hair. Edit any color or height below!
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
  appearance: CharacterAppearance(
    skinColorHex: 0xFFC6865C, // Warm medium-dark brown skin
    topColorHex: 0xFF825C3E, // Rich warm chocolate-brown long-sleeve polo
    trousersColorHex: 0xFF2E3138, // Black trousers
    footwearStyle: FootwearStyle.sneakers, // White كوتشي sneakers
    footwearColorHex: 0xFFF8F8F8,
    showCap: false, // Short fuller dark hair, no hat
    hairColorHex: 0xFF261C18,
    browColorHex: 0xFF261C18,
    browThickness: BrowThickness.thick,
    eyeStyle: EyeStyle.normal,
    mouthStyle: MouthStyle.smirk,
    beardStyle: BeardStyle.none, // Clean-shaven
    heightScale: 0.94, // Slightly shorter & nimbler than Abu Ali
    usesMaleBase: true,
    layerSet: CharacterLayerSet.saifQuarterZipPolo,
  ),
);

const List<CharacterDefinition> allCharacters = [
  omarDefinition,
  saraDefinition,
  aliDefinition,
];

CharacterDefinition characterById(CharacterId id) {
  return allCharacters.firstWhere((c) => c.id == id);
}
