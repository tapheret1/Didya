import 'package:flutter/material.dart';
import 'app_colors.dart';


/// === DESIGN TOKENS: TYPOGRAPHY ===
/// Extracted from Stitch screen.png files
///
/// Font: Quicksand (rounded, friendly)
/// Style: Gen Z Aesthetic, modern Vietnamese support
abstract class AppTypography {
  // ════════════════════════════════════════════════════════════════════════════
  // FONT FAMILY
  // ════════════════════════════════════════════════════════════════════════════
  static const String fontFamily = 'Quicksand';

  /// Fallback for system fonts
  static const List<String> fontFamilyFallback = [
    'SF Pro',
    'Roboto',
    'sans-serif',
  ];

  // ════════════════════════════════════════════════════════════════════════════
  // DISPLAY (40px) - Splash logo text
  // ════════════════════════════════════════════════════════════════════════════
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: 0.5,
  );

  // ════════════════════════════════════════════════════════════════════════════
  // HEADLINE (28px, 22px) - Screen titles
  // ════════════════════════════════════════════════════════════════════════════
  /// Stitch source: Phone number "090 123 4567"
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: 0.5,
  );

  /// Stitch source: SG.enterOtp (yellow), "Didya" header
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Headline small - 18px
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ════════════════════════════════════════════════════════════════════════════
  // TITLE (20px, 18px) - Section headers
  // ════════════════════════════════════════════════════════════════════════════
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ════════════════════════════════════════════════════════════════════════════
  // BODY (16px, 14px) - Content text
  // ════════════════════════════════════════════════════════════════════════════
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Stitch source: "Mình sẽ nhắn mã code liền nè"
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// Body small - 12px
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  // ════════════════════════════════════════════════════════════════════════════
  // LABEL (14px, 12px, 11px) - Buttons, captions
  // ════════════════════════════════════════════════════════════════════════════
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  /// Stitch source: "XÁC THỰC SỐ ĐIỆN THOẠI"
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.4,
    letterSpacing: 1.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.4,
  );

  // ════════════════════════════════════════════════════════════════════════════
  // SPECIAL STYLES
  // ════════════════════════════════════════════════════════════════════════════

  /// OTP input numbers (28px, bold, centered)
  /// Stitch source: OTP box "4" digit
  static const TextStyle otpInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  /// Numpad numbers (28px, medium weight)
  /// Stitch source: Bottom numpad 1-9-0
  static const TextStyle numpad = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  /// Tagline (italic, yellow, script-like)
  /// Stitch source: "Đừng chỉ nhắc mình, hãy nhắc người mình yêu"
  static const TextStyle tagline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    color: AppColors.primary,
    height: 1.5,
  );

  /// Loading text with letter spacing
  /// Stitch source: "LOADING VIBE..."
  static const TextStyle loadingText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    letterSpacing: 2.5,
  );

  /// Resend timer link
  /// Stitch source: "Gửi lại (24s)"
  static const TextStyle resendLink = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    height: 1.4,
  );
}
