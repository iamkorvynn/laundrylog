import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme surface and typography configuration', () {
    test('light theme sets expected scaffold and card surface tones', () {
      final theme = AppTheme.light(AccentPalette.oceanTeal);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF6F7F5));
      expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
      expect(theme.cardTheme.elevation, 0);
    });

    test('dark theme sets expected dark scaffold and surface tones', () {
      final theme = AppTheme.dark(AccentPalette.oceanTeal);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF0F1417));
      expect(theme.colorScheme.surface, const Color(0xFF161D22));
      expect(theme.cardTheme.elevation, 0);
    });

    test('accent palettes produce distinct primary colors in light mode', () {
      final primaries = {
        for (final p in AccentPalette.all)
          AppTheme.light(p).colorScheme.primary,
      };
      expect(primaries.length, AccentPalette.all.length);
    });

    test('accent palettes produce distinct primary colors in dark mode', () {
      final primaries = {
        for (final p in AccentPalette.all)
          AppTheme.dark(p).colorScheme.primary,
      };
      expect(primaries.length, AccentPalette.all.length);
    });

    test('inputDecorationTheme enables filled rounded inputs', () {
      final theme = AppTheme.light(AccentPalette.indigoWash);
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
      expect(theme.inputDecorationTheme.focusedBorder, isA<OutlineInputBorder>());
      expect(theme.inputDecorationTheme.errorBorder, isA<OutlineInputBorder>());
    });

    test('snackBarTheme uses floating behavior in light and dark modes', () {
      expect(
        AppTheme.light(AccentPalette.freshSage).snackBarTheme.behavior,
        SnackBarBehavior.floating,
      );
      expect(
        AppTheme.dark(AccentPalette.freshSage).snackBarTheme.behavior,
        SnackBarBehavior.floating,
      );
    });

    test('navigationBarTheme configures height 70 with transparent surface tint', () {
      final nav = AppTheme.light(AccentPalette.slateBlue).navigationBarTheme;
      expect(nav.height, 70);
      expect(nav.surfaceTintColor, Colors.transparent);
      expect(nav.elevation, 0);
    });

    test('dividerTheme matches LaundryColors.cardBorder', () {
      final light = AppTheme.light(AccentPalette.oceanTeal);
      expect(light.dividerTheme.color, LaundryColors.light.cardBorder);
      final dark = AppTheme.dark(AccentPalette.oceanTeal);
      expect(dark.dividerTheme.color, LaundryColors.dark.cardBorder);
    });

    test('button themes enforce accessible minimum heights', () {
      final theme = AppTheme.light(AccentPalette.plumRinse);
      final filledMin =
          theme.filledButtonTheme.style?.minimumSize?.resolve({});
      final outlinedMin =
          theme.outlinedButtonTheme.style?.minimumSize?.resolve({});
      expect(filledMin?.height, greaterThanOrEqualTo(46));
      expect(outlinedMin?.height, greaterThanOrEqualTo(44));
    });
  });

  group('LaundryColors extension details', () {
    test('copyWith overrides individual fields cleanly', () {
      final c = LaundryColors.light.copyWith(
        queued: Colors.amber,
        washing: Colors.cyan,
        ready: Colors.green,
        collected: Colors.grey,
        overdue: Colors.red,
        success: Colors.teal,
        cardBorder: Colors.black12,
        subtleSurface: Colors.white70,
      );
      expect(c.queued, Colors.amber);
      expect(c.washing, Colors.cyan);
      expect(c.ready, Colors.green);
      expect(c.collected, Colors.grey);
      expect(c.overdue, Colors.red);
      expect(c.success, Colors.teal);
      expect(c.cardBorder, Colors.black12);
      expect(c.subtleSurface, Colors.white70);
    });

    test('lerp endpoints match light at 0.0 and dark at 1.0', () {
      final start = LaundryColors.light.lerp(LaundryColors.dark, 0.0);
      final end = LaundryColors.light.lerp(LaundryColors.dark, 1.0);
      expect(start.queued, LaundryColors.light.queued);
      expect(end.queued, LaundryColors.dark.queued);
      expect(start.overdue, LaundryColors.light.overdue);
      expect(end.overdue, LaundryColors.dark.overdue);
    });

    test('forStatus maps every dark status to distinct non-transparent color', () {
      final colors = LaundryColors.dark;
      final seen = <Color>{};
      for (final status in LaundryStatus.values) {
        final col = colors.forStatus(status);
        expect(col.a, 1.0);
        seen.add(col);
      }
      expect(seen.length, LaundryStatus.values.length);
    });

    testWidgets('LaundryColors.of resolves extension from context theme', (tester) async {
      late LaundryColors resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(AccentPalette.terracottaTag),
          home: Builder(
            builder: (context) {
              resolved = LaundryColors.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved.overdue, LaundryColors.dark.overdue);
      expect(resolved.cardBorder, LaundryColors.dark.cardBorder);
    });

    testWidgets('LaundryColors.of falls back to light when extension absent', (tester) async {
      late LaundryColors resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Builder(
            builder: (context) {
              resolved = LaundryColors.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved.overdue, LaundryColors.light.overdue);
    });
  });
}
