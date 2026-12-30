import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../core/action.dart';
import '../core/character.dart';
import '../core/clock.dart';
import '../core/pathfinding.dart';
import '../core/rules.dart';
import '../core/scheduler.dart';
import '../core/world.dart';
import '../data/characters.dart';
import '../data/rooms.dart';
import '../data/routines.dart';
import 'camera/house_camera_controller.dart';
import 'components/hotspot_component.dart';
import 'components/player_component.dart';
import 'components/room_component.dart';
import 'components/speech_bubble_component.dart';
import 'components/target_marker_component.dart';

/// Immutable snapshot driving the Egyptian Arabic top HUD overlay.
class HudSnapshot {
  const HudSnapshot({
    required this.clockLabel,
    required this.money,
    required this.roomLabel,
    required this.energy,
    required this.satiety,
    required this.mood,
    required this.reputation,
    required this.snacks,
    required this.activeMealLabel,
    required this.hasPlatedMeal,
  });

  final String clockLabel;
  final int money;
  final String roomLabel;
  final int energy;
  final int satiety;
  final int mood;
  final int reputation;
  final int snacks;
  final String? activeMealLabel;
  final bool hasPlatedMeal;
}

/// Action entry shown inside the floating cloud popup above a hotspot.
class CloudActionOption {
  const CloudActionOption({
    required this.actionId,
    required this.label,
    required this.enabled,
    this.disabledReason,
  });

  final ActionId actionId;
  final String label;
  final bool enabled;
  final String? disabledReason;
}

/// Screen-space popup payload emitted when the player arrives at a hotspot.
class CloudPopupState {
  const CloudPopupState({
    required this.hotspot,
    required this.screenTopAnchor,
    required this.screenBottomAnchor,
    required this.actions,
  });

  final Hotspot hotspot;

  /// Screen position at the hotspot's top-center edge.
  final Offset screenTopAnchor;

  /// Screen position at the hotspot's bottom-center edge (used when flipped below).
  final Offset screenBottomAnchor;
  final List<CloudActionOption> actions;
}

/// Phase 3 Flame game shell: 2-floor cutaway house, clock (Day 1, 06:00 AM),
/// uniform hourly drain, state-specific failures, Eat Snack, Sleep, Shared Meal
/// skeleton, Egyptian Arabic speech bubbles and floating hotspot cloud popup.
class LifeGame extends FlameGame with ScrollDetector {
  LifeGame({
    this.scene = houseScene,
    this.spawnPoint = houseSpawnPoint,
    this.playerDefinition = omarDefinition,
  }) : _pathfinder = Pathfinder(scene),
       clock = GameClock(),
       playerState = CharacterState(
         id: playerDefinition.id,
         roomId: RoomId.livingRoom,
       ),
       mealState = SharedMealState(
         currentDay: 1,
         assignedRunnerId: groceryRunnerForDay(1),
       ),
       scheduler = EventScheduler() {
    scheduleMealsForDay(scheduler, 1);
    hudNotifier = ValueNotifier<HudSnapshot>(_buildHudSnapshot());
  }

  static const String hudOverlayId = 'hud';
  static const String cloudOverlayId = 'hotspot_cloud';
  static const String feedbackOverlayId = 'feedback';

  /// Confirmed real-time rate: 1 real second = 1 game minute.
  static const double secondsPerGameMinute = 1.0;

  final SceneDefinition scene;
  final WorldPoint spawnPoint;
  final CharacterDefinition playerDefinition;
  final Pathfinder _pathfinder;

  final GameClock clock;
  final CharacterState playerState;
  final SharedMealState mealState;
  final EventScheduler scheduler;

  HouseCameraController? _cameraController;
  late final PlayerComponent _player;
  late final SpeechBubbleComponent _speechBubble;
  late final TargetMarkerComponent _targetMarker;
  final Map<HotspotId, HotspotComponent> _hotspotComponents = {};

  Hotspot? _pendingHotspot;
  Hotspot? _arrivedHotspot;
  double _minuteAccumulator = 0;

  late final ValueNotifier<HudSnapshot> hudNotifier;
  final ValueNotifier<int> zoomPercentNotifier = ValueNotifier<int>(100);
  final ValueNotifier<CloudPopupState?> cloudPopupNotifier =
      ValueNotifier<CloudPopupState?>(null);
  final ValueNotifier<String?> feedbackNotifier = ValueNotifier<String?>(null);

