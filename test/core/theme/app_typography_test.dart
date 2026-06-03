import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:didya/core/theme/app_typography.dart';

void main() {
  group('AppTypography', () {
    test('fontFamily is Quicksand', () {
      expect(AppTypography.fontFamily, 'Quicksand');
    });

    test('fontFamilyFallback is populated', () {
      expect(AppTypography.fontFamilyFallback, isNotEmpty);
      expect(AppTypography.fontFamilyFallback, contains('Roboto'));
    });

    test('displayLarge is 40px', () {
      expect(AppTypography.displayLarge.fontSize, 40);
    });

    test('headlineLarge is 28px', () {
      expect(AppTypography.headlineLarge.fontSize, 28);
    });

    test('headlineMedium is 22px', () {
      expect(AppTypography.headlineMedium.fontSize, 22);
    });

    test('bodyLarge is 16px', () {
      expect(AppTypography.bodyLarge.fontSize, 16);
    });

    test('bodyMedium is 14px', () {
      expect(AppTypography.bodyMedium.fontSize, 14);
    });

    test('all styles use Quicksand font family', () {
      final styles = [
        AppTypography.displayLarge,
        AppTypography.headlineLarge,
        AppTypography.headlineMedium,
        AppTypography.titleLarge,
        AppTypography.bodyLarge,
        AppTypography.bodyMedium,
        AppTypography.labelLarge,
        AppTypography.labelMedium,
        AppTypography.labelSmall,
      ];
      for (final style in styles) {
        expect(
          style.fontFamily,
          'Quicksand',
          reason: 'TextStyle ${style.fontSize}px should use Quicksand',
        );
      }
    });

    test('special styles are defined', () {
      expect(AppTypography.otpInput, isA<TextStyle>());
      expect(AppTypography.numpad, isA<TextStyle>());
      expect(AppTypography.tagline, isA<TextStyle>());
      expect(AppTypography.loadingText, isA<TextStyle>());
      expect(AppTypography.resendLink, isA<TextStyle>());
    });
  });
}
