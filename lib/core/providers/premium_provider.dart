import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../../features/user/data/user_repository.dart';
import '../../core/l10n/app_strings.dart';

// F-04 FIX: Removed hardcoded kAdminPhone constant.
// Admin status should use Firebase Custom Claims in the future.
// For now, isAdminProvider always returns false — enable via Custom Claims when ready.

/// Whether the current user is the admin (via Firebase Custom Claims — TODO)
final isAdminProvider = Provider<bool>((ref) {
  // TODO(security): Implement Firebase Custom Claims for admin role.
  // Until then, admin features are disabled for all users.
  return false;
});

/// Whether the current user has Premium active
final isPremiumProvider = Provider<bool>((ref) {
  // Admin always gets premium (currently disabled — see isAdminProvider)
  if (ref.watch(isAdminProvider)) return true;

  final userAsync = ref.watch(currentUserProfileProvider);
  return userAsync.whenOrNull(
        data: (user) {
          if (user == null) return false;
          if (!user.isPremium) return false;
          // Check expiry if set
          if (user.premiumExpiresAt != null &&
              user.premiumExpiresAt!.isBefore(DateTime.now())) {
            return false;
          }
          return true;
        },
      ) ??
      false;
});

/// Show premium gate dialog — returns true if user is premium, false otherwise
Future<bool> showPremiumGate(
  BuildContext context,
  WidgetRef ref, {
  String? feature,
}) async {
  final isPremium = ref.read(isPremiumProvider);
  if (isPremium) return true;

  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder:
        (ctx) =>
            _PremiumGateSheet(feature: feature ?? SG.premiumForFeature('')),
  );
  return false;
}

class _PremiumGateSheet extends StatelessWidget {
  final String feature;
  const _PremiumGateSheet({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF1A1A2E), const Color(0xFF16213E)],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // Crown icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.workspace_premium, size: 36, color: Colors.white),
          ),
          SizedBox(height: 16),
          ShaderMask(
            shaderCallback:
                (bounds) => LinearGradient(
                  colors: [AppColors.primary, AppColors.gradientCoral],
                ).createShader(bounds),
            child: Text(
              SG.premiumFeatureTitle,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            SG.premiumUpgradePrompt(feature),
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          SizedBox(height: 24),
          // Benefits preview
          _benefitRow(Icons.palette, SG.premiumExclusiveTheme),
          _benefitRow(Icons.favorite, SG.premiumUnlimitedAnniversary),
          _benefitRow(Icons.bar_chart, SG.premiumDetailedStats),
          _benefitRow(Icons.repeat, SG.premiumAutoRepeat),
          _benefitRow(Icons.shield, SG.premiumStreakBooster),
          _benefitRow(Icons.star, SG.premiumRatingReview),
          _benefitRow(Icons.videocam, SG.premiumVideoProof),
          SizedBox(height: 24),
          // Upgrade button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/premium');
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                SG.premiumUpgradeBtn,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              SG.later,
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefitRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
