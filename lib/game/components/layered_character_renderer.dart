import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/appearance.dart';

/// Holds decoded transparent PNG layers for all customizable character base sets.
class LayeredCharacterAssets {
  LayeredCharacterAssets._();

  static const String _abuAliPath = 'assets/images/characters/base_male';
  static const String _saifPath = 'assets/images/characters/saif_layers';
  static const String _bakriyaPath = 'assets/images/characters/bakriya_layers';

  static LayeredCharacterAssets? _instance;
  static Future<LayeredCharacterAssets>? _loadingFuture;

  /// Notifies Flutter widgets (e.g. Character Select cards) once images decode.
  static final ValueNotifier<bool> loadedNotifier = ValueNotifier<bool>(false);

  static LayeredCharacterAssets? get instance => _instance;

  // --- Abu Ali hoodie base layers ---
  late final ui.Image skin;
  late final ui.Image top;
  late final ui.Image pants;
  late final ui.Image footwearFlipFlops;
  late final ui.Image cap;
  late final ui.Image hair;
  late final ui.Image brows;
  late final ui.Image beardDouglas;
  late final ui.Image faceWhites;
  late final ui.Image outlines;

  // --- Saif long-sleeve quarter-zip polo base layers ---
  late final ui.Image saifSkin;
  late final ui.Image saifTop;
  late final ui.Image saifPants;
  late final ui.Image saifFootwear;
  late final ui.Image saifHair;
  late final ui.Image saifBrows;
  late final ui.Image saifFaceWhites;
  late final ui.Image saifZipper;
  late final ui.Image saifOutlines;

  // --- Bakriya hijab + hoodie base layers ---
  late final ui.Image bakriyaSkin;
  late final ui.Image bakriyaHijab;
  late final ui.Image bakriyaTop;
  late final ui.Image bakriyaPants;
  late final ui.Image bakriyaFootwear;
  late final ui.Image bakriyaBrows;
  late final ui.Image bakriyaFaceWhites;
  late final ui.Image bakriyaOutlines;

  double get aspectRatio => skin.width / skin.height;

  double aspectRatioFor(CharacterAppearance app) {
    switch (app.layerSet) {
      case CharacterLayerSet.saifQuarterZipPolo:
        return saifSkin.width / saifSkin.height;
      case CharacterLayerSet.bakriyaHijabHoodie:
        return bakriyaSkin.width / bakriyaSkin.height;
      case CharacterLayerSet.abuAliHoodie:
        return aspectRatio;
    }
  }

  static Future<LayeredCharacterAssets> ensureLoaded() {
    if (_instance != null) return Future.value(_instance!);
    return _loadingFuture ??= _loadAll();
  }

  static Future<LayeredCharacterAssets> _loadAll() async {
    final assets = LayeredCharacterAssets._();
    final results = await Future.wait([
      // Abu Ali base (0..9)
      _decode('$_abuAliPath/skin_layer.png'),
      _decode('$_abuAliPath/top_layer.png'),
      _decode('$_abuAliPath/pants_layer.png'),
      _decode('$_abuAliPath/footwear_flipflops.png'),
      _decode('$_abuAliPath/cap_layer.png'),
      _decode('$_abuAliPath/hair_layer.png'),
      _decode('$_abuAliPath/brows_layer.png'),
      _decode('$_abuAliPath/beard_douglas.png'),
      _decode('$_abuAliPath/face_whites.png'),
      _decode('$_abuAliPath/outlines.png'),
      // Saif long-sleeve polo base (10..18)
      _decode('$_saifPath/skin_layer.png'),
      _decode('$_saifPath/top_layer.png'),
      _decode('$_saifPath/pants_layer.png'),
      _decode('$_saifPath/footwear_layer.png'),
      _decode('$_saifPath/hair_layer.png'),
      _decode('$_saifPath/brows_layer.png'),
      _decode('$_saifPath/face_whites.png'),
      _decode('$_saifPath/zipper_details.png'),
      _decode('$_saifPath/outlines.png'),
      // Bakriya base (19..26)
      _decode('$_bakriyaPath/skin_layer.png'),
      _decode('$_bakriyaPath/hijab_layer.png'),
      _decode('$_bakriyaPath/top_layer.png'),
      _decode('$_bakriyaPath/pants_layer.png'),
      _decode('$_bakriyaPath/footwear_layer.png'),
      _decode('$_bakriyaPath/brows_layer.png'),
      _decode('$_bakriyaPath/face_whites.png'),
      _decode('$_bakriyaPath/outlines.png'),
    ]);

    assets.skin = results[0];
    assets.top = results[1];
    assets.pants = results[2];
    assets.footwearFlipFlops = results[3];
    assets.cap = results[4];
    assets.hair = results[5];
    assets.brows = results[6];
    assets.beardDouglas = results[7];
    assets.faceWhites = results[8];
    assets.outlines = results[9];

    assets.saifSkin = results[10];
    assets.saifTop = results[11];
    assets.saifPants = results[12];
    assets.saifFootwear = results[13];
    assets.saifHair = results[14];
    assets.saifBrows = results[15];
    assets.saifFaceWhites = results[16];
    assets.saifZipper = results[17];
    assets.saifOutlines = results[18];

    assets.bakriyaSkin = results[19];
    assets.bakriyaHijab = results[20];
    assets.bakriyaTop = results[21];
    assets.bakriyaPants = results[22];
    assets.bakriyaFootwear = results[23];
    assets.bakriyaBrows = results[24];
    assets.bakriyaFaceWhites = results[25];
    assets.bakriyaOutlines = results[26];

    _instance = assets;
    loadedNotifier.value = true;
    return assets;
  }

