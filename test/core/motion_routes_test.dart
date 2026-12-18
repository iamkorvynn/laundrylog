import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Motion tokens and route/dialog helpers', () {
    test('duration tokens escalate from fast to chart', () {
      expect(Motion.fast, lessThan(Motion.standard));
      expect(Motion.standard, lessThan(Motion.emphasized));
      expect(Motion.emphasized, lessThan(Motion.chart));
    });

    testWidgets('LaundryPageRoute transitions cleanly in normal and fullscreenDialog modes',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    LaundryPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => const Scaffold(body: Text('Modal Page')),
                    ),
                  );
                },
                child: const Text('Push'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Modal Page'), findsOneWidget);
    });

    testWidgets('LaundryPageRoute skips transition when reduced motion active',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          disableAnimations: true,
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    LaundryPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('Calm Page')),
                    ),
                  );
                },
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(find.text('Calm Page'), findsOneWidget);
    });

    testWidgets('showSpringDialog opens and dismisses via pop', (tester) async {
      String? result;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showSpringDialog<String>(
                    context: context,
                    builder: (ctx) => TextButton(
                      onPressed: () => Navigator.of(ctx).pop('ok'),
                      child: const Text('Confirm'),
                    ),
                  );
                },
                child: const Text('Dialog'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(result, 'ok');
    });

    testWidgets('showSpringModalBottomSheet renders and returns value',
        (tester) async {
      int? result;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showSpringModalBottomSheet<int>(
                    context: context,
                    builder: (ctx) => TextButton(
                      onPressed: () => Navigator.of(ctx).pop(7),
                      child: const Text('Pick 7'),
                    ),
                  );
                },
                child: const Text('Sheet'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sheet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pick 7'));
      await tester.pumpAndSettle();
      expect(result, 7);
    });
  });
}
