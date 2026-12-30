import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/character.dart';
import 'game/life_game.dart';
import 'ui/character_select.dart';
import 'ui/feedback_banner.dart';
import 'ui/hotspot_cloud_overlay.dart';
import 'ui/hud_overlay.dart';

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
  const LowLevelApp({super.key});

  @override
  State<LowLevelApp> createState() => _LowLevelAppState();
}

class _LowLevelAppState extends State<LowLevelApp> {
  LifeGame? _activeGame;

  void _startWithCharacter(CharacterDefinition definition) {
    setState(() {
      _activeGame = LifeGame(
        playerDefinition: definition,
        onReturnToCharacterSelect: _returnToMenu,
      );
    });
  }

  void _returnToMenu() {
    setState(() {
      _activeGame = null;
    });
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
            ? CharacterSelectScreen(onSelectCharacter: _startWithCharacter)
            : Scaffold(
                body: GameWidget<LifeGame>(
                  key: ValueKey(game.playerDefinition.id),
                  game: game,
                  initialActiveOverlays: const [
                    LifeGame.hudOverlayId,
                    LifeGame.cloudOverlayId,
                    LifeGame.feedbackOverlayId,
                  ],
                  overlayBuilderMap: {
                    LifeGame.hudOverlayId: (_, g) => HudOverlay(game: g),
                    LifeGame.cloudOverlayId: (_, g) =>
                        HotspotCloudOverlay(game: g),
                    LifeGame.feedbackOverlayId: (_, g) =>
                        FeedbackBannerOverlay(game: g),
                  },
                ),
              ),
      ),
    );
  }
}
