import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/character.dart';
import 'core/game_state.dart';
import 'core/world.dart';
import 'game/components/layered_character_renderer.dart';
import 'game/life_game.dart';
import 'save/save_service.dart';
import 'ui/character_select.dart';
import 'ui/feedback_banner.dart';
import 'ui/hotspot_cloud_overlay.dart';
import 'ui/hud_overlay.dart';
import 'ui/pause_menu.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep desktop windows freely resizable while locking landscape on mobile.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  runApp(const LowLevelApp());
}

class LowLevelApp extends StatefulWidget {
  const LowLevelApp({super.key, this.saveService});

  final SaveService? saveService;

  @override
  State<LowLevelApp> createState() => _LowLevelAppState();
}

class _LowLevelAppState extends State<LowLevelApp> {
  late final SaveService _saveService;
  LifeGame? _activeGame;
  Map<CharacterId, SaveSlotSummary> _slotSummaries = const {};

  @override
  void initState() {
    super.initState();
    _saveService = widget.saveService ?? SaveService(SharedPreferencesStore());
    _refreshSummaries();
    unawaited(_preloadCharacterAssets());
  }

  Future<void> _preloadCharacterAssets() async {
    try {
      await LayeredCharacterAssets.ensureLoaded();
    } catch (_) {
      // Headless tests gracefully fall back to labeled placeholder rectangles.
    }
  }

  Future<void> _refreshSummaries() async {
    final loaded = await _saveService.loadAllSummaries();
    if (!mounted) return;
    setState(() {
      _slotSummaries = loaded;
    });
  }

  Future<void> _startNewGame(CharacterDefinition definition) async {
    await _saveService.deleteSlot(definition.id);
    if (!mounted) return;
    setState(() {
      _activeGame = LifeGame(
        playerDefinition: definition,
        saveService: _saveService,
        onReturnToCharacterSelect: _returnToMenu,
      );
    });
  }

  Future<void> _continueGame(CharacterDefinition definition) async {
    final result = await _saveService.load(definition.id);
    if (!mounted) return;
    final GameSnapshot? snapshot = result.snapshot;
    setState(() {
      _activeGame = LifeGame(
        playerDefinition: definition,
        saveService: _saveService,
        initialSnapshot: snapshot,
        onReturnToCharacterSelect: _returnToMenu,
      );
    });
  }

  void _returnToMenu() {
    setState(() {
      _activeGame = null;
    });
    _refreshSummaries();
  }

  @override
  Widget build(BuildContext context) {
    final game = _activeGame;
    return MaterialApp(
      title: 'Low-Level',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: game == null
            ? CharacterSelectScreen(
                slotSummaries: _slotSummaries,
                onNewGame: _startNewGame,
                onContinueGame: _continueGame,
              )
            : Scaffold(
                body: GameWidget<LifeGame>(
                  key: ObjectKey(game),
                  game: game,
                  initialActiveOverlays: const [
                    LifeGame.hudOverlayId,
                    LifeGame.cloudOverlayId,
                    LifeGame.feedbackOverlayId,
                    LifeGame.pauseOverlayId,
                  ],
                  overlayBuilderMap: {
                    LifeGame.hudOverlayId: (_, g) => HudOverlay(game: g),
                    LifeGame.cloudOverlayId: (_, g) =>
                        HotspotCloudOverlay(game: g),
                    LifeGame.feedbackOverlayId: (_, g) =>
                        FeedbackBannerOverlay(game: g),
                    LifeGame.pauseOverlayId: (_, g) =>
                        PauseMenuOverlay(game: g),
                  },
                ),
              ),
      ),
    );
  }
}
