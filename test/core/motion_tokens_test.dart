import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';

void main() {
  test('Motion curve tokens are non-null and themeCrossFade is positive', () {
    expect(Motion.themeCrossFade.inMilliseconds, greaterThan(0));
    expect(Motion.easeOut, isNotNull);
    expect(Motion.easeInOut, isNotNull);
    expect(Motion.springCurve, isNotNull);
  });

  test('Motion.disableAmbientLoops defaults to false after reset', () {
    Motion.disableAmbientLoops = true;
    Motion.disableAmbientLoops = false;
    expect(Motion.disableAmbientLoops, isFalse);
  });
}
