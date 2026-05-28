import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/providers/widget_theme_provider.dart';

void main() {
  group('WidgetTheme catalog', () {
    test('has 9 themes total', () {
      expect(WidgetTheme.all.length, 9);
    });

    test('first 3 themes are free', () {
      final freeThemes = WidgetTheme.all.take(3).toList();
      for (final theme in freeThemes) {
        expect(
          theme.isPremiumOnly,
          isFalse,
          reason: '${theme.name} should be free',
        );
      }
    });

    test('last 6 themes are premium', () {
      final premiumThemes = WidgetTheme.all.skip(3).toList();
      expect(premiumThemes.length, 6);
      for (final theme in premiumThemes) {
        expect(
          theme.isPremiumOnly,
          isTrue,
          reason: '${theme.name} should be premium',
        );
      }
    });

    test('all themes have non-empty name', () {
      for (final theme in WidgetTheme.all) {
        expect(
          theme.name.isNotEmpty,
          isTrue,
          reason:
              'Theme at index ${WidgetTheme.all.indexOf(theme)} has empty name',
        );
      }
    });

    test('all themes have exactly 2 gradient colors', () {
      for (final theme in WidgetTheme.all) {
        expect(
          theme.gradientColors.length,
          2,
          reason: '${theme.name} should have 2 gradient colors',
        );
      }
    });

    test('named themes match expected order', () {
      expect(WidgetTheme.all[0].name, 'Tet');
      expect(WidgetTheme.all[1].name, 'Valentine');
      expect(WidgetTheme.all[2].name, 'Summer');
      expect(WidgetTheme.all[3].name, 'Neon');
    });
  });

  group('WidgetThemeNotifier', () {
    test('initial state is 0', () {
      final notifier = WidgetThemeNotifier();
      // Access the internal state through currentTheme
      expect(notifier.currentTheme.name, 'Tet');
    });

    test('currentTheme returns correct theme', () {
      final notifier = WidgetThemeNotifier();
      expect(notifier.currentTheme, equals(WidgetTheme.all[0]));
    });
  });
}
