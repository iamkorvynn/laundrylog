import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AppTheme configures FloatingActionButton rounded corners consistently', () {
    final lightShape = AppTheme.light(AccentPalette.oceanTeal)
        .floatingActionButtonTheme
        .shape;
    final darkShape = AppTheme.dark(AccentPalette.oceanTeal)
        .floatingActionButtonTheme
        .shape;
    expect(lightShape, isA<RoundedRectangleBorder>());
    expect(darkShape, isA<RoundedRectangleBorder>());
  });

  test('AppTheme AppBar disables scrolledUnderElevation and surfaceTint', () {
    final bar = AppTheme.light(AccentPalette.freshSage).appBarTheme;
    expect(bar.scrolledUnderElevation, 0);
    expect(bar.surfaceTintColor, Colors.transparent);
  });
}
