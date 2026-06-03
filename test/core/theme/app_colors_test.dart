import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:didya/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primary color is defined', () {
      expect(AppColors.primary, isA<Color>());
    });

    test('background color is defined', () {
      expect(AppColors.background, isA<Color>());
    });

    test('surface color is defined', () {
      expect(AppColors.surface, isA<Color>());
    });

    test('text colors are defined', () {
      expect(AppColors.textPrimary, isA<Color>());
      expect(AppColors.textSecondary, isA<Color>());
      expect(AppColors.textTertiary, isA<Color>());
    });

    test('semantic colors are defined', () {
      expect(AppColors.success, isA<Color>());
      expect(AppColors.urgent, isA<Color>());
      expect(AppColors.info, isA<Color>());
    });

    test('gradient colors are defined', () {
      expect(AppColors.gradientPink, isA<Color>());
      expect(AppColors.gradientCoral, isA<Color>());
      expect(AppColors.gradientPeach, isA<Color>());
    });

    test('card and divider colors are defined', () {
      expect(AppColors.card, isA<Color>());
      expect(AppColors.divider, isA<Color>());
    });
  });
}
