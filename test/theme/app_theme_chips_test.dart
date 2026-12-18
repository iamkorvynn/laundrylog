import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AppTheme chipTheme uses StadiumBorder in both light and dark modes', () {
    expect(
      AppTheme.light(AccentPalette.indigoWash).chipTheme.shape,
      isA<StadiumBorder>(),
    );
    expect(
      AppTheme.dark(AccentPalette.indigoWash).chipTheme.shape,
      isA<StadiumBorder>(),
    );
  });

  test('LaundryColors light and dark have distinct subtle surfaces', () {
    expect(
      LaundryColors.light.subtleSurface,
      isNot(LaundryColors.dark.subtleSurface),
    );
  });
}
