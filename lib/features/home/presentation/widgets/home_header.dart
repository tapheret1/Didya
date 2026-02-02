import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../core/l10n/app_strings.dart';


/// Home Header — Avatar + Greeting + Streak badge
class HomeHeader extends StatelessWidget {
  final String userName;
  final int streak;
  final String? avatarUrl;
  final VoidCallback? onStreakTap;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.streak,
    this.avatarUrl,
    this.onStreakTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          _buildAvatar()
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.15, end: 0, duration: 400.ms),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      SG.helloPrefix,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    ShaderMask(
                      shaderCallback:
                          (bounds) => const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.gradientCoral,
                            ],
                          ).createShader(bounds),
                      child: Text(
                        '$userName!',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _greetingText(),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
          ),
          TapScale(onTap: onStreakTap, child: _buildStreakBadge())
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideX(begin: 0.15, end: 0, duration: 400.ms),
        ],
      ),
    );
  }

  String _greetingText() {
    final h = DateTime.now().hour;
    if (h < 12) return SG.goodMorning;
    if (h < 18) return SG.goodAfternoon;
    return SG.goodEvening;
  }

  Widget _buildAvatar() {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.gradientCoral,
            Color(0xFFFF6B9D),
          ],
        ),
      ),
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
        ),
        child: ClipOval(
          child:
              avatarUrl != null
                  ? Image.network(
                    avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _avatarFallback(),
                  )
                  : _avatarFallback(),
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.gradientCoral],
        ),
      ),
      child: Center(
        child: Text(
          userName.isNotEmpty ? userName[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildStreakBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF6B00).withValues(alpha: 0.12),
            const Color(0xFFFF9500).withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFF6B00).withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Custom fire icon — gradient painted
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFF6B00), Color(0xFFFF9500)],
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            '$streak',
            style: AppTypography.titleMedium.copyWith(
              color: const Color(0xFFFF6B00),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
