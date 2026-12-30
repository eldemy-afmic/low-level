import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/life_game.dart';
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
  late final LifeGame _game;

  @override
  void initState() {
    super.initState();
    _game = LifeGame();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Low-Level',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: GameWidget<LifeGame>(
            game: _game,
            initialActiveOverlays: const [
              LifeGame.hudOverlayId,
              LifeGame.cloudOverlayId,
              LifeGame.feedbackOverlayId,
            ],
            overlayBuilderMap: {
              LifeGame.hudOverlayId: (_, game) => HudOverlay(game: game),
              LifeGame.cloudOverlayId: (_, game) =>
                  HotspotCloudOverlay(game: game),
              LifeGame.feedbackOverlayId: (_, game) =>
                  FeedbackBannerOverlay(game: game),
            },
          ),
        ),
      ),
    );
  }
}