  @override
  Color backgroundColor() => const Color(0xFF1F242B);

  @override
  Future<void> onLoad() async {
    final cameraController = HouseCameraController(
      camera: camera,
      worldWidth: scene.worldWidth,
      worldHeight: scene.worldHeight,
      zoomPercentNotifier: zoomPercentNotifier,
      onCameraChanged: _refreshCloudPopupPosition,
    );
    _cameraController = cameraController;

    if (size.x > 0 && size.y > 0) {
      cameraController.onViewportResize(size.x, size.y);
    }

    final stairBottom = scene.waypointById(wpStairBottom).position;
    final stairTop = scene.waypointById(wpHallStairTop).position;
    final hallwayDoorXs = [
      scene.waypointById(wpHallOmar).position.x,
      scene.waypointById(wpHallSara).position.x,
      scene.waypointById(wpHallAli).position.x,
    ];

    for (final room in scene.rooms) {
      await world.add(
        RoomComponent(
          room: room,
          showWaypoints: scene.waypoints,
          onRoomTap: _handleRoomTap,
          onRoomDrag: cameraController.panByScreenDelta,
          stairStart: room.id == RoomId.stairwell ? stairBottom : null,
          stairEnd: room.id == RoomId.stairwell ? stairTop : null,
          hallwayDoorXs:
              room.id == RoomId.upperHallway ? hallwayDoorXs : const [],
          stairOpeningLeft: room.id == RoomId.upperHallway ? 1126 : null,
          stairOpeningWidth: room.id == RoomId.upperHallway ? 72 : 0,
          drawLeftDoorway: room.id == RoomId.livingRoom ||
              room.id == RoomId.stairwell,
          drawRightDoorway: room.id == RoomId.kitchen ||
              room.id == RoomId.livingRoom,
        ),
      );
    }

    for (final hotspot in scene.hotspots) {
      final component = HotspotComponent(
        hotspot: hotspot,
        onHotspotTap: _handleHotspotTap,
        onDrag: cameraController.panByScreenDelta,
      );
      _hotspotComponents[hotspot.id] = component;
      await world.add(component);
    }

    _targetMarker = TargetMarkerComponent()..priority = 3;
    await world.add(_targetMarker);

    _player = PlayerComponent(
      initialPosition: spawnPoint,
      label: playerDefinition.name,
      bodyColor: Color(playerDefinition.bodyColorHex),
      onArrived: _handleArrival,
    );
    await world.add(_player);

    _speechBubble = SpeechBubbleComponent(target: _player);
    await world.add(_speechBubble);

    _emitHud();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded) return;

    final currentRoom = scene.roomAt(_player.worldPosition);
    if (currentRoom != null && currentRoom.id != playerState.roomId) {
      playerState.roomId = currentRoom.id;
      _emitHud();
    }

    _minuteAccumulator += dt;
    var advancedAny = false;
    while (_minuteAccumulator >= secondsPerGameMinute) {
      _minuteAccumulator -= secondsPerGameMinute;
      _stepOneMinute();
      advancedAny = true;
    }
    if (advancedAny) {
      _emitHud();
      _refreshCloudPopupPosition();
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _cameraController?.onViewportResize(size.x, size.y);
  }

  @override
  void onScroll(PointerScrollInfo info) {
    _cameraController?.onScroll(
      scrollDeltaY: info.scrollDelta.global.y,
      viewportPosition: info.eventPosition.widget,
    );
  }

  void resetCamera() {
    _cameraController?.resetToFit();
  }

  void dismissCloud() {
    _clearHotspotSelection();
  }

