import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Motion reduced-motion and loop gating', () {
    testWidgets('respects disableAnimations false and true', (tester) async {
      late bool reducedFalse;
      late bool allowLoopsFalse;
      late Duration resolvedFalse;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (context) {
              reducedFalse = Motion.isReduced(context);
              allowLoopsFalse = Motion.allowLoops(context);
              resolvedFalse = Motion.of(context, Motion.standard);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reducedFalse, isFalse);
      expect(allowLoopsFalse, isTrue);
      expect(resolvedFalse, Motion.standard);

      late bool reducedTrue;
      late bool allowLoopsTrue;
      late Duration resolvedTrue;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              reducedTrue = Motion.isReduced(context);
              allowLoopsTrue = Motion.allowLoops(context);
              resolvedTrue = Motion.of(context, Motion.standard);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reducedTrue, isTrue);
      expect(allowLoopsTrue, isFalse);
      expect(resolvedTrue, Duration.zero);
    });

    testWidgets('disableAmbientLoops suppresses loops even when animations on',
        (tester) async {
      Motion.disableAmbientLoops = true;
      late bool allow;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (context) {
              allow = Motion.allowLoops(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(allow, isFalse);
    });
  });

  group('AppTheme and LaundryColors', () {
    test('builds valid Material 3 light and dark themes for all accents', () {
      for (final palette in AccentPalette.all) {
        final light = AppTheme.light(palette);
        final dark = AppTheme.dark(palette);
        expect(light.useMaterial3, isTrue);
        expect(dark.useMaterial3, isTrue);
        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.extension<LaundryColors>(), isNotNull);
        expect(dark.extension<LaundryColors>(), isNotNull);
      }
    });

    test('LaundryColors.forStatus returns distinct colors for pipeline stages',
        () {
      const c = LaundryColors.light;
      final colors = {
        for (final s in LaundryStatus.values) c.forStatus(s),
      };
      expect(colors.length, 4);
    });

    test('LaundryColors copyWith and lerp work smoothly', () {
      final copied = LaundryColors.light.copyWith(overdue: Colors.pink);
      expect(copied.overdue, Colors.pink);
      expect(copied.ready, LaundryColors.light.ready);

      final mid = LaundryColors.light.lerp(LaundryColors.dark, 0.5);
      expect(mid, isA<LaundryColors>());
      expect(LaundryColors.light.lerp(null, 0.5), LaundryColors.light);
    });
  });
}
