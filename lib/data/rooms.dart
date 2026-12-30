/// Data-driven two-floor shared cutaway house layout for Phase 2.
///
/// Layout inside a `1280 × 720` landscape frame:
/// - Floor 1 (Bedrooms): Omar's Bedroom | Sara's Bedroom | Ali's Bedroom
/// - Upper Hallway: connects all three bedroom doors to the stairwell landing
/// - Floor 0 (Ground): Kitchen | Living Room | Narrow vertical Stairwell
library;

import '../core/world.dart';

const double houseWorldWidth = 1280;
const double houseWorldHeight = 720;

// --- Upper Floor (Bedrooms) ---
const double bedroomTop = 82;
const double bedroomHeight = 194;
const double bedroomFloorY = 254;

// --- Upper Hallway ---
const double hallwayTop = 276;
const double hallwayHeight = 120;
const double hallwayFloorY = 374;

// --- Ground Floor ---
const double groundTop = 396;
const double groundHeight = 214;
const double groundFloorY = 586;

// --- Waypoint IDs ---
const WaypointId wpOmarBed = WaypointId('omar_bed');
const WaypointId wpOmarDoor = WaypointId('omar_door');
const WaypointId wpOmarDesk = WaypointId('omar_desk');

const WaypointId wpSaraBed = WaypointId('sara_bed');
const WaypointId wpSaraDoor = WaypointId('sara_door');
const WaypointId wpSaraVanity = WaypointId('sara_vanity');

const WaypointId wpAliBed = WaypointId('ali_bed');
const WaypointId wpAliDoor = WaypointId('ali_door');
const WaypointId wpAliStash = WaypointId('ali_stash');

const WaypointId wpHallOmar = WaypointId('hall_omar');
const WaypointId wpHallSara = WaypointId('hall_sara');
const WaypointId wpHallAli = WaypointId('hall_ali');
const WaypointId wpHallStairTop = WaypointId('hall_stair_top');

const WaypointId wpKitchenFridge = WaypointId('kitchen_fridge');
const WaypointId wpKitchenCounter = WaypointId('kitchen_counter');
const WaypointId wpKitchenDoor = WaypointId('kitchen_door');

const WaypointId wpLivingLeftDoor = WaypointId('living_left_door');
const WaypointId wpDiningTable = WaypointId('living_dining_table');
const WaypointId wpFrontDoor = WaypointId('living_front_door');
const WaypointId wpLivingStairEntry = WaypointId('living_stair_entry');

const WaypointId wpStairBottom = WaypointId('stair_bottom');

// --- Rooms ---
const RoomDefinition omarBedroom = RoomDefinition(
  id: RoomId.omarBedroom,
  label: 'اوضة أبو علي',
  floorIndex: 1,
  left: 60,
  top: bedroomTop,
  width: 386,
  height: bedroomHeight,
  floorY: bedroomFloorY,
  wallColorHex: 0xFFE3ECF5,
  floorColorHex: 0xFF8C6B4A,
  horizontalPadding: 34,
  ownerCharacterId: CharacterId.omar,
);

const RoomDefinition saraBedroom = RoomDefinition(
  id: RoomId.saraBedroom,
  label: 'اوضة بكرية',
  floorIndex: 1,
  left: 446,
  top: bedroomTop,
  width: 387,
  height: bedroomHeight,
  floorY: bedroomFloorY,
  wallColorHex: 0xFFF5E5EA,
  floorColorHex: 0xFF9C7248,
  horizontalPadding: 34,
  ownerCharacterId: CharacterId.sara,
);

const RoomDefinition aliBedroom = RoomDefinition(
  id: RoomId.aliBedroom,
  label: 'اوضة سيف',
  floorIndex: 1,
  left: 833,
  top: bedroomTop,
  width: 387,
  height: bedroomHeight,
  floorY: bedroomFloorY,
  wallColorHex: 0xFFE6EFE4,
  floorColorHex: 0xFF856747,
  horizontalPadding: 34,
  ownerCharacterId: CharacterId.ali,
);