  /// Executes an action confirmed from the floating cloud popup.
  void confirmHotspotAction(ActionId actionId) {
    final hotspot = _arrivedHotspot;
    if (hotspot == null) return;

    final currentRoom = scene.roomById(playerState.roomId);
    ActionResult result;

    switch (actionId) {
      case ActionId.eatSnack:
        result = GameRules.executeEatSnack(
          state: playerState,
          clock: clock,
          currentRoom: currentRoom,
        );
      case ActionId.sleep:
        result = GameRules.executeSleep(
          state: playerState,
          clock: clock,
          currentRoom: currentRoom,
          hotspot: hotspot,
        );
      case ActionId.sharedMeal:
        result = GameRules.executeSharedMeal(
          state: playerState,
          clock: clock,
          currentRoom: currentRoom,
          mealState: mealState,
        );
      case ActionId.saveGame:
        result = const ActionResult(
          success: true,
          bubbleText: 'قريبًا!',
          message: 'الحفظ اليدوي هيتفعل في المرحلة 6',
        );
      case ActionId.steal:
        result = const ActionResult(
          success: true,
          bubbleText: 'لسه شوية!',
          message: 'السرقة وعواقبها هتتفعل في المرحلة 6',
        );
      case ActionId.goOutside:
        result = const ActionResult(
          success: true,
          bubbleText: 'الشارع قريبًا!',
          message: 'الشارع والمحل والشغل هيتفتحوا في المرحلة 5',
        );
    }

    if (result.elapsedMinutes > 0) {
      _processDueEvents();
      _ensureMealsScheduledForCurrentDay();
    }

    if (result.bubbleText != null) {
      _speechBubble.show(result.bubbleText!);
    }
    feedbackNotifier.value = result.message;
    _clearHotspotSelection();
    _emitHud();
  }

  void _stepOneMinute() {
    clock.advanceMinutes(1);
    final fainted = GameRules.applyUniformDrain(playerState, 1);
    if (fainted) {
      final result = GameRules.applyFaint(
        state: playerState,
        clock: clock,
        currentRoom: scene.roomById(playerState.roomId),
      );
      _speechBubble.show(result.bubbleText ?? 'أغمى عليا!');
      feedbackNotifier.value = result.message;
      _clearHotspotSelection();
    }
    _ensureMealsScheduledForCurrentDay();
    _processDueEvents();
  }

  void _ensureMealsScheduledForCurrentDay() {
    if (clock.day != mealState.currentDay) {
      mealState.currentDay = clock.day;
      mealState.assignedRunnerId = groceryRunnerForDay(clock.day);
      mealState.groceriesReady = false;
      mealState.activeMealId = null;
      scheduleMealsForDay(scheduler, clock.day);
    }
  }

  void _processDueEvents() {
    final due = scheduler.drainDue(clock.totalMinutes);
    for (final event in due) {
      if (event.type == ScheduledEventType.mealPrep) {
        mealState.groceriesReady = false;
        final runnerName = characterById(
          event.actorId ?? mealState.assignedRunnerId,
        ).name;
        final mealName = _mealFromPayload(event.payload).arabicLabel;
        feedbackNotifier.value =
            'دور $runnerName يجيب حاجات $mealName من بره!';
      } else if (event.type == ScheduledEventType.mealStart) {
        final mealId = _mealFromPayload(event.payload);
        mealState.groceriesReady = true;
        mealState.activeMealId = mealId;
        // Phase 3 skeleton: also keep a plate ready if player isn't in Living Room.
        if (playerState.roomId != RoomId.livingRoom) {
          mealState.platedFor.add(playerState.id);
        }
        feedbackNotifier.value =
            '${mealId.arabicLabel} جاهز على السُفرة في الريسبشن!';
      }
    }
  }

