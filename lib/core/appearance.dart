/// Pure Dart character visual appearance configuration for layered PNG tinting.
///
/// Change skin tone, height, top/trousers/cap colors, footwear style,
/// eyebrow thickness, eye/mouth expressions and beard style purely in data.
library;

/// Footwear style rendered over the character's feet.
enum FootwearStyle {
  flipFlops,
  closedSlippers,
  sneakers,
}

/// Eyebrow weight/thickness customization.
enum BrowThickness {
  thin,
  normal,
  thick,
}

/// Eye expression style.
enum EyeStyle {
  normal,
  narrow,
  wide,
  sleepy,
}

/// Mouth expression style.
enum MouthStyle {
  smile,
  smirk,
  neutral,
  surprised,
  angry,
}

/// Facial hair style toggled on top of the clean-shaven skin layer.
enum BeardStyle {
  none,
  douglas,
  mustache,
  full,
}

/// Which sliced layered PNG base set a character tints and composes.
enum CharacterLayerSet {
  abuAliHoodie,
  saifQuarterZipPolo,
  bakriyaHijabHoodie,
}

/// Complete code-driven appearance spec for a layered base character sprite.
class CharacterAppearance {
  const CharacterAppearance({
    required this.skinColorHex,
    required this.topColorHex,
    required this.trousersColorHex,
    required this.footwearColorHex,
    this.footwearStyle = FootwearStyle.flipFlops,
    this.showCap = true,
    this.capColorHex = 0xFF323438,
    this.hairColorHex = 0xFF3A2A22,
    this.browColorHex = 0xFF2B201A,
    this.browThickness = BrowThickness.normal,
    this.eyeStyle = EyeStyle.normal,
    this.mouthStyle = MouthStyle.smile,
    this.beardStyle = BeardStyle.none,
    this.beardColorHex = 0xFF3A2A22,
    this.heightScale = 1.0,
    this.usesMaleBase = true,
    this.layerSet = CharacterLayerSet.abuAliHoodie,
    this.customCutoutAsset,
  });

  final int skinColorHex;
  final int topColorHex;
  final int trousersColorHex;
  final int footwearColorHex;
  final FootwearStyle footwearStyle;
  final bool showCap;
  final int capColorHex;
  final int hairColorHex;
  final int browColorHex;
  final BrowThickness browThickness;
  final EyeStyle eyeStyle;
  final MouthStyle mouthStyle;
  final BeardStyle beardStyle;
  final int beardColorHex;

  /// Relative character height multiplier anchored at the feet (`0.85..1.15`).
  final double heightScale;

  /// Whether the `base_male` layered PNG set is used (female base can be added next).
  final bool usesMaleBase;

  /// Selects which editable transparent PNG layer pack this character uses.
  final CharacterLayerSet layerSet;

  /// Optional dedicated transparent PNG cutout overriding tinted base layers
  /// while keeping procedural Flame leg-stride and reaction animations.
  final String? customCutoutAsset;

  CharacterAppearance copyWith({
    int? skinColorHex,
    int? topColorHex,
    int? trousersColorHex,
    int? footwearColorHex,
    FootwearStyle? footwearStyle,
    bool? showCap,
    int? capColorHex,
    int? hairColorHex,
    int? browColorHex,
    BrowThickness? browThickness,
    EyeStyle? eyeStyle,
    MouthStyle? mouthStyle,
    BeardStyle? beardStyle,
    int? beardColorHex,
    double? heightScale,
    bool? usesMaleBase,
    CharacterLayerSet? layerSet,
    String? customCutoutAsset,
  }) {
    return CharacterAppearance(
      skinColorHex: skinColorHex ?? this.skinColorHex,
      topColorHex: topColorHex ?? this.topColorHex,
      trousersColorHex: trousersColorHex ?? this.trousersColorHex,
      footwearColorHex: footwearColorHex ?? this.footwearColorHex,
      footwearStyle: footwearStyle ?? this.footwearStyle,
      showCap: showCap ?? this.showCap,
      capColorHex: capColorHex ?? this.capColorHex,
      hairColorHex: hairColorHex ?? this.hairColorHex,
      browColorHex: browColorHex ?? this.browColorHex,
      browThickness: browThickness ?? this.browThickness,
      eyeStyle: eyeStyle ?? this.eyeStyle,
      mouthStyle: mouthStyle ?? this.mouthStyle,
      beardStyle: beardStyle ?? this.beardStyle,
      beardColorHex: beardColorHex ?? this.beardColorHex,
      heightScale: heightScale ?? this.heightScale,
      usesMaleBase: usesMaleBase ?? this.usesMaleBase,
      layerSet: layerSet ?? this.layerSet,
      customCutoutAsset: customCutoutAsset ?? this.customCutoutAsset,
    );
  }
}

