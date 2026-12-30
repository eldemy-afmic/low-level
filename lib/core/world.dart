/// Pure Dart world geometry, room, waypoint and hotspot definitions.
///
/// Contains zero Flutter or Flame imports so simulation and navigation logic
/// remain testable without launching a GUI.
library;

/// Playable characters (used for room ownership and per-character save spots).
enum CharacterId {
  omar,
  sara,
  ali,
}

/// Identifies a playable scene. Phase 2 uses [house]; Phase 5 adds exteriors.
enum SceneId {
  house,
}

/// Identifies a room or corridor inside a scene.
enum RoomId {
  omarBedroom,
  saraBedroom,
  aliBedroom,
  upperHallway,
  kitchen,
  livingRoom,
  stairwell,
}

/// Identifies an interactive hotspot inside a room.
enum HotspotId {
  omarBed,
  omarDesk,
  saraBed,
  saraVanity,
  aliBed,
  aliStash,
  kitchenFridge,
  kitchenSnackCounter,
  livingDiningTable,
  livingFrontDoor,
}

/// Typed action identifiers surfaced inside the floating cloud popup.
enum ActionId {
  sleep('نام'),
  eatSnack('كل سناك'),
  sharedMeal('كل الوجبة'),
  chat('دردش'),
  saveGame('احفظ'),
  steal('اسرق'),
  goOutside('انزل الشارع');

  const ActionId(this.label);

  final String label;
}

/// Stable identifier for a navigation waypoint.
class WaypointId {
  const WaypointId(this.value);

  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is WaypointId && other.value == value);

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'WaypointId($value)';
}

/// Immutable 2D coordinate in world units.
class WorldPoint {
  const WorldPoint(this.x, this.y);

  final double x;
  final double y;

  WorldPoint copyWith({double? x, double? y}) {
    return WorldPoint(x ?? this.x, y ?? this.y);
  }

  double distanceTo(WorldPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return _sqrt(dx * dx + dy * dy);
  }

  static double _sqrt(double value) {
    if (value <= 0) return 0;
    var guess = value;
    for (var i = 0; i < 16; i++) {
      guess = 0.5 * (guess + value / guess);
    }
    return guess;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldPoint && other.x == x && other.y == y);

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'WorldPoint($x, $y)';
}

/// A walkable node in a scene's navigation graph.
class Waypoint {
  const Waypoint({
    required this.id,
    required this.roomId,
    required this.position,
    this.neighbors = const [],
    this.isDoor = false,
    this.isStair = false,
  });

  final WaypointId id;
  final RoomId roomId;
  final WorldPoint position;
  final List<WaypointId> neighbors;
  final bool isDoor;
  final bool isStair;
}

/// A data-driven interactive prop inside a room.
class Hotspot {
  const Hotspot({
    required this.id,
    required this.roomId,
    required this.label,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.colorHex,
    required this.approachWaypointId,
    required this.actionIds,
    this.sleepSpot = false,
    this.ownerCharacterId,
    this.saveSpotOwnerId,
  });

  final HotspotId id;
  final RoomId roomId;
  final String label;
  final double left;
  final double top;
  final double width;
  final double height;
  final int colorHex;
  final WaypointId approachWaypointId;
  final List<ActionId> actionIds;
  final bool sleepSpot;
  final CharacterId? ownerCharacterId;
  final CharacterId? saveSpotOwnerId;

  double get right => left + width;
  double get bottom => top + height;

  bool containsPoint(WorldPoint point) {
    return point.x >= left &&
        point.x <= right &&
        point.y >= top &&
        point.y <= bottom;
  }
}

/// A single side-view cutaway room, hallway or stairwell bay.
class RoomDefinition {
  const RoomDefinition({
    required this.id,
    required this.label,
    required this.floorIndex,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.floorY,
    required this.wallColorHex,
    required this.floorColorHex,
    required this.horizontalPadding,
    this.ownerCharacterId,
    this.showLabel = true,
  });

  final RoomId id;
  final String label;
  final int floorIndex;
  final double left;
  final double top;
  final double width;
  final double height;

  /// Y coordinate where character feet rest inside this room.
  final double floorY;

  /// Placeholder ARGB hex color for the back wall (until Phase 7 art).
  final int wallColorHex;

  /// Placeholder ARGB hex color for the floor strip (until Phase 7 art).
  final int floorColorHex;

  /// Inner horizontal margin keeping character bodies inside the side walls.
  final double horizontalPadding;

  /// Character who owns this room (used for stealing rules in Phase 6).
  final CharacterId? ownerCharacterId;

  /// Whether to render the room name inside the wall area.
  final bool showLabel;

  double get right => left + width;
  double get bottom => top + height;
  double get walkableMinX => left + horizontalPadding;
  double get walkableMaxX => right - horizontalPadding;

  bool containsPoint(WorldPoint point) {
    return point.x >= left &&
        point.x <= right &&
        point.y >= top &&
        point.y <= bottom;
  }

  /// Clamps an arbitrary X coordinate to the walkable floor span of this room.
  WorldPoint clampToFloor(double x) {
    final clampedX = x.clamp(walkableMinX, walkableMaxX).toDouble();
    return WorldPoint(clampedX, floorY);
  }
}

/// Full definition of a playable cutaway scene (world bounds, rooms, graph, hotspots).
class SceneDefinition {
  const SceneDefinition({
    required this.id,
    required this.worldWidth,
    required this.worldHeight,
    required this.rooms,
    required this.waypoints,
    this.hotspots = const [],
  });

  final SceneId id;
  final double worldWidth;
  final double worldHeight;
  final List<RoomDefinition> rooms;
  final List<Waypoint> waypoints;
  final List<Hotspot> hotspots;

  RoomDefinition? roomAt(WorldPoint point) {
    for (final room in rooms) {
      if (room.containsPoint(point)) return room;
    }
    return null;
  }

  RoomDefinition roomById(RoomId id) {
    return rooms.firstWhere((room) => room.id == id);
  }

  Waypoint waypointById(WaypointId id) {
    return waypoints.firstWhere((wp) => wp.id == id);
  }

  Hotspot hotspotById(HotspotId id) {
    return hotspots.firstWhere((hotspot) => hotspot.id == id);
  }

  Hotspot? hotspotAt(WorldPoint point) {
    for (final hotspot in hotspots.reversed) {
      if (hotspot.containsPoint(point)) return hotspot;
    }
    return null;
  }

  List<Waypoint> waypointsInRoom(RoomId roomId) {
    return waypoints.where((wp) => wp.roomId == roomId).toList();
  }
}