  static Future<ui.Image> _decode(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}

/// Renders a [CharacterAppearance] onto a [Canvas] using tinted transparent
/// PNG layers so skin tone, shirt/hoodie color, trousers color, shoe color,
/// hair color, eyebrow color and cap/beard toggles all edit cleanly in code.
class LayeredCharacterRenderer {
  const LayeredCharacterRenderer._();

  static void paint({
    required Canvas canvas,
    required Rect dst,
    required LayeredCharacterAssets assets,
    required CharacterAppearance appearance,
    MouthStyle? overrideMouth,
    EyeStyle? overrideEyes,
  }) {
    switch (appearance.layerSet) {
      case CharacterLayerSet.saifQuarterZipPolo:
        _paintSaifPolo(canvas, dst, assets, appearance, overrideMouth, overrideEyes);
      case CharacterLayerSet.bakriyaHijabHoodie:
        _paintBakriyaHijab(canvas, dst, assets, appearance, overrideMouth, overrideEyes);
      case CharacterLayerSet.abuAliHoodie:
        _paintAbuAliHoodie(canvas, dst, assets, appearance, overrideMouth, overrideEyes);
    }
  }

  static void _paintBakriyaHijab(
    Canvas canvas,
    Rect dst,
    LayeredCharacterAssets assets,
    CharacterAppearance appearance,
    MouthStyle? overrideMouth,
    EyeStyle? overrideEyes,
  ) {
    final src = Rect.fromLTWH(
      0,
      0,
      assets.bakriyaSkin.width.toDouble(),
      assets.bakriyaSkin.height.toDouble(),
    );

    void drawTinted(ui.Image image, int colorHex) {
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(Color(colorHex), BlendMode.modulate),
      );
    }

    drawTinted(assets.bakriyaSkin, appearance.skinColorHex);
    drawTinted(assets.bakriyaFootwear, appearance.footwearColorHex);
    drawTinted(assets.bakriyaPants, appearance.trousersColorHex);
    drawTinted(assets.bakriyaTop, appearance.topColorHex);
    drawTinted(assets.bakriyaHijab, appearance.capColorHex);
    drawTinted(assets.bakriyaBrows, appearance.browColorHex);

    canvas.drawImageRect(
      assets.bakriyaFaceWhites,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawImageRect(
      assets.bakriyaOutlines,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );

    final activeEyes = overrideEyes ?? EyeStyle.normal;
    if (activeEyes != EyeStyle.normal) {
      _drawEyeExpression(canvas, dst, activeEyes, Color(appearance.skinColorHex));
    }
    final activeMouth = overrideMouth ?? MouthStyle.smile;
    if (activeMouth == MouthStyle.angry || activeMouth == MouthStyle.surprised) {
      _drawMouthExpression(canvas, dst, activeMouth, Color(appearance.skinColorHex));
    }
  }

  static void _paintSaifPolo(
    Canvas canvas,
    Rect dst,
    LayeredCharacterAssets assets,
    CharacterAppearance appearance,
    MouthStyle? overrideMouth,
    EyeStyle? overrideEyes,
  ) {
    final src = Rect.fromLTWH(
      0,
      0,
      assets.saifSkin.width.toDouble(),
      assets.saifSkin.height.toDouble(),
    );

    void drawTinted(ui.Image image, int colorHex) {
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(Color(colorHex), BlendMode.modulate),
      );
    }

