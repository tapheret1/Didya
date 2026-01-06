import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents a seasonal theme with icon, colors, and date range
class SeasonalTheme {
  final String id;
  final String name;
  final String iconAsset;
  final List<Color> widgetGradient;
  final Color accentColor;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;

  const SeasonalTheme({
    required this.id,
    required this.name,
    required this.iconAsset,
    required this.widgetGradient,
    required this.accentColor,
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
  });

  /// Check if this theme is active for a given date
  bool isActiveOn(DateTime date) {
    final m = date.month;
    final d = date.day;
    // Handle year wrap-around (e.g. Dec 20 → Jan 5)
    if (startMonth > endMonth) {
      return (m > startMonth || (m == startMonth && d >= startDay)) ||
          (m < endMonth || (m == endMonth && d <= endDay));
    }
    return (m > startMonth || (m == startMonth && d >= startDay)) &&
        (m < endMonth || (m == endMonth && d <= endDay));
  }

  // ─── Seasonal Themes ─────────────────────────────────────

  static const tet = SeasonalTheme(
    id: 'tet',
    name: 'Lunar New Year',
    iconAsset: 'assets/icons/seasonal/icon_tet.png',
    widgetGradient: [Color(0xFFCC0000), Color(0xFFFFD700)],
    accentColor: Color(0xFFCC0000),
    startMonth: 1,
    startDay: 15,
    endMonth: 2,
    endDay: 15,
  );

  static const valentine = SeasonalTheme(
    id: 'valentine',
    name: 'Valentine',
    iconAsset: 'assets/icons/seasonal/icon_valentine.png',
    widgetGradient: [Color(0xFFE91E63), Color(0xFFFF6B9D)],
    accentColor: Color(0xFFE91E63),
    startMonth: 2,
    startDay: 10,
    endMonth: 2,
    endDay: 16,
  );

  static const summer = SeasonalTheme(
    id: 'summer',
    name: 'Summer',
    iconAsset: 'assets/icons/seasonal/icon_summer.png',
    widgetGradient: [Color(0xFFFF8F00), Color(0xFF00BCD4)],
    accentColor: Color(0xFFFF8F00),
    startMonth: 5,
    startDay: 15,
    endMonth: 8,
    endDay: 31,
  );

  static const defaultTheme = SeasonalTheme(
    id: 'default',
    name: 'Default',
    iconAsset: 'assets/icons/seasonal/icon_default.png',
    widgetGradient: [Color(0xFFFF6B9D), Color(0xFFC44569)],
    accentColor: Color(0xFFFF6B9D),
    startMonth: 1,
    startDay: 1,
    endMonth: 12,
    endDay: 31,
  );

  /// All seasonal themes in priority order
  /// More specific holidays should come first
  static const List<SeasonalTheme> all = [
    valentine, // Feb 10-16 (overrides tet if overlapping)
    tet, // Jan 15 - Feb 15
    summer, // May 15 - Aug 31
    // TODO: Add autumn, halloween, christmas when icons are ready
  ];

  /// Get current active theme based on today's date
  static SeasonalTheme current([DateTime? date]) {
    final now = date ?? DateTime.now();
    for (final theme in all) {
      if (theme.isActiveOn(now)) return theme;
    }
    return defaultTheme;
  }
}

/// Provider for current seasonal theme — auto-updates based on date
final seasonalThemeProvider = Provider<SeasonalTheme>((ref) {
  return SeasonalTheme.current();
});
