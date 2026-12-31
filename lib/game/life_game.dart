import 'dart:async';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../core/action.dart';
import '../core/character.dart';
import '../core/appearance.dart';
import '../core/clock.dart';
import '../core/game_state.dart';
import '../core/npc_brain.dart';
import '../core/pathfinding.dart';
import '../core/rng.dart';
import '../core/rules.dart';
import '../core/scheduler.dart';
import '../core/social.dart';
import '../core/world.dart';
import '../data/characters.dart';
import '../data/rooms.dart';
import '../data/routines.dart';
import '../save/save_service.dart';
import 'camera/house_camera_controller.dart';
import 'components/hotspot_component.dart';
import 'components/layered_character_renderer.dart';
import 'components/player_component.dart';
import 'components/room_component.dart';
import 'components/speech_bubble_component.dart';
import 'components/target_marker_component.dart';

/// Immutable snapshot driving the Egyptian Arabic top HUD overlay.
class HudSnapshot {
  const HudSnapshot({
    required this.playerName,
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
    required this.groceryDutyLabel,
    required this.groceryAlarmActive,
  });

  final String playerName;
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
  final String? groceryDutyLabel;
  final bool groceryAlarmActive;
}

/// Visual style for the floating scalloped cartoon cloud.
enum CloudStyle {
  prop,
  npc,
}

/// Feedback banner message supporting calm info vs. red alarm styling.
class FeedbackMessage {
  const FeedbackMessage({
    required this.text,
    this.isAlarm = false,
  });

  final String text;
  final bool isAlarm;
}

/// Action entry shown inside the floating cloud popup.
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

/// Screen-space popup payload emitted when the player arrives at a hotspot or NPC.
class CloudPopupState {
  const CloudPopupState({
    required this.popupKey,
    required this.style,
    required this.title,
    required this.screenTopAnchor,
    required this.screenBottomAnchor,
    required this.actions,
    this.subtitle,
    this.relationshipScore,
    this.accentColorHex,
  });

  final String popupKey;
  final CloudStyle style;
  final String title;
  final String? subtitle;
  final int? relationshipScore;
  final int? accentColorHex;

  /// Screen position at the target's top-center edge.
  final Offset screenTopAnchor;

  /// Screen position at the target's bottom-center edge (used when flipped below).
  final Offset screenBottomAnchor;
  final List<CloudActionOption> actions;
}

/// Phase 6 Flame game shell: stealing with immediate victim/witness interrupts,
/// delayed 2-day trace checks, versioned per-character save slots, auto-save,
/// per-character manual save spots, and Pause menu.
class LifeGame extends FlameGame with ScrollDetector {
  LifeGame({
    this.scene = houseScene,
    this.spawnPoint = houseSpawnPoint,
    this.playerDefinition = omarDefinition,
    this.saveService,
    GameSnapshot? initialSnapshot,
    RngSource? rng,
    this.onReturnToCharacterSelect,
  }) : _pathfinder = Pathfinder(scene),
       _rng = rng ?? RandomRngSource(),
       _initialSnapshot = initialSnapshot,
       clock = GameClock(
         totalMinutes:
             initialSnapshot?.totalMinutes ?? GameClock.defaultStartMinutes,
       ),
       mealState = initialSnapshot != null
           ? initialSnapshot.restoreSharedMeals()
           : SharedMealState(
               currentDay: 1,
               assignedRunnerId: groceryRunnerForDay(1),
             ),
       scheduler = EventScheduler(),
       relationships = RelationshipBook() {
    for (final def in allCharacters) {
      final savedChar = initialSnapshot?.characters[def.id];
      if (savedChar != null) {
        allStates[def.id] = savedChar.state;
      } else {
        final initialRoom = def.id == playerDefinition.id
            ? RoomId.livingRoom
            : def.bedroomRoomId;
        allStates[def.id] = CharacterState(id: def.id, roomId: initialRoom);
      }

      if (def.id != playerDefinition.id) {
        npcRuntime[def.id] =
            initialSnapshot?.npcStates[def.id] ??
            NpcRuntimeState(characterId: def.id);
      }
    }

    if (initialSnapshot != null) {
      relationships.loadFromJson(initialSnapshot.relationshipsJson);
      scheduler.loadFromJsonList(initialSnapshot.scheduledEventsJson);
    } else {
      scheduleMealsForDay(scheduler, 1);
    }

    hudNotifier = ValueNotifier<HudSnapshot>(_buildHudSnapshot());
  }

