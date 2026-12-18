import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/screens/bag_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagFormScreen renders cleanly in dark mode', (tester) async {
    final ctrl = await pumpLaundryApp(tester);
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        BagFormScreen(controller: ctrl),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('New laundry bag'), findsOneWidget);
    expect(find.text('Save bag'), findsOneWidget);
  });
}
