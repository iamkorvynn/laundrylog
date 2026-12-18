import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('AnimatedEmptyState renders cleanly in dark theme', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        const Scaffold(
          body: AnimatedEmptyState(
            icon: PhosphorIconsRegular.basket,
            title: 'Empty basket',
            subtitle: 'Start logging bags.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Empty basket'), findsOneWidget);
  });

  testWidgets('AnimatedEmptyState skips entrance animation when reduced motion on',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        const Scaffold(
          body: AnimatedEmptyState(
            icon: PhosphorIconsRegular.clock,
            title: 'Calm empty',
            subtitle: 'No motion.',
          ),
        ),
      ),
    );
    expect(find.text('Calm empty'), findsOneWidget);
  });
}