  static const String hudOverlayId = 'hud';
  static const String cloudOverlayId = 'hotspot_cloud';
  static const String feedbackOverlayId = 'feedback';
  static const String pauseOverlayId = 'pause_menu';

  /// Confirmed real-time rate: 1 real second = 1 game minute.
  static const double secondsPerGameMinute = 1.0;

  final SceneDefinition scene;
  final WorldPoint spawnPoint;
  final CharacterDefinition playerDefinition;
  final SaveService? saveService;
  final RngSource _rng;
  final GameSnapshot? _initialSnapshot;
  final VoidCallback? onReturnToCharacterSelect;
  final Pathfinder _pathfinder;

  final GameClock clock;
  final Map<CharacterId, CharacterState> allStates = {};
  final Map<CharacterId, NpcRuntimeState> npcRuntime = {};
  final SharedMealState mealState;
  final EventScheduler scheduler;
  final RelationshipBook relationships;

  CharacterState get playerState => allStates[playerDefinition.id]!;

  HouseCameraController? _cameraController;
  final Map<CharacterId, PlayerComponent> _characterComponents = {};
  final Map<CharacterId, SpeechBubbleComponent> _speechBubbles = {};
  final Map<HotspotId, HotspotComponent> _hotspotComponents = {};
  late final TargetMarkerComponent _targetMarker;

  PlayerComponent get _player => _characterComponents[playerDefinition.id]!;

  Hotspot? _pendingHotspot;
  Hotspot? _arrivedHotspot;
  CharacterId? _pendingNpcId;
  CharacterId? _arrivedNpcId;
  double _minuteAccumulator = 0;

  late final ValueNotifier<HudSnapshot> hudNotifier;
  final ValueNotifier<int> zoomPercentNotifier = ValueNotifier<int>(100);
  final ValueNotifier<CloudPopupState?> cloudPopupNotifier =
      ValueNotifier<CloudPopupState?>(null);
  final ValueNotifier<FeedbackMessage?> feedbackNotifier =
      ValueNotifier<FeedbackMessage?>(null);
  final ValueNotifier<bool> isPausedNotifier = ValueNotifier<bool>(false);

  bool get isPaused => isPausedNotifier.value;

  @override
  Color backgroundColor() => const Color(0xFF1F242B);

  Future<void> _preloadSprites() async {
    try {
      await Future.wait([
        LayeredCharacterAssets.ensureLoaded(),
        RoomAssets.ensureLoaded(),
      ]);
    } catch (_) {
      // Headless tests gracefully fall back to vector/placeholder drawing.
    }
  }

  @override
  Future<void> onLoad() async {
    // Load layered sprites non-blockingly so overlays mount immediately.
    unawaited(_preloadSprites());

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

    // Spawn player + 2 autonomous NPC housemates (restoring saved coordinates if present).
    for (final def in allCharacters) {
      final isNpc = def.id != playerDefinition.id;
      final savedChar = _initialSnapshot?.characters[def.id];
      final initialPoint = savedChar != null
          ? WorldPoint(savedChar.x, savedChar.y)
          : (isNpc ? _initialNpcSpawn(def) : spawnPoint);

      final comp = PlayerComponent(
        characterId: def.id,
        initialPosition: initialPoint,
        label: def.name,
        bodyColor: Color(def.bodyColorHex),
        appearance: def.appearance,
        isNpc: isNpc,
        onArrived: isNpc ? null : _handlePlayerArrival,
        onCharacterTap: isNpc ? _handleNpcTap : null,
        onDrag: cameraController.panByScreenDelta,
      );
      if (isNpc && npcRuntime[def.id]?.isOutside == true) {
        comp.isHiddenOutside = true;
      }
      _characterComponents[def.id] = comp;
      await world.add(comp);

      final bubble = SpeechBubbleComponent(target: comp);
      _speechBubbles[def.id] = bubble;
      await world.add(bubble);
    }

    _emitHud();
  }

  WorldPoint _initialNpcSpawn(CharacterDefinition def) {
    final doorWp = scene.waypointsInRoom(def.bedroomRoomId).firstWhere(
      (wp) => wp.isDoor,
      orElse: () => scene.waypointsInRoom(def.bedroomRoomId).first,
    );
    return doorWp.position;
  }

