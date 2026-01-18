import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Unified snackbar style for the entire app.
/// Dark floating snackbar with gradient icon, matching app theme.
class AppSnackbar {
  AppSnackbar._();

  /// Show a success-style snackbar (check icon).
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, Icons.check_rounded, AppColors.primaryGradient);
  }

  /// Show an info-style snackbar (info icon).
  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message,
      Icons.info_outline_rounded,
      LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade700]),
    );
  }

  /// Show a warning-style snackbar (warning icon).
  static void showWarning(BuildContext context, String message) {
    _show(
      context,
      message,
      Icons.warning_amber_rounded,
      LinearGradient(colors: [Colors.orange.shade400, Colors.orange.shade700]),
    );
  }

  /// Show an error-style snackbar (error icon).
  static void showError(BuildContext context, String message) {
    _show(
      context,
      message,
      Icons.error_outline_rounded,
      LinearGradient(colors: [Colors.red.shade400, Colors.red.shade700]),
    );
  }

  static void _show(
    BuildContext context,
    String message,
    IconData icon,
    Gradient gradient,
  ) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
