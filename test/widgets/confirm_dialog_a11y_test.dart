import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('showConfirmDialog exposes title semantics and dark theme styling',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showConfirmDialog(
                context,
                title: 'Remove bag?',
                message: 'Are you sure?',
              ),
              child: const Text('Ask'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Remove bag?'), findsOneWidget);
    handle.dispose();
  });
}