  @override
  void update(double dt) {
    if (isPaused) return;
    super.update(dt);
    if (!isLoaded) return;

    var hudDirty = false;
    for (final entry in _characterComponents.entries) {
      final room = scene.roomAt(entry.value.worldPosition);
      if (room != null && allStates[entry.key]!.roomId != room.id) {
        allStates[entry.key]!.roomId = room.id;
        if (entry.key == playerDefinition.id) hudDirty = true;
      }
    }

    _minuteAccumulator += dt;
    while (_minuteAccumulator >= secondsPerGameMinute) {
      _minuteAccumulator -= secondsPerGameMinute;
      _stepOneMinute(isTimeSkip: false);
      hudDirty = true;
    }

    if (hudDirty) {
      _emitHud();
    }
    if (_arrivedNpcId != null || _arrivedHotspot != null) {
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
    if (isPaused) return;
    _cameraController?.onScroll(
      scrollDeltaY: info.scrollDelta.global.y,
      viewportPosition: info.eventPosition.widget,
    );
  }

  void resetCamera() {
    _cameraController?.resetToFit();
  }

  void dismissCloud() {
    _clearSelection();
  }

  void pauseGame() {
    _clearSelection();
    isPausedNotifier.value = true;
    _triggerAutoSave();
  }

  void resumeGame() {
    isPausedNotifier.value = false;
  }

  Future<void> saveGameManually() async {
    final service = saveService;
    if (service == null) return;
    await service.save(buildSnapshot());
    _speechBubbles[playerDefinition.id]?.show('اتحفظ!');
    feedbackNotifier.value = const FeedbackMessage(
      text: 'تم حفظ اللعبة في خانة الشخصية!',
    );
  }

  Future<void> saveAndReturnToMenu() async {
    final service = saveService;
    if (service != null) {
      await service.save(buildSnapshot());
    }
    isPausedNotifier.value = false;
    onReturnToCharacterSelect?.call();
  }

  /// Captures the full game state including scheduled events (e.g., 2-day steal traces).
  GameSnapshot buildSnapshot() {
    final savedCharacters = <CharacterId, SavedCharacterRecord>{};
    for (final def in allCharacters) {
      final state = allStates[def.id]!;
      final comp = _characterComponents[def.id];
      final pos = comp?.worldPosition ?? spawnPoint;
      savedCharacters[def.id] = SavedCharacterRecord(
        state: state,
        x: pos.x,
        y: pos.y,
      );
    }

    return GameSnapshot(
      playerCharacterId: playerDefinition.id,
      totalMinutes: clock.totalMinutes,
      characters: savedCharacters,
      relationshipsJson: relationships.toJson(),
      sharedMealsJson: mealState.toJson(),
      npcStates: Map<CharacterId, NpcRuntimeState>.from(npcRuntime),
      scheduledEventsJson: scheduler.toJsonList(),
      savedAtIso: DateTime.now().toIso8601String(),
    );
  }

  void _triggerAutoSave() {
    final service = saveService;
    if (service == null) return;
    unawaited(service.save(buildSnapshot()));
  }

  /// Executes an action confirmed from either the prop cloud or NPC social cloud.
  void confirmCloudAction(ActionId actionId) {
    if (isPaused) return;
    if (actionId == ActionId.chat && _arrivedNpcId != null) {
      _confirmChat(_arrivedNpcId!);
      return;
    }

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
        final eatingTogether = allStates.values.any(
          (s) => s.id != playerState.id && s.roomId == RoomId.livingRoom,
        );
        result = GameRules.executeSharedMeal(
          state: playerState,
          clock: clock,
          currentRoom: currentRoom,
          mealState: mealState,
          eatingTogether: eatingTogether,
        );
      case ActionId.goOutside:
        result = _handlePlayerFrontDoorExit();
      case ActionId.saveGame:
        unawaited(saveGameManually());
        _clearSelection();
        _emitHud();
        return;
      case ActionId.steal:
        result = _handleSteal(hotspot, currentRoom);
      case ActionId.chat:
        result = const ActionResult(success: false, message: '');
    }

    if (result.elapsedMinutes > 0) {
      _advanceOtherCharactersForSkip(result.elapsedMinutes);
      _ensureMealsScheduledForCurrentDay();
      _processDueEvents();
      _checkGroceryDeadline(isTimeSkip: true);
    }

    if (result.bubbleText != null) {
      _speechBubbles[playerDefinition.id]?.show(result.bubbleText!);
    }
    if (result.message.isNotEmpty) {
      feedbackNotifier.value = FeedbackMessage(
        text: result.message,
        isAlarm: result.isAlarm,
      );
    }
    _clearSelection();
    _emitHud();
    _triggerAutoSave();
  }

