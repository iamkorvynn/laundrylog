import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/widgets/spend_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('MonthlySpendBarChart returns empty widget for empty series',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: MonthlySpendBarChart(series: [], currencySymbol: '₹'),
        ),
      ),
    );
    expect(find.text('Tap a bar for monthly breakdown'), findsNothing);
  });

  testWidgets('MonthlySpendBarChart deselects bar when tapped twice',
      (tester) async {
    final series = [
      MonthlySpendPoint(month: DateTime(2026, 12), totalSpend: 300, bagCount: 2),
    ];
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: MonthlySpendBarChart(series: series, currencySymbol: '₹'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dec'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);

    await tester.tap(find.text('Dec'));
    await tester.pumpAndSettle();
    expect(find.text('Tap a bar for monthly breakdown'), findsOneWidget);
  });
}
