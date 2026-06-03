import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/theme/app_tokens.dart';

void main() {
  group('AppSpacing', () {
    test('follows 8pt grid system', () {
      expect(AppSpacing.xs, 4);
      expect(AppSpacing.s, 8);
      expect(AppSpacing.m, 16);
      expect(AppSpacing.l, 24);
      expect(AppSpacing.xl, 32);
      expect(AppSpacing.xxl, 48);
    });
  });

  group('AppRadius', () {
    test('has expected values', () {
      expect(AppRadius.s, isA<double>());
      expect(AppRadius.m, isA<double>());
      expect(AppRadius.l, isA<double>());
      expect(AppRadius.xl, isA<double>());
    });

    test('values increase monotonically', () {
      expect(AppRadius.s, lessThan(AppRadius.m));
      expect(AppRadius.m, lessThan(AppRadius.l));
      expect(AppRadius.l, lessThan(AppRadius.xl));
    });
  });

  group('AppSizing', () {
    test('minTouchTarget is at least 44', () {
      expect(AppSizing.minTouchTarget, greaterThanOrEqualTo(44));
    });

    test('icon sizes increase', () {
      expect(AppSizing.iconS, lessThan(AppSizing.iconM));
      expect(AppSizing.iconM, lessThan(AppSizing.iconL));
    });
  });

  group('AppAnimation', () {
    test('durations increase', () {
      expect(AppAnimation.fast, lessThan(AppAnimation.medium));
      expect(AppAnimation.medium, lessThan(AppAnimation.slow));
    });
  });

  group('AppElevation', () {
    test('none is 0', () {
      expect(AppElevation.none, 0);
    });
  });
}