  ActionResult _handleSteal(Hotspot hotspot, RoomDefinition currentRoom) {
    final victimId = hotspot.ownerCharacterId;
    if (victimId == null || victimId == playerDefinition.id) {
      return const ActionResult(
        success: false,
        message: 'مينفعش تسرق من حاجتك!',
      );
    }
    final victimDef = characterById(victimId);
    final victimState = allStates[victimId]!;
    final defsMap = {for (final def in allCharacters) def.id: def};

    final result = GameRules.executeSteal(
      thief: playerState,
      thiefDefinition: playerDefinition,
      victim: victimState,
      victimDefinition: victimDef,
      allCharacters: allStates.values,
      definitions: defsMap,
      relationships: relationships,
      scheduler: scheduler,
      clock: clock,
      currentRoom: currentRoom,
    );

    if (result.targetBubbleText != null) {
      // Show angry reaction on victim or awake third-party witness.
      if (victimState.roomId == currentRoom.id &&
          !victimState.isSleeping &&
          !victimState.isFainted) {
        _speechBubbles[victimId]?.show(result.targetBubbleText!);
        _characterComponents[victimId]?.playReaction(
          mouth: MouthStyle.angry,
          eyes: EyeStyle.narrow,
          shake: true,
        );
      } else {
        for (final other in allStates.values) {
          if (other.id == playerDefinition.id || other.id == victimId) continue;
          if (other.roomId == currentRoom.id &&
              !other.isSleeping &&
              !other.isFainted) {
            _speechBubbles[other.id]?.show(result.targetBubbleText!);
            _characterComponents[other.id]?.playReaction(
              mouth: MouthStyle.angry,
              eyes: EyeStyle.narrow,
              shake: true,
            );
            break;
          }
        }
      }
    }
    if (result.isAlarm) {
      _characterComponents[playerDefinition.id]?.playReaction(
        mouth: MouthStyle.surprised,
        eyes: EyeStyle.wide,
        shake: true,
      );
    }

    return result;
  }

  void _confirmChat(CharacterId targetId) {
    final targetDef = characterById(targetId);
    final targetState = allStates[targetId]!;
    final result = GameRules.executeChat(
      actor: playerState,
      actorDefinition: playerDefinition,
      target: targetState,
      targetDefinition: targetDef,
      relationships: relationships,
      clock: clock,
      currentRoom: scene.roomById(playerState.roomId),
    );

    if (result.elapsedMinutes > 0) {
      _advanceOtherCharactersForSkip(result.elapsedMinutes);
      _ensureMealsScheduledForCurrentDay();
      _processDueEvents();
      _checkGroceryDeadline(isTimeSkip: true);
    }

    if (result.bubbleText != null) {
      _speechBubbles[playerDefinition.id]?.show(result.bubbleText!);
    }
    if (result.targetBubbleText != null) {
      _speechBubbles[targetId]?.show(result.targetBubbleText!);
    }
    feedbackNotifier.value = FeedbackMessage(
      text: result.message,
      isAlarm: result.isAlarm,
    );
    _clearSelection();
    _emitHud();
    _triggerAutoSave();
  }

  ActionResult _handlePlayerFrontDoorExit() {
    if (mealState.assignedRunnerId == playerDefinition.id &&
        mealState.pendingGroceryMealId != null &&
        !mealState.groceriesReady) {
      final mealLabel = mealState.pendingGroceryMealId!.arabicLabel;
      clock.advanceMinutes(NpcBrain.groceryOutsideDurationMinutes);
      GameRules.applyUniformDrain(
        playerState,
        NpcBrain.groceryOutsideDurationMinutes,
      );
      mealState.markGroceriesFetched();
      return ActionResult(
        success: true,
        elapsedMinutes: NpcBrain.groceryOutsideDurationMinutes,
        bubbleText: 'جبت الأكل!',
        message: 'رجعت بحاجات $mealLabel! الأكل جاهز لميعاده على السُفرة',
      );
    }

    return const ActionResult(
      success: true,
      bubbleText: 'الشارع مؤجل',
      message: 'مشاهد الشارع والمحل والشغل مؤجلة دلوقتي',
    );
  }

  void _stepOneMinute({required bool isTimeSkip}) {
    clock.advanceMinutes(1);

    final playerFainted = GameRules.applyUniformDrain(playerState, 1);
    if (playerFainted) {
      final result = GameRules.applyFaint(
        state: playerState,
        clock: clock,
        currentRoom: scene.roomById(playerState.roomId),
      );
      _speechBubbles[playerDefinition.id]?.show(
        result.bubbleText ?? 'أغمى عليا!',
      );
      feedbackNotifier.value = FeedbackMessage(
        text: result.message,
        isAlarm: true,
      );
      _clearSelection();
      _triggerAutoSave();
    }

    _ensureMealsScheduledForCurrentDay();
    _processDueEvents();
    _checkGroceryDeadline(isTimeSkip: isTimeSkip);
    _tickAllNpcs(isTimeSkip: isTimeSkip);
  }

