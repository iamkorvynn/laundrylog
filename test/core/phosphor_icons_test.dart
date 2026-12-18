import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';

void main() {
  group('Phosphor direct IconData bindings', () {
    test('regular icons use PhosphorRegular font family', () {
      final icons = [
        PhosphorIconsRegular.basket,
        PhosphorIconsRegular.washingMachine,
        PhosphorIconsRegular.tShirt,
        PhosphorIconsRegular.calendar,
        PhosphorIconsRegular.magnifyingGlass,
        PhosphorIconsRegular.trash,
        PhosphorIconsRegular.gearSix,
      ];
      for (final icon in icons) {
        expect(icon.fontFamily, 'PhosphorRegular');
        expect(icon.codePoint, greaterThan(0));
      }
    });

    test('fill icons use PhosphorFill font family', () {
      final icons = [
        PhosphorIconsFill.basket,
        PhosphorIconsFill.washingMachine,
        PhosphorIconsFill.checkCircle,
        PhosphorIconsFill.clockCounterClockwise,
        PhosphorIconsFill.chartBar,
        PhosphorIconsFill.gearSix,
        PhosphorIconsFill.bellRinging,
      ];
      for (final icon in icons) {
        expect(icon.fontFamily, 'PhosphorFill');
        expect(icon.codePoint, greaterThan(0));
      }
    });

    test('bold icons use PhosphorBold font family', () {
      final icons = [
        PhosphorIconsBold.plus,
        PhosphorIconsBold.minus,
        PhosphorIconsBold.check,
        PhosphorIconsBold.arrowRight,
      ];
      for (final icon in icons) {
        expect(icon.fontFamily, 'PhosphorBold');
        expect(icon.codePoint, greaterThan(0));
      }
    });
  });
}