const RoomDefinition upperHallway = RoomDefinition(
  id: RoomId.upperHallway,
  label: 'الطُرقة',
  floorIndex: 1,
  left: 60,
  top: hallwayTop,
  width: 1160,
  height: hallwayHeight,
  floorY: hallwayFloorY,
  wallColorHex: 0xFFE7DFD1,
  floorColorHex: 0xFF7D5C3B,
  horizontalPadding: 34,
);

const RoomDefinition kitchenRoom = RoomDefinition(
  id: RoomId.kitchen,
  label: 'المطبخ',
  floorIndex: 0,
  left: 60,
  top: groundTop,
  width: 420,
  height: groundHeight,
  floorY: groundFloorY,
  wallColorHex: 0xFFF4EFE1,
  floorColorHex: 0xFFB09E82,
  horizontalPadding: 34,
);

const RoomDefinition livingRoom = RoomDefinition(
  id: RoomId.livingRoom,
  label: 'الريسبشن',
  floorIndex: 0,
  left: 480,
  top: groundTop,
  width: 540,
  height: groundHeight,
  floorY: groundFloorY,
  wallColorHex: 0xFFF3E7D3,
  floorColorHex: 0xFF9C7248,
  horizontalPadding: 22,
);

const RoomDefinition stairwellRoom = RoomDefinition(
  id: RoomId.stairwell,
  label: 'السلم',
  floorIndex: 0,
  left: 1020,
  top: groundTop,
  width: 200,
  height: groundHeight,
  floorY: groundFloorY,
  wallColorHex: 0xFFDDD4C5,
  floorColorHex: 0xFF755739,
  horizontalPadding: 24,
  showLabel: false,
);

// --- Hotspots ---
const List<Hotspot> houseHotspots = [
  Hotspot(
    id: HotspotId.omarBed,
    roomId: RoomId.omarBedroom,
    label: 'السرير',
    left: 92,
    top: 200,
    width: 104,
    height: 54,
    colorHex: 0xFF5E88B8,
    approachWaypointId: wpOmarBed,
    actionIds: [ActionId.sleep],
    sleepSpot: true,
    ownerCharacterId: CharacterId.omar,
  ),
  Hotspot(
    id: HotspotId.omarDesk,
    roomId: RoomId.omarBedroom,
    label: 'المكتب',
    left: 318,
    top: 196,
    width: 92,
    height: 58,
    colorHex: 0xFF8C6239,
    approachWaypointId: wpOmarDesk,
    actionIds: [ActionId.saveGame, ActionId.steal],
    ownerCharacterId: CharacterId.omar,
    saveSpotOwnerId: CharacterId.omar,
  ),
  Hotspot(
    id: HotspotId.saraBed,
    roomId: RoomId.saraBedroom,
    label: 'السرير',
    left: 478,
    top: 200,
    width: 104,
    height: 54,
    colorHex: 0xFFC7738D,
    approachWaypointId: wpSaraBed,
    actionIds: [ActionId.sleep],
    sleepSpot: true,
    ownerCharacterId: CharacterId.sara,
  ),
  Hotspot(
    id: HotspotId.saraVanity,
    roomId: RoomId.saraBedroom,
    label: 'التسريحة',
    left: 702,
    top: 186,
    width: 96,
    height: 68,
    colorHex: 0xFFB06D9E,
    approachWaypointId: wpSaraVanity,
    actionIds: [ActionId.saveGame, ActionId.steal],
    ownerCharacterId: CharacterId.sara,
    saveSpotOwnerId: CharacterId.sara,
  ),
  Hotspot(
    id: HotspotId.aliBed,
    roomId: RoomId.aliBedroom,
    label: 'السرير',
    left: 865,
    top: 200,
    width: 104,
    height: 54,
    colorHex: 0xFF5D9969,
    approachWaypointId: wpAliBed,
    actionIds: [ActionId.sleep],
    sleepSpot: true,
    ownerCharacterId: CharacterId.ali,
  ),
  Hotspot(
    id: HotspotId.aliStash,
    roomId: RoomId.aliBedroom,
    label: 'المخبأ',
    left: 1094,
    top: 204,
    width: 92,
    height: 50,
    colorHex: 0xFF5B6670,
    approachWaypointId: wpAliStash,
    actionIds: [ActionId.saveGame, ActionId.steal],
    ownerCharacterId: CharacterId.ali,
    saveSpotOwnerId: CharacterId.ali,
  ),
  Hotspot(
    id: HotspotId.kitchenFridge,
    roomId: RoomId.kitchen,
    label: 'التلاجة',
    left: 96,
    top: 472,
    width: 72,
    height: 114,
    colorHex: 0xFFB7CCD9,
    approachWaypointId: wpKitchenFridge,
    actionIds: [ActionId.eatSnack],
  ),
  Hotspot(
    id: HotspotId.kitchenSnackCounter,
    roomId: RoomId.kitchen,
    label: 'ركن السناكس',
    left: 222,
    top: 522,
    width: 150,
    height: 64,
    colorHex: 0xFFC59E6E,
    approachWaypointId: wpKitchenCounter,
    actionIds: [ActionId.eatSnack],
  ),
  Hotspot(
    id: HotspotId.livingDiningTable,
    roomId: RoomId.livingRoom,
    label: 'السُفرة',
    left: 586,
    top: 528,
    width: 196,
    height: 58,
    colorHex: 0xFFA26D43,
    approachWaypointId: wpDiningTable,
    actionIds: [ActionId.sharedMeal],
  ),
  Hotspot(
    id: HotspotId.livingFrontDoor,
    roomId: RoomId.livingRoom,
    label: 'باب الشقة',
    left: 858,
    top: 468,
    width: 74,
    height: 118,
    colorHex: 0xFF6B482B,
    approachWaypointId: wpFrontDoor,
    actionIds: [ActionId.goOutside],
  ),
];

