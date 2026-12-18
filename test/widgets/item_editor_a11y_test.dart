import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/item_editor_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('ItemEditorSheet exposes quantity semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showItemEditorSheet(context),
              child: const Text('Add'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Quantity: 1')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ItemEditorSheet renders cleanly in dark mode', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showItemEditorSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Add laundry item'), findsOneWidget);
  });
}
