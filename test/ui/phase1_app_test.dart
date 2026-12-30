import 'package:com_dmy_low_level/core/world.dart';
import 'package:com_dmy_low_level/data/rooms.dart';
import 'package:com_dmy_low_level/game/life_game.dart';
import 'package:com_dmy_low_level/main.dart';
import 'package:com_dmy_low_level/ui/hotspot_cloud_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Phase 3 app launches with Egyptian Arabic RTL HUD', (
    tester,
  ) async {
    await tester.pumpWidget(const LowLevelApp());
    await tester.pump();

    expect(find.text('اليوم 1 · 06:00 ص'), findsOneWidget);
    expect(find.text('100 ج'), findsOneWidget);
    expect(find.text('سناكس: 1'), findsOneWidget);
    expect(find.text('الطاقة'), findsOneWidget);
    expect(find.text('الشبع'), findsOneWidget);
    expect(find.text('المزاج'), findsOneWidget);
    expect(find.text('السمعة'), findsOneWidget);
    expect(find.text('رجّع الصورة'), findsOneWidget);
  });

  testWidgets('HotspotCloudOverlay stays centered above hotspot and flips below when zoomed near top', (
    tester,
  ) async {
    final game = LifeGame();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HotspotCloudOverlay(game: game)),
      ),
    );

    // Hidden while walking / no arrived hotspot.
    expect(find.text('المكتب'), findsNothing);
    expect(find.text('احفظ'), findsNothing);

    final desk = houseScene.hotspotById(HotspotId.omarDesk);

    // Normal room space: cloud sits ABOVE the hotspot, centered on X=364.
    game.cloudPopupNotifier.value = CloudPopupState(
      hotspot: desk,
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
    await tester.pumpAndSettle();

    expect(find.text('المكتب'), findsOneWidget);
    expect(find.text('احفظ'), findsOneWidget);

    final aboveRect = tester.getRect(find.byType(ElevatedButton));
    expect(aboveRect.bottom, lessThan(280));
    expect(aboveRect.center.dx, closeTo(364, 1.0));

    // Zoomed near top edge: cloud flips BELOW the hotspot instead of overlapping it.
    game.cloudPopupNotifier.value = CloudPopupState(
      hotspot: desk,
      screenTopAnchor: const Offset(150, 95),
      screenBottomAnchor: const Offset(150, 185),
      actions: const [
        CloudActionOption(
          actionId: ActionId.saveGame,
          label: 'احفظ',
          enabled: true,
        ),
      ],
    );
    await tester.pumpAndSettle();

    final belowRect = tester.getRect(find.byType(ElevatedButton));
    expect(belowRect.top, greaterThan(185));
    expect(belowRect.center.dx, closeTo(150, 1.0));
  });
}
