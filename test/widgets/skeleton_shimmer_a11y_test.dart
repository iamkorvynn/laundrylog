import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/skeleton_shimmer.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('SkeletonShimmerList exposes loading semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(const Scaffold(body: SkeletonShimmerList(itemCount: 2))),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Loading laundry bags'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('SkeletonShimmerList renders cleanly in dark mode', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        const Scaffold(body: SkeletonShimmerList(itemCount: 2)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));
  });
}
