import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/native_widget_service.dart';

/// Widget Theme - defines gradient colors for task cards
class WidgetTheme {
  final String name;
  final IconData icon;
  final List<Color> gradientColors;
  final bool isPremiumOnly;

  const WidgetTheme({
    required this.name,
    required this.icon,
    required this.gradientColors,
    this.isPremiumOnly = false,
  });

  // ==================== FREE THEMES ====================

  static const tet = WidgetTheme(
    name: 'Tet',
    icon: Icons.celebration,
    gradientColors: [
      Color(0xFF8B0000), // deep crimson
      Color(0xFF2D0A0A), // dark wine
    ],
  );

  static const valentine = WidgetTheme(
    name: 'Valentine',
    icon: Icons.favorite,
    gradientColors: [
      Color(0xFFB8255F), // deep rose
      Color(0xFF2D1B3D), // dark plum
    ],
  );

  static const summer = WidgetTheme(
    name: 'Summer',
    icon: Icons.wb_sunny,
    gradientColors: [
      Color(0xFFE65100), // warm amber
      Color(0xFF4E1A0E), // deep sunset
    ],
  );

  // ==================== PREMIUM THEMES ====================

  static const neon = WidgetTheme(
    name: 'Neon',
    icon: Icons.flash_on,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFF00F5FF), // cyan neon
      Color(0xFF0A0A2E), // dark navy
    ],
  );

  static const pastel = WidgetTheme(
    name: 'Pastel',
    icon: Icons.color_lens,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFFFFB5E8), // soft pink
      Color(0xFF2D1B2E), // muted plum
    ],
  );

  static const galaxy = WidgetTheme(
    name: 'Galaxy',
    icon: Icons.auto_awesome,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFF7B2FF7), // violet
      Color(0xFF0D0D2B), // deep space
    ],
  );

  static const retro = WidgetTheme(
    name: 'Retro',
    icon: Icons.radio,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFFFF6B35), // retro orange
      Color(0xFF1A0A05), // dark brown
    ],
  );

  static const streak = WidgetTheme(
    name: 'Streak Fire',
    icon: Icons.local_fire_department,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFFFF6B35), // warm orange
      Color(0xFF1A0A05), // deep ember
    ],
  );

  static const premium = WidgetTheme(
    name: 'Premium Gold',
    icon: Icons.workspace_premium,
    isPremiumOnly: true,
    gradientColors: [
      Color(0xFFDAA520), // gold
      Color(0xFF0D0D1A), // dark navy
    ],
  );

  static const List<WidgetTheme> all = [
    tet, valentine, summer, // free
    neon, pastel, galaxy, retro, streak, premium, // premium
  ];
}

/// Notifier to manage selected widget theme
class WidgetThemeNotifier extends StateNotifier<int> {
  WidgetThemeNotifier() : super(1); // Default: Didya Rose (index 1)

  void setTheme(int index) {
    if (index >= 0 && index < WidgetTheme.all.length) {
      state = index;
      // Push to native Android widget SharedPreferences
      NativeWidgetService.setWidgetTheme(index);
    }
  }

  WidgetTheme get currentTheme => WidgetTheme.all[state];
}

/// Provider for widget theme
final widgetThemeProvider = StateNotifierProvider<WidgetThemeNotifier, int>(
  (ref) => WidgetThemeNotifier(),
);

/// Helper to get current theme object
final currentWidgetThemeProvider = Provider<WidgetTheme>((ref) {
  final index = ref.watch(widgetThemeProvider);
  return WidgetTheme.all[index];
});
