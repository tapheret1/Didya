import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/providers/seasonal_theme_provider.dart';

void main() {
  group('SeasonalTheme.isActiveOn', () {
    test('Tet is active Jan 20', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2026, 1, 20)), isTrue);
    });

    test('Tet is active Feb 10', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2026, 2, 10)), isTrue);
    });

    test('Tet is NOT active Mar 1', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2026, 3, 1)), isFalse);
    });

    test('Tet is NOT active Jan 14 (before start)', () {
      expect(SeasonalTheme.tet.isActiveOn(DateTime(2026, 1, 14)), isFalse);
    });

    test('Valentine is active Feb 14', () {
      expect(SeasonalTheme.valentine.isActiveOn(DateTime(2026, 2, 14)), isTrue);
    });

    test('Valentine is NOT active Feb 17', () {
      expect(
        SeasonalTheme.valentine.isActiveOn(DateTime(2026, 2, 17)),
        isFalse,
      );
    });

    test('Summer is active Jul 1', () {
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2026, 7, 1)), isTrue);
    });

    test('Summer is NOT active Sep 1', () {
      expect(SeasonalTheme.summer.isActiveOn(DateTime(2026, 9, 1)), isFalse);
    });

    test('Default spans entire year', () {
      expect(
        SeasonalTheme.defaultTheme.isActiveOn(DateTime(2026, 6, 15)),
        isTrue,
      );
      expect(
        SeasonalTheme.defaultTheme.isActiveOn(DateTime(2026, 12, 31)),
        isTrue,
      );
    });
  });

  group('SeasonalTheme.current', () {
    test('returns Valentine on Feb 14 (higher priority than Tet)', () {
      final theme = SeasonalTheme.current(DateTime(2026, 2, 14));
      expect(theme.id, 'valentine');
    });

    test('returns Tet on Jan 20', () {
      final theme = SeasonalTheme.current(DateTime(2026, 1, 20));
      expect(theme.id, 'tet');
    });

    test('returns Summer on Jul 1', () {
      final theme = SeasonalTheme.current(DateTime(2026, 7, 1));
      expect(theme.id, 'summer');
    });

    test('returns default when no seasonal theme is active', () {
      final theme = SeasonalTheme.current(DateTime(2026, 4, 15));
      expect(theme.id, 'default');
    });

    test('Valentine overrides Tet on overlap (Feb 12)', () {
      final theme = SeasonalTheme.current(DateTime(2026, 2, 12));
      expect(theme.id, 'valentine');
    });
  });

  group('SeasonalTheme properties', () {
    test('all themes have non-empty IDs', () {
      for (final theme in SeasonalTheme.all) {
        expect(theme.id, isNotEmpty);
      }
    });

    test('all themes have 2+ gradient colors', () {
      for (final theme in SeasonalTheme.all) {
        expect(theme.widgetGradient.length, greaterThanOrEqualTo(2));
      }
    });

    test('all list has 3 themes', () {
      expect(SeasonalTheme.all.length, 3);
    });
  });
}
