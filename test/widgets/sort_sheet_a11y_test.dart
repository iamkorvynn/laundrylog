import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/sort_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('showSortSheet exposes selected semantics on active option', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showSortSheet(
                context,
                selected: BagSortOption.highestCost,
              ),
              child: const Text('Sort'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Highest cost')), findsOneWidget);
    handle.dispose();
  });
}
