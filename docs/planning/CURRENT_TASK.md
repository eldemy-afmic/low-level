# Current task

**Active state · Phase 7 characters, rooms & props implemented · awaiting owner GUI verification**

All three playable/NPC characters (`أبو علي`, `بكرية`, `سيف`) are live as code-editable layered PNG sprites with procedural multi-part walk cycles, and all house rooms, doors, stairs, and 10 interactive props are upgraded from plain colored rectangles to cohesive `#2B2622`-outlined 2D cartoon art.

## Completed in this step

- **Room image asset wired for `اوضة أبو علي`:** Added [abu_ali_bedroom.jpg](../../assets/images/rooms/abu_ali_bedroom.jpg) (registered under `assets/images/rooms/` in `pubspec.yaml`), loaded non-blockingly via `RoomAssets.ensureLoaded()` in [room_component.dart](../../lib/game/components/room_component.dart) and [life_game.dart](../../lib/game/life_game.dart) with graceful fallback.
  - *Note to inspect on Linux:* The generated bedroom image has a slightly taller wood floor strip (~20% of room height) and left window extending ~60% down compared to the cutaway baseline. Check how well the props and walking feet align in `flutter run -d linux`.
- **Remaining rooms, hallway & stairwell art:** Because `image-generator` hit an `HTTP 429 RESOURCE_EXHAUSTED` quota limit (~4h reset) after generating `اوضة أبو علي`, the other rooms (`اوضة بكرية`, `اوضة سيف`, `الطُرقة`, `المطبخ`, `الريسبشن`, `السلم`) were built as cohesive `#2B2622`-outlined 2D cartoon vector `Canvas` interiors (windows, curtains/blinds, fairy lights, framed art, shelves, kitchen backsplash, wainscoting, plant, runner, plank/tile floors, paneled doors with brass knobs, outlined wooden stairs, RTL label badges). They can be swapped for generated PNGs later once quota resets if desired.
- **10 furniture/prop illustrations:** Replaced all placeholder rectangles in [hotspot_component.dart](../../lib/game/components/hotspot_component.dart) with detailed 2D cartoon vector props (3 beds, desk with laptop/notebook, vanity with mirror/perfume, stash chest with metal straps/brass padlock, fridge, snack counter, dining table with chairs/runner/bowl, front door with panels/peephole/handle), contact shadows, golden selection glow, and clean Arabic labels.
- **Verified on Linux:**
  - `flutter pub get` → succeeded
  - `flutter analyze` → **No issues found**
  - `flutter test` → **51/51 passed**

## Next step

1. Run `flutter run -d linux` and inspect:
   - `اوضة أبو علي` generated background alignment (floor line vs bed/desk and walking feet).
   - Remaining vector cartoon rooms (`اوضة بكرية`, `اوضة سيف`, `الطُرقة`, `المطبخ`, `الريسبشن`, `السلم`), paneled doors, and stairs.
   - All 10 props, contact shadows, golden selection glows, and prop/NPC floating clouds.
   - Whether you want to keep the cohesive vector rooms or generate matching PNG backgrounds for the other rooms after the `image-generator` quota resets (~4h).
2. Confirm when ready to plan the next milestone (**custom character characteristics** or **Phase 8: `flame_audio` SFX/music, balancing, Windows/Android polish**).
