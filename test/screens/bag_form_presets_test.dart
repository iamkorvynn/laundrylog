import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/screens/bag_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagFormScreen displays +1 day and +7 days turnaround presets',
      (tester) async {
    final ctrl = await pumpLaundryApp(tester);
    await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('+7 days'));
    await tester.tap(find.text('+7 days'));
    await tester.pumpAndSettle();
    expect(find.text('25 Dec 2026'), findsOneWidget);
  });
}
