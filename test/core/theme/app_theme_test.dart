import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:didya/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('darkTheme returns a ThemeData', () {
      final theme = AppTheme.darkTheme;
      expect(theme, isA<ThemeData>());
    });

    test('darkTheme uses Material 3', () {
      final theme = AppTheme.darkTheme;
      expect(theme.useMaterial3, isTrue);
    });

    test('darkTheme brightness is dark', () {
      final theme = AppTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
    });

    test('spacing re-exports match AppSpacing values', () {
      expect(AppTheme.spacingXS, 4);
      expect(AppTheme.spacingS, 8);
      expect(AppTheme.spacingM, 16);
    });

    test('radius re-exports are positive', () {
      expect(AppTheme.radiusS, greaterThan(0));
      expect(AppTheme.radiusM, greaterThan(0));
      expect(AppTheme.radiusL, greaterThan(0));
    });

    test('animation durations are positive', () {
      expect(AppTheme.animationFast.inMilliseconds, greaterThan(0));
      expect(AppTheme.animationMedium.inMilliseconds, greaterThan(0));
      expect(AppTheme.animationSlow.inMilliseconds, greaterThan(0));
    });
  });
}