    drawTinted(assets.saifSkin, appearance.skinColorHex);
    drawTinted(assets.saifFootwear, appearance.footwearColorHex);
    drawTinted(assets.saifPants, appearance.trousersColorHex);
    drawTinted(assets.saifTop, appearance.topColorHex);
    drawTinted(assets.saifHair, appearance.hairColorHex);
    drawTinted(assets.saifBrows, appearance.browColorHex);

    canvas.drawImageRect(
      assets.saifFaceWhites,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawImageRect(
      assets.saifZipper,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawImageRect(
      assets.saifOutlines,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );

    if (appearance.beardStyle == BeardStyle.mustache) {
      _drawMustache(canvas, dst, Color(appearance.beardColorHex));
    } else if (appearance.beardStyle == BeardStyle.full) {
      _drawFullBeard(canvas, dst, Color(appearance.beardColorHex));
    }

    final activeEyes = overrideEyes ?? EyeStyle.normal;
    if (activeEyes != EyeStyle.normal) {
      _drawEyeExpression(canvas, dst, activeEyes, Color(appearance.skinColorHex));
    }
    final activeMouth = overrideMouth ?? MouthStyle.smile;
    if (activeMouth == MouthStyle.angry || activeMouth == MouthStyle.surprised) {
      _drawMouthExpression(canvas, dst, activeMouth, Color(appearance.skinColorHex));
    }
  }

  static void _paintAbuAliHoodie(
    Canvas canvas,
    Rect dst,
    LayeredCharacterAssets assets,
    CharacterAppearance appearance,
    MouthStyle? overrideMouth,
    EyeStyle? overrideEyes,
  ) {
    final src = Rect.fromLTWH(
      0,
      0,
      assets.skin.width.toDouble(),
      assets.skin.height.toDouble(),
    );

    void drawTinted(ui.Image image, int colorHex) {
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(Color(colorHex), BlendMode.modulate),
      );
    }

    drawTinted(assets.skin, appearance.skinColorHex);

    if (appearance.footwearStyle == FootwearStyle.flipFlops) {
      drawTinted(assets.footwearFlipFlops, appearance.footwearColorHex);
    }

    drawTinted(assets.pants, appearance.trousersColorHex);
    drawTinted(assets.top, appearance.topColorHex);
    drawTinted(assets.hair, appearance.hairColorHex);
    drawTinted(assets.brows, appearance.browColorHex);

    if (appearance.beardStyle == BeardStyle.douglas) {
      drawTinted(assets.beardDouglas, appearance.beardColorHex);
    }

    if (appearance.showCap) {
      drawTinted(assets.cap, appearance.capColorHex);
    }

    canvas.drawImageRect(
      assets.faceWhites,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawImageRect(
      assets.outlines,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );

    if (appearance.footwearStyle == FootwearStyle.closedSlippers) {
      _drawClosedSlippers(canvas, dst, Color(appearance.footwearColorHex));
    } else if (appearance.footwearStyle == FootwearStyle.sneakers) {
      _drawSneakers(canvas, dst, Color(appearance.footwearColorHex));
    }

    if (appearance.beardStyle == BeardStyle.mustache) {
      _drawMustache(canvas, dst, Color(appearance.beardColorHex));
    } else if (appearance.beardStyle == BeardStyle.full) {
      _drawFullBeard(canvas, dst, Color(appearance.beardColorHex));
    }

    final activeEyes = overrideEyes ?? EyeStyle.normal;
    if (activeEyes != EyeStyle.normal) {
      _drawEyeExpression(canvas, dst, activeEyes, Color(appearance.skinColorHex));
    }
    final activeMouth = overrideMouth ?? MouthStyle.smile;
    if (activeMouth == MouthStyle.angry || activeMouth == MouthStyle.surprised) {
      _drawMouthExpression(canvas, dst, activeMouth, Color(appearance.skinColorHex));
    }
  }

  static Offset _pt(Rect dst, double nx, double ny) {
    return Offset(dst.left + dst.width * nx, dst.top + dst.height * ny);
  }

  static void _drawClosedSlippers(Canvas canvas, Rect dst, Color color) {
    final fill = Paint()..color = color;
    final outline = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dst.width * 0.022).clamp(1.2, 3.0);

    for (final cx in [0.40, 0.72]) {
      final shoe = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: _pt(dst, cx, 0.948),
          width: dst.width * 0.30,
          height: dst.height * 0.055,
        ),
        Radius.circular(dst.width * 0.09),
      );
      canvas.drawRRect(shoe, fill);
      canvas.drawRRect(shoe, outline);
    }
  }

  static void _drawSneakers(Canvas canvas, Rect dst, Color color) {
    final fill = Paint()..color = color;
    final sole = Paint()..color = const Color(0xFFF5F5F5);
    final lace = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = (dst.width * 0.018).clamp(1.0, 2.2)
      ..strokeCap = StrokeCap.round;
    final outline = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dst.width * 0.022).clamp(1.2, 3.0);

    for (final cx in [0.36, 0.72]) {
      final rect = Rect.fromCenter(
        center: _pt(dst, cx, 0.946),
        width: dst.width * 0.34,
        height: dst.height * 0.056,
      );
      final body = RRect.fromRectAndRadius(
        rect,
        Radius.circular(dst.width * 0.07),
      );
      canvas.drawRRect(body, fill);
      canvas.drawRect(
        Rect.fromLTWH(
          rect.left + 2,
          rect.bottom - rect.height * 0.30,
          rect.width - 4,
          rect.height * 0.28,
        ),
        sole,
      );
      canvas.drawLine(
        Offset(rect.center.dx - 2, rect.top + rect.height * 0.28),
        Offset(rect.center.dx + 4, rect.top + rect.height * 0.28),
        lace,
      );
      canvas.drawRRect(body, outline);
    }
  }

  static void _drawMustache(Canvas canvas, Rect dst, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = (dst.height * 0.011).clamp(1.8, 5.0)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(_pt(dst, 0.56, 0.244), _pt(dst, 0.74, 0.239), p);
  }

  static void _drawFullBeard(Canvas canvas, Rect dst, Color color) {
    final fill = Paint()..color = color;
    final path = Path()
      ..moveTo(_pt(dst, 0.44, 0.245).dx, _pt(dst, 0.44, 0.245).dy)
      ..quadraticBezierTo(
        _pt(dst, 0.54, 0.318).dx,
        _pt(dst, 0.54, 0.318).dy,
        _pt(dst, 0.74, 0.292).dx,
        _pt(dst, 0.74, 0.292).dy,
      )
      ..lineTo(_pt(dst, 0.72, 0.268).dx, _pt(dst, 0.72, 0.268).dy)
      ..quadraticBezierTo(
        _pt(dst, 0.57, 0.282).dx,
        _pt(dst, 0.57, 0.282).dy,
        _pt(dst, 0.48, 0.235).dx,
        _pt(dst, 0.48, 0.235).dy,
      )
      ..close();
    canvas.drawPath(path, fill);
    _drawMustache(canvas, dst, color);
  }

  static void _drawEyeExpression(
    Canvas canvas,
    Rect dst,
    EyeStyle style,
    Color skinColor,
  ) {
    final lidPaint = Paint()..color = skinColor;
    final linePaint = Paint()
      ..color = const Color(0xFF2B2622)
      ..strokeWidth = (dst.width * 0.022).clamp(1.0, 2.6)
      ..strokeCap = StrokeCap.round;

    switch (style) {
      case EyeStyle.narrow:
        canvas.drawRect(
          Rect.fromLTRB(
            _pt(dst, 0.50, 0.179).dx,
            _pt(dst, 0.50, 0.179).dy,
            _pt(dst, 0.62, 0.194).dx,
            _pt(dst, 0.62, 0.194).dy,
          ),
          lidPaint,
        );
        canvas.drawRect(
          Rect.fromLTRB(
            _pt(dst, 0.66, 0.177).dx,
            _pt(dst, 0.66, 0.177).dy,
            _pt(dst, 0.75, 0.192).dx,
            _pt(dst, 0.75, 0.192).dy,
          ),
          lidPaint,
        );
        canvas.drawLine(_pt(dst, 0.50, 0.193), _pt(dst, 0.62, 0.195), linePaint);
        canvas.drawLine(_pt(dst, 0.66, 0.191), _pt(dst, 0.75, 0.190), linePaint);
      case EyeStyle.sleepy:
        canvas.drawRect(
          Rect.fromLTRB(
            _pt(dst, 0.49, 0.178).dx,
            _pt(dst, 0.49, 0.178).dy,
            _pt(dst, 0.76, 0.200).dx,
            _pt(dst, 0.76, 0.200).dy,
          ),
          lidPaint,
        );
        canvas.drawLine(_pt(dst, 0.51, 0.198), _pt(dst, 0.61, 0.199), linePaint);
        canvas.drawLine(_pt(dst, 0.66, 0.197), _pt(dst, 0.74, 0.197), linePaint);
      case EyeStyle.wide:
        final ring = Paint()
          ..color = const Color(0xFFFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dst.width * 0.015).clamp(0.8, 2.0);
        canvas.drawCircle(_pt(dst, 0.56, 0.196), dst.width * 0.045, ring);
      case EyeStyle.normal:
        break;
    }
  }

  static void _drawMouthExpression(
    Canvas canvas,
    Rect dst,
    MouthStyle style,
    Color skinColor,
  ) {
    final coverRect = Rect.fromLTRB(
      _pt(dst, 0.52, 0.247).dx,
      _pt(dst, 0.52, 0.247).dy,
      _pt(dst, 0.73, 0.273).dx,
      _pt(dst, 0.73, 0.273).dy,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(coverRect, const Radius.circular(6)),
      Paint()..color = skinColor,
    );

    final line = Paint()
      ..color = const Color(0xFF2B2622)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dst.width * 0.025).clamp(1.2, 3.0)
      ..strokeCap = StrokeCap.round;

    switch (style) {
      case MouthStyle.angry:
        final path = Path()
          ..moveTo(_pt(dst, 0.55, 0.266).dx, _pt(dst, 0.55, 0.266).dy)
          ..quadraticBezierTo(
            _pt(dst, 0.63, 0.252).dx,
            _pt(dst, 0.63, 0.252).dy,
            _pt(dst, 0.71, 0.266).dx,
            _pt(dst, 0.71, 0.266).dy,
          );
        canvas.drawPath(path, line);
      case MouthStyle.surprised:
        final o = Rect.fromCenter(
          center: _pt(dst, 0.63, 0.260),
          width: dst.width * 0.09,
          height: dst.height * 0.024,
        );
        canvas.drawOval(o, Paint()..color = const Color(0xFF4A2525));
        canvas.drawOval(o, line);
      case MouthStyle.smirk:
      case MouthStyle.neutral:
      case MouthStyle.smile:
        break;
    }
  }
}