  void _advanceOtherCharactersForSkip(int minutes) {
    final startTotal = clock.totalMinutes - minutes;
    for (var i = 1; i <= minutes; i++) {
      final simClock = GameClock(totalMinutes: startTotal + i);
      _tickAllNpcs(isTimeSkip: true, overrideClock: simClock);
    }
  }

  void _tickAllNpcs({required bool isTimeSkip, GameClock? overrideClock}) {
    final activeClock = overrideClock ?? clock;

    for (final def in allCharacters) {
      if (def.id == playerDefinition.id) continue;
      final state = allStates[def.id]!;
      final npc = npcRuntime[def.id]!;
      final comp = _characterComponents[def.id];

      final fainted = GameRules.applyUniformDrain(state, 1);
      if (fainted) {
        GameRules.applyFaint(
          state: state,
          clock: activeClock,
          currentRoom: scene.roomById(state.roomId),
        );
        _speechBubbles[def.id]?.show('أغمى عليا!');
      }

      final atTarget = comp != null && !comp.isWalking;
      final decision = NpcBrain.evaluateMinute(
        state: state,
        definition: def,
        npc: npc,
        clock: activeClock,
        mealState: mealState,
        routine: routineForCharacter(def.id, def.bedroomRoomId),
        scene: scene,
        atTarget: atTarget,
      );

      if (decision.steppedOutside && comp != null) {
        comp.isHiddenOutside = true;
      }
      if (decision.returnedWithGroceries && comp != null) {
        comp.isHiddenOutside = false;
        final doorPos = scene.waypointById(wpFrontDoor).position;
        comp.teleportTo(doorPos);
        state.roomId = RoomId.livingRoom;
      }
      if (decision.feedbackMessage != null) {
        feedbackNotifier.value = FeedbackMessage(
          text: decision.feedbackMessage!,
        );
      }
      if (decision.bubbleText != null) {
        _speechBubbles[def.id]?.show(decision.bubbleText!);
      }

      if (comp != null &&
          !npc.isOutside &&
          (decision.moveToHotspot != null || decision.moveToRoom != null)) {
        _commandNpcMove(
          def.id,
          comp,
          decision.moveToRoom,
          decision.moveToHotspot,
          snap: isTimeSkip,
        );
      }
    }
  }

  void _commandNpcMove(
    CharacterId id,
    PlayerComponent comp,
    RoomId? targetRoomId,
    HotspotId? targetHotspotId, {
    required bool snap,
  }) {
    if (targetHotspotId != null) {
      final hotspot = scene.hotspotById(targetHotspotId);
      final route = _pathfinder.resolveHotspotRoute(comp.worldPosition, hotspot);
      if (snap && route.destination != null) {
        comp.teleportTo(route.destination!);
        allStates[id]!.roomId = hotspot.roomId;
      } else {
        comp.followPath(route.points);
      }
      return;
    }

    if (targetRoomId != null) {
      final waypoints = scene.waypointsInRoom(targetRoomId);
      if (waypoints.isEmpty) return;
      final dest = waypoints[waypoints.length ~/ 2].position;
      if (snap) {
        comp.teleportTo(dest);
        allStates[id]!.roomId = targetRoomId;
      } else {
        final route = _pathfinder.resolveFloorRoute(comp.worldPosition, dest);
        if (route != null) comp.followPath(route.points);
      }
    }
  }

  void _ensureMealsScheduledForCurrentDay() {
    if (clock.day != mealState.currentDay) {
      mealState.currentDay = clock.day;
      mealState.assignedRunnerId = groceryRunnerForDay(clock.day);
      mealState.groceriesReady = false;
      mealState.activeMealId = null;
      mealState.eatenBy.clear();
      mealState.pendingGroceryMealId = null;
      mealState.groceryDeadlineMinute = null;
      mealState.groceryAlarmFired = false;
      mealState.lastMealCancelled = false;
      scheduleMealsForDay(scheduler, clock.day);
    }
  }