// --- Waypoint Graph ---
const SceneDefinition houseScene = SceneDefinition(
  id: SceneId.house,
  worldWidth: houseWorldWidth,
  worldHeight: houseWorldHeight,
  rooms: [
    omarBedroom,
    saraBedroom,
    aliBedroom,
    upperHallway,
    kitchenRoom,
    livingRoom,
    stairwellRoom,
  ],
  hotspots: houseHotspots,
  waypoints: [
    // Omar's Bedroom
    Waypoint(
      id: wpOmarBed,
      roomId: RoomId.omarBedroom,
      position: WorldPoint(144, bedroomFloorY),
      neighbors: [wpOmarDoor],
    ),
    Waypoint(
      id: wpOmarDoor,
      roomId: RoomId.omarBedroom,
      position: WorldPoint(253, bedroomFloorY),
      neighbors: [wpOmarBed, wpOmarDesk, wpHallOmar],
      isDoor: true,
    ),
    Waypoint(
      id: wpOmarDesk,
      roomId: RoomId.omarBedroom,
      position: WorldPoint(364, bedroomFloorY),
      neighbors: [wpOmarDoor],
    ),

    // Sara's Bedroom
    Waypoint(
      id: wpSaraBed,
      roomId: RoomId.saraBedroom,
      position: WorldPoint(530, bedroomFloorY),
      neighbors: [wpSaraDoor],
    ),
    Waypoint(
      id: wpSaraDoor,
      roomId: RoomId.saraBedroom,
      position: WorldPoint(640, bedroomFloorY),
      neighbors: [wpSaraBed, wpSaraVanity, wpHallSara],
      isDoor: true,
    ),
    Waypoint(
      id: wpSaraVanity,
      roomId: RoomId.saraBedroom,
      position: WorldPoint(750, bedroomFloorY),
      neighbors: [wpSaraDoor],
    ),

    // Ali's Bedroom
    Waypoint(
      id: wpAliBed,
      roomId: RoomId.aliBedroom,
      position: WorldPoint(917, bedroomFloorY),
      neighbors: [wpAliDoor],
    ),
    Waypoint(
      id: wpAliDoor,
      roomId: RoomId.aliBedroom,
      position: WorldPoint(1026, bedroomFloorY),
      neighbors: [wpAliBed, wpAliStash, wpHallAli],
      isDoor: true,
    ),
    Waypoint(
      id: wpAliStash,
      roomId: RoomId.aliBedroom,
      position: WorldPoint(1140, bedroomFloorY),
      neighbors: [wpAliDoor],
    ),

    // Upper Hallway (connects all 3 bedrooms to the top of the stairwell)
    Waypoint(
      id: wpHallOmar,
      roomId: RoomId.upperHallway,
      position: WorldPoint(253, hallwayFloorY),
      neighbors: [wpOmarDoor, wpHallSara],
      isDoor: true,
    ),
    Waypoint(
      id: wpHallSara,
      roomId: RoomId.upperHallway,
      position: WorldPoint(640, hallwayFloorY),
      neighbors: [wpHallOmar, wpSaraDoor, wpHallAli],
      isDoor: true,
    ),
    Waypoint(
      id: wpHallAli,
      roomId: RoomId.upperHallway,
      position: WorldPoint(1026, hallwayFloorY),
      neighbors: [wpHallSara, wpAliDoor, wpHallStairTop],
      isDoor: true,
    ),
    Waypoint(
      id: wpHallStairTop,
      roomId: RoomId.upperHallway,
      position: WorldPoint(1166, hallwayFloorY),
      neighbors: [wpHallAli, wpStairBottom],
      isStair: true,
    ),

    // Kitchen
    Waypoint(
      id: wpKitchenFridge,
      roomId: RoomId.kitchen,
      position: WorldPoint(132, groundFloorY),
      neighbors: [wpKitchenCounter],
    ),
    Waypoint(
      id: wpKitchenCounter,
      roomId: RoomId.kitchen,
      position: WorldPoint(297, groundFloorY),
      neighbors: [wpKitchenFridge, wpKitchenDoor],
    ),
    Waypoint(
      id: wpKitchenDoor,
      roomId: RoomId.kitchen,
      position: WorldPoint(458, groundFloorY),
      neighbors: [wpKitchenCounter, wpLivingLeftDoor],
      isDoor: true,
    ),

    // Living Room
    Waypoint(
      id: wpLivingLeftDoor,
      roomId: RoomId.livingRoom,
      position: WorldPoint(502, groundFloorY),
      neighbors: [wpKitchenDoor, wpDiningTable],
      isDoor: true,
    ),
    Waypoint(
      id: wpDiningTable,
      roomId: RoomId.livingRoom,
      position: WorldPoint(684, groundFloorY),
      neighbors: [wpLivingLeftDoor, wpFrontDoor],
    ),
    Waypoint(
      id: wpFrontDoor,
      roomId: RoomId.livingRoom,
      position: WorldPoint(895, groundFloorY),
      neighbors: [wpDiningTable, wpLivingStairEntry],
    ),
    Waypoint(
      id: wpLivingStairEntry,
      roomId: RoomId.livingRoom,
      position: WorldPoint(998, groundFloorY),
      neighbors: [wpFrontDoor, wpStairBottom],
      isDoor: true,
    ),

    // Narrow vertical stairwell connecting Living Room up to Upper Hallway
    Waypoint(
      id: wpStairBottom,
      roomId: RoomId.stairwell,
      position: WorldPoint(1054, groundFloorY),
      neighbors: [wpLivingStairEntry, wpHallStairTop],
      isStair: true,
    ),
  ],
);

/// Default spawn point inside the Living Room.
const WorldPoint houseSpawnPoint = WorldPoint(684, groundFloorY);
