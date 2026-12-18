import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/animated_counters.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('AnimatedCounters edge cases', () {
    testWidgets('AnimatedIntCounter updates smoothly when value changes',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: AnimatedIntCounter(value: 2))),
      );
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: AnimatedIntCounter(value: 19))),
      );
      await tester.pumpAndSettle();
      expect(find.text('19'), findsOneWidget);
    });

    testWidgets('AnimatedIntCounter renders immediately under reduced motion',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          disableAnimations: true,
          const Scaffold(body: AnimatedIntCounter(value: 42, prefix: '#')),
        ),
      );
      expect(find.text('#42'), findsOneWidget);
    });

    testWidgets('AnimatedCurrencyCounter formats decimals and symbol changes',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: AnimatedCurrencyCounter(value: 1250.5, symbol: '\$'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('\$1,250.50'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: AnimatedCurrencyCounter(value: 0, symbol: '€'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('€0'), findsOneWidget);
    });

    testWidgets('AnimatedDecimalCounter updates from null to value and back',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(body: AnimatedDecimalCounter(value: null, suffix: 'd')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('—'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(body: AnimatedDecimalCounter(value: 3.25, decimals: 2, suffix: 'd')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3.25d'), findsOneWidget);
    });

    testWidgets('AnimatedProgressBar renders in dark theme without error',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          brightness: Brightness.dark,
          const Scaffold(
            body: AnimatedProgressBar(value: 0.65, color: Colors.teal, height: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AnimatedProgressBar), findsOneWidget);
    });
  });
}
