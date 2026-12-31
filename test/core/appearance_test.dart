import 'package:com_dmy_low_level/core/appearance.dart';
import 'package:com_dmy_low_level/data/characters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Abu Ali and Saif share base_male layers with distinct code-driven customization', () {
    final abuAli = omarDefinition.appearance!;
    final seif = aliDefinition.appearance!;

    expect(abuAli.usesMaleBase, isTrue);
    expect(seif.usesMaleBase, isTrue);

    expect(abuAli.skinColorHex, isNot(seif.skinColorHex));
    expect(abuAli.topColorHex, isNot(seif.topColorHex));
    expect(abuAli.trousersColorHex, isNot(seif.trousersColorHex));
    expect(abuAli.showCap, isTrue);
    expect(seif.showCap, isFalse);
    expect(abuAli.footwearStyle, FootwearStyle.flipFlops);
    expect(seif.footwearStyle, FootwearStyle.sneakers);
    expect(abuAli.layerSet, CharacterLayerSet.abuAliHoodie);
    expect(seif.layerSet, CharacterLayerSet.saifQuarterZipPolo);

    final bakriya = saraDefinition.appearance!;
    expect(bakriya.layerSet, CharacterLayerSet.bakriyaHijabHoodie);
    expect(bakriya.heightScale, greaterThan(abuAli.heightScale));
    expect(abuAli.browThickness, BrowThickness.normal);
    expect(seif.browThickness, BrowThickness.thick);
    expect(abuAli.eyeStyle, EyeStyle.normal);
    expect(seif.eyeStyle, EyeStyle.normal);
    expect(abuAli.mouthStyle, MouthStyle.smile);
    expect(seif.mouthStyle, MouthStyle.smirk);
    expect(abuAli.beardStyle, BeardStyle.douglas);
    expect(seif.beardStyle, BeardStyle.none);
    expect(seif.heightScale, lessThan(abuAli.heightScale));
  });
}

