# Current task

**Active state · Phase 7 layered male character system implemented · awaiting owner GUI verification**

Implemented Option A's **code-driven layered PNG tinting system** using the approved 25-year-old `أبو علي` base design, and customized **`سيف`** purely from Dart code (`lib/data/characters.dart`) with distinct height, skin tone, hoodie, trousers, closed slippers, burgundy cap, thicker brows, sneaky eyes, smirk, and clean-shaven face.

## Completed in this step

- Reserved earlier approved designs cleanly in `assets/images/characters/reserved_blue_shirt.jpg` and `reserved_black_hoodie_older.jpg`.
- Sliced approved `abu_ali_final.jpg` into 11 transparent tintable PNG layers in `assets/images/characters/base_male/` (registered in `pubspec.yaml`).
- Added pure Dart `CharacterAppearance` (`lib/core/appearance.dart`) with:
  - `skinColorHex`, `topColorHex`, `trousersColorHex`, `footwearStyle` (`flipFlops` / `closedSlippers` / `sneakers`), `footwearColorHex`, `showCap`, `capColorHex`, `hairColorHex`, `browColorHex`, `browThickness` (`thin` / `normal` / `thick`), `eyeStyle` (`normal` / `narrow` / `wide` / `sleepy`), `mouthStyle` (`smile` / `smirk` / `neutral` / `surprised` / `angry`), `beardStyle` (`none` / `douglas` / `mustache` / `full`), `beardColorHex`, `heightScale`.
- Built shared `LayeredCharacterRenderer` & `CharacterPortraitWidget` (`lib/game/components/layered_character_renderer.dart`), used by both Flame (`PlayerComponent`) and Character Select cards (`CharacterSelectScreen`).
- Added smooth Flame procedural animations (`idle` breathing, `walk` step bob/tilt/flip, `angry` shake, `surprised` reaction) triggered during stealing catches!
- Verified on Linux:
  - `flutter analyze` → **No issues found**
  - `flutter test` → **51/51 passed**

## Next step

1. Run `flutter run -d linux` and verify **أبو علي** and **سيف** on the Character Select cards and walking/reacting inside the house (with `بكرية` still using the placeholder until we generate her female base).
2. Share how you want **بكرية** (female base!) and the **house rooms/props** to look so we continue Phase 7 art cleanly.
