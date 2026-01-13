import 'package:flutter/material.dart';

/// === DESIGN TOKENS: SPACING ===
/// 8pt grid system extracted from Stitch layouts
abstract class AppSpacing {
  // ════════════════════════════════════════════════════════════════════════════
  // BASE SPACING (8pt grid)
  // ════════════════════════════════════════════════════════════════════════════
  static const double xxs = 2; // Micro padding
  static const double xs = 4; // Icon-text gap
  static const double s = 8; // Tight padding
  static const double m = 16; // Default padding
  static const double l = 24; // Section gaps
  static const double xl = 32; // Large gaps
  static const double xxl = 48; // Screen sections

  // ════════════════════════════════════════════════════════════════════════════
  // COMPONENT SPACING
  // ════════════════════════════════════════════════════════════════════════════
  /// Screen horizontal padding
  static const double screenPadding = 24;

  /// OTP box gap (8px between boxes)
  static const double otpBoxGap = 16;

  /// Numpad row spacing
  static const double numpadRowGap = 16;

  /// Loading bar margin from bottom
  static const double loadingBarMargin = 48;
}

/// === DESIGN TOKENS: RADIUS ===
/// Border radius values from Stitch components
abstract class AppRadius {
  // ════════════════════════════════════════════════════════════════════════════
  // BORDER RADIUS (rounded corners)
  // ════════════════════════════════════════════════════════════════════════════
  static const double xs = 4; // Small chips, tags
  static const double s = 8; // Small cards
  static const double m = 12; // Buttons, inputs
  static const double l = 16; // OTP boxes, cards
  static const double xl = 24; // Large cards
  static const double xxl = 32; // Numpad top radius
  static const double full = 999; // Circular (badges, avatars)

  // ════════════════════════════════════════════════════════════════════════════
  // COMPONENT RADIUS
  // ════════════════════════════════════════════════════════════════════════════
  /// OTP input box corners
  static const double otpBox = 16;

  /// Numpad container top corners
  static const double numpadTop = 32;

  /// Button corners
  static const double button = 12;

  /// Card corners
  static const double card = 16;
}

/// === DESIGN TOKENS: SIZING ===
/// Component dimensions from Stitch screens
abstract class AppSizing {
  // ════════════════════════════════════════════════════════════════════════════
  // TOUCH TARGETS (≥44px per Apple HIG, ≥48px per Material)
  // ════════════════════════════════════════════════════════════════════════════
  static const double minTouchTarget = 48;
  static const double touchTargetLarge = 56;

  // ════════════════════════════════════════════════════════════════════════════
  // COMPONENT SIZES
  // ════════════════════════════════════════════════════════════════════════════
  /// Logo circle diameter (Splash)
  static const double logoSize = 180;

  /// Bell badge diameter on logo
  static const double bellBadgeSize = 48;

  /// OTP input box dimensions
  static const double otpBoxWidth = 65;
  static const double otpBoxHeight = 70;

  /// Numpad key width
  static const double numpadKeyWidth = 80;
  static const double numpadKeyHeight = 60;

  /// Icon sizes
  static const double iconS = 16;
  static const double iconM = 24;
  static const double iconL = 32;
  static const double iconXL = 48;

  /// Avatar sizes
  static const double avatarS = 32;
  static const double avatarM = 48;
  static const double avatarL = 56;

  // ════════════════════════════════════════════════════════════════════════════
  // DECORATIVE ELEMENTS (Splash)
  // ════════════════════════════════════════════════════════════════════════════
  static const double starSize = 70;
  static const double heartSize = 120;
  static const double checkmarkSize = 50;
  static const double arrowSize = 40;
  static const double loadingBarWidth = 200;
  static const double loadingBarHeight = 4;
}

/// === DESIGN TOKENS: ELEVATION ===
/// Shadow and elevation values
abstract class AppElevation {
  // ════════════════════════════════════════════════════════════════════════════
  // ELEVATION LEVELS
  // ════════════════════════════════════════════════════════════════════════════
  static const double none = 0;
  static const double low = 2;
  static const double medium = 4;
  static const double high = 8;

  // ════════════════════════════════════════════════════════════════════════════
  // BOX SHADOWS
  // ════════════════════════════════════════════════════════════════════════════
  /// Logo glow shadow
  static BoxShadow logoGlow(Color color) => BoxShadow(
    color: color.withValues(alpha: 0.3),
    blurRadius: 30,
    spreadRadius: 5,
  );

  /// Card shadow (subtle)
  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 10,
    offset: Offset(0, 4),
  );
}

/// === DESIGN TOKENS: ANIMATION ===
/// Duration and curve values
abstract class AppAnimation {
  // ════════════════════════════════════════════════════════════════════════════
  // DURATIONS
  // ════════════════════════════════════════════════════════════════════════════
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration splash = Duration(milliseconds: 2500);
  static const Duration cursorBlink = Duration(milliseconds: 500);

  // ════════════════════════════════════════════════════════════════════════════
  // CURVES
  // ════════════════════════════════════════════════════════════════════════════
  static const Curve ease = Curves.easeInOut;
  static const Curve easeOut = Curves.easeOut;
  static const Curve elastic = Curves.elasticOut;
}
