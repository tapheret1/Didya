import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/providers/seasonal_theme_provider.dart';

void main() {
  group('SeasonalTheme.isActiveOn', () {
    test('Tet is active Jan 15 – Feb 15', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 1, 15)), isTrue);
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 1, 25)), isTrue);
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 2, 1)), isTrue);
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 2, 15)), isTrue);
    });

    test('Tet is not active outside range', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 1, 14)), isFalse);
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 2, 16)), isFalse);
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2025, 6, 1)), isFalse);
    });

    test('Valentine is active Feb 10 – Feb 16', () {
      expect(SeasonalTheme.valentine.isActiveOn(DateTime(2025, 2, 10)), isTrue);
      expect(SeasonalTheme.valentine.isActiveOn(DateTime(2025, 2, 14)), isTrue);
      expect(SeasonalTheme.valentine.isActiveOn(DateTime(2025, 2, 16)), isTrue);
    });

    test('Valentine is not active outside range', () {
      expect(SeasonalTheme.valentine.isActiveOn(DateTime(2025, 2, 9)), isFalse);
      expect(
        SeasonalTheme.valentine.isActiveOn(DateTime(2025, 2, 17)),
        isFalse,
      );
    });

    test('Summer is active May 15 – Aug 31', () {
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2025, 5, 15)), isTrue);
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2025, 7, 4)), isTrue);
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2025, 8, 31)), isTrue);
    });

    test('Summer is not active outside range', () {
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2025, 5, 14)), isFalse);
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2025, 9, 1)), isFalse);
    });

    test('defaultTheme covers all dates', () {
      // All year round
      expect(
        SeasonalTheme.defaultTheme.isActiveOn(DateTime(2025, 1, 1)),
        isTrue,
      );
      expect(
        SeasonalTheme.defaultTheme.isActiveOn(DateTime(2025, 6, 15)),
        isTrue,
      );
      expect(
        SeasonalTheme.defaultTheme.isActiveOn(DateTime(2025, 12, 31)),
        isTrue,
      );
    });
  });

  group('SeasonalTheme.isActiveOn with year wrap-around', () {
    // Simulate a theme like Christmas: Dec 20 – Jan 5
    final christmas = SeasonalTheme(
      id: 'christmas',
      name: 'Christmas',
      iconAsset: 'icon.png',
      widgetGradient: [const Color(0xFFFF0000), const Color(0xFF00FF00)],
      accentColor: const Color(0xFFFF0000),
      startMonth: 12,
      startDay: 20,
      endMonth: 1,
      endDay: 5,
    );

    test('year wrap-around: active in December', () {
      expect(christmas.isActiveOn(DateTime(2025, 12, 20)), isTrue);
      expect(christmas.isActiveOn(DateTime(2025, 12, 25)), isTrue);
      expect(christmas.isActiveOn(DateTime(2025, 12, 31)), isTrue);
    });

    test('year wrap-around: active in January', () {
      expect(christmas.isActiveOn(DateTime(2026, 1, 1)), isTrue);
      expect(christmas.isActiveOn(DateTime(2026, 1, 5)), isTrue);
    });

    test('year wrap-around: not active outside range', () {
      expect(christmas.isActiveOn(DateTime(2025, 12, 19)), isFalse);
      expect(christmas.isActiveOn(DateTime(2026, 1, 6)), isFalse);
      expect(christmas.isActiveOn(DateTime(2025, 6, 15)), isFalse);
    });
  });

  group('SeasonalTheme.current', () {
    test('returns valentine during Feb 10-16 (overrides tet)', () {
      // Valentine has higher priority than Tet in the all list
      final theme = SeasonalTheme.current(DateTime(2025, 2, 14));
      expect(theme.id, 'valentine');
    });

    test('returns tet during Jan 20 (no valentine overlap)', () {
      final theme = SeasonalTheme.current(DateTime(2025, 1, 20));
      expect(theme.id, 'tet');
    });

    test('returns summer during July', () {
      final theme = SeasonalTheme.current(DateTime(2025, 7, 1));
      expect(theme.id, 'summer');
    });

    test('returns default when no seasonal theme matches', () {
      // April: no seasonal theme active
      final theme = SeasonalTheme.current(DateTime(2025, 4, 15));
      expect(theme.id, 'default');
    });

    test('returns default in November', () {
      final theme = SeasonalTheme.current(DateTime(2025, 11, 15));
      expect(theme.id, 'default');
    });
  });

  group('SeasonalTheme properties', () {
    test('each theme has required fields', () {
      for (final theme in [...SeasonalTheme.all, SeasonalTheme.defaultTheme]) {
        expect(
          theme.id.isNotEmpty,
          isTrue,
          reason: '${theme.name} has empty id',
        );
        expect(
          theme.name.isNotEmpty,
          isTrue,
          reason: '${theme.id} has empty name',
        );
        expect(
          theme.iconAsset.isNotEmpty,
          isTrue,
          reason: '${theme.id} has empty icon',
        );
        expect(
          theme.widgetGradient.length,
          2,
          reason: '${theme.id} needs 2 gradient colors',
        );
      }
    });
  });
}
