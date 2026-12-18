import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';

void main() {
  test('Phosphor icon codePoints differ across distinct navigation glyphs', () {
    final navIcons = {
      PhosphorIconsRegular.basket.codePoint,
      PhosphorIconsRegular.clockCounterClockwise.codePoint,
      PhosphorIconsRegular.chartBar.codePoint,
      PhosphorIconsRegular.gearSix.codePoint,
    };
    expect(navIcons.length, 4);
  });

  test('Phosphor filled and regular icons use distinct font families', () {
    expect(
      PhosphorIconsRegular.basket.fontFamily,
      isNot(PhosphorIconsFill.basket.fontFamily),
    );
  });
}
