import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:com_dmy_low_level/game/life_game.dart';
import 'package:com_dmy_low_level/main.dart';
import 'package:com_dmy_low_level/save/save_service.dart';
import 'package:com_dmy_low_level/ui/character_select.dart';
import 'package:com_dmy_low_level/ui/hotspot_cloud_overlay.dart';
import 'package:com_dmy_low_level/ui/pause_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Phase 6 opens Character Select with 3 Arabic cards and launches HUD with Pause button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final saveService = SaveService(InMemoryKeyValueStore());
    await tester.pumpWidget(LowLevelApp(saveService: saveService));
    await tester.pump();

    expect(find.text('اختار شخصيتك'), findsOneWidget);
    expect(find.text('أبو علي'), findsWidgets);
    expect(find.text('بكرية'), findsWidgets);
    expect(find.text('سيف'), findsWidgets);
    expect(find.text('ابدأ اللعب'), findsNWidgets(3));

    await tester.tap(find.text('ابدأ اللعب').first);
    await tester.pump();
    await tester.pump();

    expect(find.text('اليوم 1 · 06:00 ص'), findsOneWidget);
    expect(find.text('100 ج'), findsOneWidget);
    expect(find.text('الطاقة'), findsOneWidget);
    expect(find.text('الشبع'), findsOneWidget);
    expect(find.text('المزاج'), findsOneWidget);
    expect(find.text('السمعة'), findsOneWidget);
    expect(find.text('إيقاف'), findsOneWidget);
  });

  testWidgets('CharacterSelectScreen displays saved slot summary and Continue button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: CharacterSelectScreen(
          slotSummaries: const {
            CharacterId.omar: SaveSlotSummary(
              characterId: CharacterId.omar,
              hasSave: true,
              summaryLabel: 'اليوم 3 · 04:15 م · 215 ج',
            ),
          },
          onNewGame: (_) {},
          onContinueGame: (_) {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('اليوم 3 · 04:15 م · 215 ج'), findsOneWidget);
    expect(find.text('كمّل اللعب'), findsOneWidget);
    expect(find.text('لعبة جديدة'), findsOneWidget);
  });

  testWidgets('PauseMenuOverlay toggles visibility and shows Arabic actions', (
    tester,
  ) async {
    final game = LifeGame();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PauseMenuOverlay(game: game)),
      ),
    );

    expect(find.text('اللعبة متوقفة'), findsNothing);

    game.pauseGame();
    await tester.pump();

    expect(find.text('اللعبة متوقفة'), findsOneWidget);
    expect(find.text('كمّل'), findsOneWidget);
    expect(find.text('احفظ'), findsOneWidget);
    expect(find.text('ارجع للشخصيات'), findsOneWidget);

    await tester.tap(find.text('كمّل'));
    await tester.pump();
    expect(find.text('اللعبة متوقفة'), findsNothing);
  });

  testWidgets('HotspotCloudOverlay supports scalloped prop cloud, flip-below and distinct NPC cloud', (
    tester,
  ) async {
    final game = LifeGame();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HotspotCloudOverlay(game: game)),
      ),
    );

    expect(find.text('المكتب'), findsNothing);

    final desk = houseScene.hotspotById(HotspotId.omarDesk);

    game.cloudPopupNotifier.value = CloudPopupState(
      popupKey: 'hotspot_omarDesk',
      style: CloudStyle.prop,
      title: desk.label,
      screenTopAnchor: const Offset(364, 280),
      screenBottomAnchor: const Offset(364, 338),
      actions: const [
        CloudActionOption(
          actionId: ActionId.saveGame,
          label: 'احفظ',
          enabled: true,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('المكتب'), findsOneWidget);
    expect(find.text('احفظ'), findsOneWidget);
    final aboveRect = tester.getRect(find.byType(ElevatedButton));
    expect(aboveRect.bottom, lessThan(280));
    expect(aboveRect.center.dx, closeTo(364, 1.5));

    game.cloudPopupNotifier.value = const CloudPopupState(
      popupKey: 'npc_sara',
      style: CloudStyle.npc,
      title: 'بكرية',
      subtitle: 'العلاقة: +9',
      relationshipScore: 9,
      accentColorHex: 0xFFD65A8A,
      screenTopAnchor: Offset(180, 95),
      screenBottomAnchor: Offset(180, 185),
      actions: [
        CloudActionOption(
          actionId: ActionId.chat,
          label: 'دردش',
          enabled: true,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('بكرية'), findsOneWidget);
    expect(find.text('العلاقة: +9'), findsOneWidget);
    expect(find.text('دردش'), findsOneWidget);

    final belowRect = tester.getRect(find.byType(ElevatedButton));
    expect(belowRect.top, greaterThan(185));
    expect(belowRect.center.dx, closeTo(180, 1.5));
  });
}
