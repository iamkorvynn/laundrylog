import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/status_pipeline.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('StatusPipelineStepper marks earlier stages completed on collected',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: StatusPipelineStepper(
            currentStatus: LaundryStatus.collected,
            onSelectStatus: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Queued stage, completed')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Washing stage, completed')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Ready stage, completed')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Collected stage, current')), findsOneWidget);
    handle.dispose();
  });
}