  void _processDueEvents() {
    final due = scheduler.drainDue(clock.totalMinutes);
    var shouldSave = false;

    for (final event in due) {
      if (event.type == ScheduledEventType.mealPrep) {
        final mealId = _mealFromPayload(event.payload);
        mealState.beginGroceryDuty(
          mealId,
          event.triggerAtMinute,
          GameRules.groceryGraceMinutes,
        );
        final runner = mealState.assignedRunnerId;
        final runnerName = characterById(runner).name;
        if (runner == playerDefinition.id) {
          feedbackNotifier.value = FeedbackMessage(
            text:
                'دورك تجيب حاجات ${mealId.arabicLabel} من باب الشقة (معاك 15 دقيقة!)',
          );
          _speechBubbles[runner]?.show('لازم أنزل أجيب الأكل');
        } else {
          feedbackNotifier.value = FeedbackMessage(
            text: 'دور $runnerName يجيب حاجات ${mealId.arabicLabel} من بره',
          );
        }
        shouldSave = true;
      } else if (event.type == ScheduledEventType.mealStart) {
        final mealId = _mealFromPayload(event.payload);
        if (mealState.groceriesReady) {
          mealState.startMeal(mealId);
          for (final id in allStates.keys) {
            if (allStates[id]!.roomId != RoomId.livingRoom) {
              mealState.platedFor.add(id);
            }
          }
          feedbackNotifier.value = FeedbackMessage(
            text: '${mealId.arabicLabel} جاهز على السُفرة في الريسبشن!',
          );
        } else {
          mealState.cancelMissedMeal();
          feedbackNotifier.value = FeedbackMessage(
            text:
                'معاد ${mealId.arabicLabel} فات ومحدش جاب الأكل — محدش هياكل الوجبة دي!',
            isAlarm: true,
          );
          _speechBubbles[playerDefinition.id]?.show('مفيش أكل!');
        }
        shouldSave = true;
      } else if (event.type == ScheduledEventType.stealTrace) {
        final thiefId = event.actorId ?? playerDefinition.id;
        final victimId = event.targetId;
        if (victimId != null) {
          final result = GameRules.resolveStealTrace(
            thief: allStates[thiefId]!,
            thiefDefinition: characterById(thiefId),
            victimDefinition: characterById(victimId),
            relationships: relationships,
            rng: _rng,
          );
          feedbackNotifier.value = FeedbackMessage(
            text: result.message,
            isAlarm: result.isAlarm,
          );
          if (result.bubbleText != null) {
            _speechBubbles[thiefId]?.show(result.bubbleText!);
          }
          shouldSave = true;
        }
      }
    }

    if (shouldSave) {
      _triggerAutoSave();
    }
  }

