import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/badges/data/badge_model.dart';
import '../../core/l10n/app_strings.dart';


/// Shows a celebration dialog when a milestone is reached.
/// Only shows once per milestone (tracked in SharedPreferences).
class MilestoneCelebration {
  static const _prefix = 'milestone_shown_';

  /// Check and show celebration for any newly earned badges
  static Future<void> checkAndCelebrate(
    BuildContext context,
    List<BadgeDef> newlyEarned,
  ) async {
    if (newlyEarned.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();

    for (final badge in newlyEarned) {
      final key = '$_prefix${badge.id}';
      if (prefs.getBool(key) == true) continue; // Already shown

      await prefs.setBool(key, true);
      if (context.mounted) {
        await _showCelebrationDialog(context, badge);
      }
    }
  }

  static Future<void> _showCelebrationDialog(
    BuildContext context,
    BadgeDef badge,
  ) async {
    HapticFeedback.heavyImpact();

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'milestone',
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (ctx, anim, secondAnim, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
          child: FadeTransition(opacity: anim, child: child),
        );
      },
      pageBuilder: (ctx, anim, secondAnim) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1A1A2E),
                    badge.color.withValues(alpha: 0.15),
                    const Color(0xFF16213E),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: badge.color.withValues(alpha: 0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: badge.color.withValues(alpha: 0.3),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Confetti emoji row
                  const Text('🎉 🎊 🎉', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 16),
                  // Badge circle with glow
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: badge.color.withValues(alpha: 0.15),
                      border: Border.all(
                        color: badge.color.withValues(alpha: 0.5),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: badge.color.withValues(alpha: 0.4),
                          blurRadius: 30,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        badge.emoji,
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Title
                  ShaderMask(
                    shaderCallback:
                        (bounds) => LinearGradient(
                          colors: [badge.color, Colors.white],
                        ).createShader(bounds),
                    child: Text(
                      SG.newBadge,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Badge name
                  Text(
                    badge.name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: badge.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Description
                  Text(
                    badge.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Close button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: badge.color,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Tuyệt vời! 🎯',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
