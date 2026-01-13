import 'package:flutter/material.dart';

/// === DESIGN TOKENS: COLORS ===
/// Didya Pink-Rose Theme
///
/// Primary palette: Dark Slate + Rose Pink + Gradient accents
/// Style: Gen Z Aesthetic, Caring, Warm
abstract class AppColors {
  // ════════════════════════════════════════════════════════════════════════════
  // PRIMARY ACCENT — Rose Pink
  // ════════════════════════════════════════════════════════════════════════════
  /// Rose Pink - Main accent color (buttons, active states, highlights)
  static const Color primary = Color(0xFFFF6B8A);
  static const Color primaryLight = Color(0xFFFF9DB5);
  static const Color primaryDark = Color(0xFFE5456B);

  // ════════════════════════════════════════════════════════════════════════════
  // BACKGROUNDS — Dark Slate (no more olive = no more Locket vibe)
  // ════════════════════════════════════════════════════════════════════════════
  /// Dark slate - Primary background
  static const Color background = Color(0xFF1A1B2E);
  static const Color backgroundLight = Color(0xFF252640);
  static const Color backgroundDark = Color(0xFF111120);

  // ════════════════════════════════════════════════════════════════════════════
  // SURFACES & CARDS
  // ════════════════════════════════════════════════════════════════════════════
  /// Surface - Cards, input fields, elevated content
  static const Color surface = Color(0xFF252640);
  static const Color surfaceLight = Color(0xFF2F3050);
  static const Color surfaceBorder = Color(0xFF3A3B5C);
  static const Color card = Color(0xFF222338);

  /// Numpad background
  static const Color numpadBg = Color(0xFF222338);

  // ════════════════════════════════════════════════════════════════════════════
  // TEXT
  // ════════════════════════════════════════════════════════════════════════════
  /// White - Primary text
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// Light lavender - Secondary text, hints
  static const Color textSecondary = Color(0xFFB0B1C8);

  /// Muted - Tertiary text, disabled, captions
  static const Color textTertiary = Color(0xFF8485A0);

  /// Dark - Text on pink backgrounds
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ════════════════════════════════════════════════════════════════════════════
  // DIVIDERS & BORDERS
  // ════════════════════════════════════════════════════════════════════════════
  static const Color divider = Color(0xFF3A3B5C);
  static const Color border = Color(0xFF3A3B5C);
  static const Color borderActive = primary; // Pink when active

  // ════════════════════════════════════════════════════════════════════════════
  // LOGO GRADIENT (Pink → Coral → Peach)
  // ════════════════════════════════════════════════════════════════════════════
  static const Color gradientPink = Color(0xFFFF6B8A); // Top-left
  static const Color gradientCoral = Color(0xFFFF8A7A); // Center
  static const Color gradientPeach = Color(0xFFFFA07A); // Bottom-right

  // Keep backwards compat names
  static const Color gradientGreen = Color(0xFFFF9DB5);
  static const Color gradientPurple = Color(0xFFD4698A);

  static const LinearGradient logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientPink, gradientCoral, gradientPeach],
  );

  // ════════════════════════════════════════════════════════════════════════════
  // SEMANTIC COLORS (Widget States)
  // ════════════════════════════════════════════════════════════════════════════
  /// Success - Checkmarks, completed states
  static const Color success = Color(0xFF4CAF50);

  /// Urgent - Countdown, warnings
  static const Color urgent = Color(0xFFE8654A);

  /// Orange - Streaks, fire emoji accent
  static const Color orange = Color(0xFFF39C12);

  /// Info - Help icons, neutral info
  static const Color info = Color(0xFF5DADE2);

  // ════════════════════════════════════════════════════════════════════════════
  // DECORATIVE ELEMENTS (Splash screen)
  // ════════════════════════════════════════════════════════════════════════════
  static const Color starYellow = Color(0xFFFFB5C5); // Pink star
  static const Color checkmarkGreen = Color(0xFF4CAF50);
  static const Color heartPurple = Color(0xFFFF6B8A); // Pink heart
  static const Color arrowGray = Color(0xFF4A4B6A);

  // ════════════════════════════════════════════════════════════════════════════
  // GRADIENTS
  // ════════════════════════════════════════════════════════════════════════════
  /// Background gradient (top → bottom)
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, backgroundDark],
  );

  /// Primary gradient (for loading bar, progress)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, primaryLight],
  );

  /// Bell badge gradient (pink circle)
  static const RadialGradient bellBadgeGradient = RadialGradient(
    colors: [primaryLight, primary],
    center: Alignment.center,
    radius: 0.8,
  );
}