  void _checkGroceryDeadline({required bool isTimeSkip}) {
    final pendingMeal = mealState.pendingGroceryMealId;
    final deadline = mealState.groceryDeadlineMinute;
    if (pendingMeal == null ||
        deadline == null ||
        mealState.groceriesReady ||
        mealState.groceryAlarmFired) {
      return;
    }

    if (clock.totalMinutes >= deadline) {
      mealState.groceryAlarmFired = true;
      final runnerId = mealState.assignedRunnerId;
      final runnerDef = characterById(runnerId);
      final runnerState = allStates[runnerId]!;
      final alarmResult = GameRules.applyGroceryLatePenalty(
        runner: runnerState,
        runnerDefinition: runnerDef,
        mealId: pendingMeal,
      );

      feedbackNotifier.value = FeedbackMessage(
        text: alarmResult.message,
        isAlarm: true,
      );
      _speechBubbles[runnerId]?.show(alarmResult.bubbleText ?? 'اتأخرت!');

      final frontDoor = scene.hotspotById(HotspotId.livingFrontDoor);
      if (runnerId == playerDefinition.id) {
        _clearSelection();
        _pendingHotspot = frontDoor;
        _setSelectedHotspot(frontDoor.id);
        final route = _pathfinder.resolveHotspotRoute(
          _player.worldPosition,
          frontDoor,
        );
        _targetMarker.showAt(route.destination!);
        _player.followPath(route.points);
      } else {
        final comp = _characterComponents[runnerId];
        if (comp != null) {
          _commandNpcMove(
            runnerId,
            comp,
            RoomId.livingRoom,
            HotspotId.livingFrontDoor,
            snap: isTimeSkip,
          );
        }
      }
      _triggerAutoSave();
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
    if (isPaused) return;
    final route = _pathfinder.resolveFloorRoute(
      _player.worldPosition,
      worldPoint,
    );
    if (route == null || route.points.isEmpty) return;

    _clearSelection();
    _targetMarker.showAt(route.destination!);
    _player.followPath(route.points);
  }

  void _handleHotspotTap(Hotspot hotspot) {
    if (isPaused) return;
    _clearSelection();
    _setSelectedHotspot(hotspot.id);
    _pendingHotspot = hotspot;

    final route = _pathfinder.resolveHotspotRoute(
      _player.worldPosition,
      hotspot,
    );
    final destination = route.destination!;

    if (_player.worldPosition.distanceTo(destination) <= 2.0) {
      _targetMarker.hide();
      _arrivedHotspot = hotspot;
      _refreshCloudPopupPosition();
      return;
    }

    _targetMarker.showAt(destination);
    _player.followPath(route.points);
  }

  void _handleNpcTap(CharacterId npcId) {
    if (isPaused) return;
    final npcComp = _characterComponents[npcId];
    if (npcComp == null || npcComp.isHiddenOutside) return;

    _clearSelection();
    npcComp.isSelected = true;
    _pendingNpcId = npcId;

    final npcPos = npcComp.worldPosition;
    final approachOffset = npcPos.x < 640 ? 44.0 : -44.0;
    final targetPoint = WorldPoint(npcPos.x + approachOffset, npcPos.y);
    final route = _pathfinder.resolveFloorRoute(
      _player.worldPosition,
      targetPoint,
    );

    if (route == null ||
        _player.worldPosition.distanceTo(route.destination ?? npcPos) <= 12.0) {
      _targetMarker.hide();
      _arrivedNpcId = npcId;
      _refreshCloudPopupPosition();
      return;
    }

    _targetMarker.showAt(route.destination!);
    _player.followPath(route.points);
  }

  void _handlePlayerArrival() {
    _targetMarker.hide();
    if (_pendingHotspot != null) {
      _arrivedHotspot = _pendingHotspot;
      _refreshCloudPopupPosition();
    } else if (_pendingNpcId != null) {
      _arrivedNpcId = _pendingNpcId;
      _refreshCloudPopupPosition();
    }

    final currentRoom = scene.roomAt(_player.worldPosition);
    if (currentRoom != null) {
      playerState.roomId = currentRoom.id;
      _emitHud();
    }
  }

  void _refreshCloudPopupPosition() {
    final controller = _cameraController;
    if (controller == null) {
      cloudPopupNotifier.value = null;
      return;
    }

    final npcId = _arrivedNpcId;
    if (npcId != null) {
      final comp = _characterComponents[npcId];
      if (comp == null || comp.isHiddenOutside) {
        cloudPopupNotifier.value = null;
        return;
      }
      final def = characterById(npcId);
      final score = relationships.score(playerDefinition.id, npcId);
      final cooldown = relationships.chatCooldownRemaining(
        playerDefinition.id,
        npcId,
        clock.totalMinutes,
      );
      final sameRoom = playerState.roomId == allStates[npcId]!.roomId;
      final canChat = sameRoom && cooldown == 0;

      final topScreen = controller.worldToScreen(
        WorldPoint(comp.position.x, comp.position.y - comp.size.y),
      );
      final bottomScreen = controller.worldToScreen(
        WorldPoint(comp.position.x, comp.position.y),
      );

      cloudPopupNotifier.value = CloudPopupState(
        popupKey: 'npc_${npcId.name}',
        style: CloudStyle.npc,
        title: def.name,
        subtitle: 'العلاقة: ${score >= 0 ? '+$score' : '$score'}',
        relationshipScore: score,
        accentColorHex: def.bodyColorHex,
        screenTopAnchor: Offset(topScreen.x, topScreen.y),
        screenBottomAnchor: Offset(bottomScreen.x, bottomScreen.y),
        actions: [
          CloudActionOption(
            actionId: ActionId.chat,
            label: 'دردش',
            enabled: canChat,
            disabledReason: !sameRoom
                ? (def.isFemale ? 'قرّب منها الأول' : 'قرّب منه الأول')
                : (cooldown > 0 ? 'استنى $cooldown د' : null),
          ),
        ],
      );
      return;
    }

    final hotspot = _arrivedHotspot;
    if (hotspot == null) {
      cloudPopupNotifier.value = null;
      return;
    }

    final centerX = hotspot.left + (hotspot.width / 2);
    final topScreen = controller.worldToScreen(WorldPoint(centerX, hotspot.top));
    final bottomScreen = controller.worldToScreen(
      WorldPoint(centerX, hotspot.bottom),
    );
    cloudPopupNotifier.value = CloudPopupState(
      popupKey: 'hotspot_${hotspot.id.name}',
      style: CloudStyle.prop,
      title: hotspot.label,
      screenTopAnchor: Offset(topScreen.x, topScreen.y),
      screenBottomAnchor: Offset(bottomScreen.x, bottomScreen.y),
      actions: _buildHotspotActions(hotspot),
    );
  }

  List<CloudActionOption> _buildHotspotActions(Hotspot hotspot) {
    final options = <CloudActionOption>[];
    for (final actionId in hotspot.actionIds) {
      // Confirmed rule: own save prop shows ONLY Save; another character's prop shows ONLY Steal.
      if (actionId == ActionId.saveGame &&
          hotspot.saveSpotOwnerId != playerDefinition.id) {
        continue;
      }
      if (actionId == ActionId.steal &&
          hotspot.ownerCharacterId == playerDefinition.id) {
        continue;
      }

      switch (actionId) {
        case ActionId.eatSnack:
          final hasSnack = playerState.snacks > 0;
          options.add(
            CloudActionOption(
              actionId: actionId,
              label: actionId.label,
              enabled: hasSnack,
              disabledReason: hasSnack ? null : 'مفيش سناكس',
            ),
          );
        case ActionId.sharedMeal:
          final ready = mealState.isMealAvailableFor(playerState.id);
          final alreadyAte =
              !mealState.platedFor.contains(playerState.id) &&
              mealState.activeMealId != null &&
              mealState.eatenBy.contains(playerState.id);
          options.add(
            CloudActionOption(
              actionId: actionId,
              label: mealState.platedFor.contains(playerState.id)
                  ? 'كل الطبق'
                  : actionId.label,
              enabled: ready,
              disabledReason: ready
                  ? null
                  : (alreadyAte ? 'أكلت خلاص' : 'لسه مفيش وجبة'),
            ),
          );
        case ActionId.goOutside:
          final onGroceryDuty =
              mealState.assignedRunnerId == playerDefinition.id &&
              mealState.pendingGroceryMealId != null &&
              !mealState.groceriesReady;
          options.add(
            CloudActionOption(
              actionId: actionId,
              label: onGroceryDuty ? 'هات الأكل' : actionId.label,
              enabled: true,
            ),
          );
        case ActionId.steal:
          final victimId = hotspot.ownerCharacterId;
          final hasMoney =
              victimId != null &&
              (allStates[victimId]?.money ?? 0) >= GameRules.stealAmount;
          options.add(
            CloudActionOption(
              actionId: actionId,
              label: actionId.label,
              enabled: hasMoney,
              disabledReason: hasMoney ? null : 'مفيش 50 ج',
            ),
          );
        case ActionId.sleep:
        case ActionId.saveGame:
        case ActionId.chat:
          options.add(
            CloudActionOption(
              actionId: actionId,
              label: actionId.label,
              enabled: true,
            ),
          );
      }
    }
    return options;
  }

  void _setSelectedHotspot(HotspotId? selectedId) {
    for (final entry in _hotspotComponents.entries) {
      entry.value.isSelected = entry.key == selectedId;
    }
  }

  void _clearSelection() {
    _pendingHotspot = null;
    _arrivedHotspot = null;
    _pendingNpcId = null;
    _arrivedNpcId = null;
    _setSelectedHotspot(null);
    for (final comp in _characterComponents.values) {
      comp.isSelected = false;
    }
    cloudPopupNotifier.value = null;
  }

  HudSnapshot _buildHudSnapshot() {
    final room = scene.roomById(playerState.roomId);
    final pendingMeal = mealState.pendingGroceryMealId;
    final playerOwesGroceries =
        pendingMeal != null &&
        !mealState.groceriesReady &&
        mealState.assignedRunnerId == playerDefinition.id;

    return HudSnapshot(
      playerName: playerDefinition.name,
      clockLabel: clock.formatArabic(),
      money: playerState.money,
      roomLabel: room.label,
      energy: playerState.energy,
      satiety: playerState.satiety,
      mood: playerState.mood,
      reputation: playerState.reputation,
      snacks: playerState.snacks,
      activeMealLabel:
          (mealState.activeMealId != null &&
              !mealState.eatenBy.contains(playerState.id))
          ? mealState.activeMealId!.arabicLabel
          : null,
      hasPlatedMeal: mealState.platedFor.contains(playerState.id),
      groceryDutyLabel: playerOwesGroceries
          ? (mealState.groceryAlarmFired
                ? 'إنذار: هات ${pendingMeal.arabicLabel}!'
                : 'هات ${pendingMeal.arabicLabel}')
          : null,
      groceryAlarmActive: playerOwesGroceries && mealState.groceryAlarmFired,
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
    isPausedNotifier.dispose();
    super.onRemove();
  }
}
