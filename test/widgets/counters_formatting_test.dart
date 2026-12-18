import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/animated_counters.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('AnimatedCurrencyCounter forceDecimals displays .00 for whole sums',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: AnimatedCurrencyCounter(
            value: 200,
            symbol: '£',
            forceDecimals: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('£200.00'), findsOneWidget);
  });

  testWidgets('AnimatedDecimalCounter supports custom nullLabel', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: AnimatedDecimalCounter(value: null, nullLabel: 'N/A'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('N/A'), findsOneWidget);
  });
}