/// Flutter widget displaying a live code-customized character portrait.
class CharacterPortraitWidget extends StatelessWidget {
  const CharacterPortraitWidget({
    super.key,
    required this.appearance,
    this.fallbackLabel = '',
    this.fallbackColor = const Color(0xFF2F80ED),
    this.size = 84,
  });

  final CharacterAppearance? appearance;
  final String fallbackLabel;
  final Color fallbackColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final app = appearance;
    if (app == null || !app.usesMaleBase) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fallbackColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF12161C), width: 3),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(6),
        child: Text(
          fallbackLabel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }

    return ValueListenableBuilder<bool>(
      valueListenable: LayeredCharacterAssets.loadedNotifier,
      builder: (_, loaded, _) {
        final assets = LayeredCharacterAssets.instance;
        if (!loaded || assets == null) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: fallbackColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF12161C), width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              fallbackLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        }

        return Container(
          width: size,
          height: size * 1.15,
          decoration: BoxDecoration(
            color: const Color(0xFFF3ECE0),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2B2622), width: 2.5),
          ),
          padding: const EdgeInsets.all(4),
          child: CustomPaint(
            painter: _PortraitPainter(assets: assets, appearance: app),
          ),
        );
      },
    );
  }
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter({
    required this.assets,
    required this.appearance,
  });

  final LayeredCharacterAssets assets;
  final CharacterAppearance appearance;

  @override
  void paint(Canvas canvas, Size size) {
    final targetH = size.height * appearance.heightScale.clamp(0.88, 1.0);
    final targetW = targetH * assets.aspectRatioFor(appearance);
    final dst = Rect.fromLTWH(
      (size.width - targetW) / 2,
      size.height - targetH,
      targetW,
      targetH,
    );
    LayeredCharacterRenderer.paint(
      canvas: canvas,
      dst: dst,
      assets: assets,
      appearance: appearance,
    );
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter oldDelegate) {
    return oldDelegate.appearance != appearance;
  }
}