  MealSlotId _mealFromPayload(Map<String, Object?> payload) {
    final raw = payload['meal'];
    return MealSlotId.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => MealSlotId.breakfast,
    );
  }

  void _handleRoomTap(WorldPoint worldPoint) {
    final route = _pathfinder.resolveFloorRoute(
      _player.worldPosition,
      worldPoint,
    );
    if (route == null || route.points.isEmpty) return;

    _clearHotspotSelection();
    final destination = route.destination!;
    _targetMarker.showAt(destination);
    _player.followPath(route.points);
  }

  void _handleHotspotTap(Hotspot hotspot) {
    _setSelectedComponent(hotspot.id);
    _pendingHotspot = hotspot;
    _arrivedHotspot = null;

    // Cloud stays hidden while walking (confirmed UX decision).
    cloudPopupNotifier.value = null;

    final route = _pathfinder.resolveHotspotRoute(
      _player.worldPosition,
      hotspot,
    );
    final destination = route.destination!;

    // Already standing at the approach point — pop the cloud right away!
    if (_player.worldPosition.distanceTo(destination) <= 2.0) {
      _targetMarker.hide();
      _arrivedHotspot = hotspot;
      _refreshCloudPopupPosition();
      return;
    }

    _targetMarker.showAt(destination);
    _player.followPath(route.points);
  }

  void _handleArrival() {
    _targetMarker.hide();
    final hotspot = _pendingHotspot;
    if (hotspot != null) {
      _arrivedHotspot = hotspot;
      _refreshCloudPopupPosition();
    }
    final currentRoom = scene.roomAt(_player.worldPosition);
    if (currentRoom != null) {
      playerState.roomId = currentRoom.id;
      _emitHud();
    }
  }

  void _refreshCloudPopupPosition() {
    final hotspot = _arrivedHotspot;
    final controller = _cameraController;
    if (hotspot == null || controller == null) {
      cloudPopupNotifier.value = null;
      return;
    }

    final centerX = hotspot.left + (hotspot.width / 2);
    final topScreen = controller.worldToScreen(WorldPoint(centerX, hotspot.top));
    final bottomScreen = controller.worldToScreen(
      WorldPoint(centerX, hotspot.bottom),
    );
    cloudPopupNotifier.value = CloudPopupState(
      hotspot: hotspot,
      screenTopAnchor: Offset(topScreen.x, topScreen.y),
      screenBottomAnchor: Offset(bottomScreen.x, bottomScreen.y),
      actions: _buildCloudActions(hotspot),
    );
  }

  List<CloudActionOption> _buildCloudActions(Hotspot hotspot) {
    return hotspot.actionIds.map((actionId) {
      switch (actionId) {
        case ActionId.eatSnack:
          final hasSnack = playerState.snacks > 0;
          return CloudActionOption(
            actionId: actionId,
            label: actionId.label,
            enabled: hasSnack,
            disabledReason: hasSnack ? null : 'مفيش سناكس',
          );
        case ActionId.sharedMeal:
          final ready = mealState.isMealAvailableFor(playerState.id);
          return CloudActionOption(
            actionId: actionId,
            label: mealState.platedFor.contains(playerState.id)
                ? 'كل الطبق'
                : actionId.label,
            enabled: ready,
            disabledReason: ready ? null : 'لسه مفيش وجبة',
          );
        case ActionId.sleep:
          return CloudActionOption(
            actionId: actionId,
            label: actionId.label,
            enabled: true,
          );
        case ActionId.saveGame:
          return CloudActionOption(
            actionId: actionId,
            label: actionId.label,
            enabled: true,
          );
        case ActionId.steal:
          return CloudActionOption(
            actionId: actionId,
            label: actionId.label,
            enabled: true,
          );
        case ActionId.goOutside:
          return CloudActionOption(
            actionId: actionId,
            label: actionId.label,
            enabled: true,
          );
      }
    }).toList();
  }

  void _setSelectedComponent(HotspotId? selectedId) {
    for (final entry in _hotspotComponents.entries) {
      entry.value.isSelected = entry.key == selectedId;
    }
  }

  void _clearHotspotSelection() {
    _pendingHotspot = null;
    _arrivedHotspot = null;
    _setSelectedComponent(null);
    cloudPopupNotifier.value = null;
  }

  HudSnapshot _buildHudSnapshot() {
    final room = scene.roomById(playerState.roomId);
    return HudSnapshot(
      clockLabel: clock.formatArabic(),
      money: playerState.money,
      roomLabel: room.label,
      energy: playerState.energy,
      satiety: playerState.satiety,
      mood: playerState.mood,
      reputation: playerState.reputation,
      snacks: playerState.snacks,
      activeMealLabel: mealState.activeMealId?.arabicLabel,
      hasPlatedMeal: mealState.platedFor.contains(playerState.id),
    );
  }

  void _emitHud() {
    hudNotifier.value = _buildHudSnapshot();
  }

  @override
  void onRemove() {
    hudNotifier.dispose();
    zoomPercentNotifier.dispose();
    cloudPopupNotifier.dispose();
    feedbackNotifier.dispose();
    super.onRemove();
  }
}
