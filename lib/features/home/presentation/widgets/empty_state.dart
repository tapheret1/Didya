import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../core/l10n/app_strings.dart';


/// Empty State — "Hết Task Rồi Nè!"
/// Dark theme with pink accents, matching the global design system.
class EmptyState extends StatelessWidget {
  final VoidCallback? onCreateReminder;

  const EmptyState({super.key, this.onCreateReminder});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            Color(0xFF151628), // slightly deeper at bottom
          ],
        ),
      ),
      child: Stack(
        children: [
          _buildDecorations(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 40),
                // Bell + heart illustration
                _buildIllustration()
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scale(
                      begin: Offset(0.8, 0.8),
                      end: Offset(1, 1),
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    ),
                SizedBox(height: 32),
                // Title
                Text(
                      SG.allDone,
                      style: AppTypography.headlineLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 500.ms)
                    .slideY(begin: 0.2, end: 0, duration: 500.ms),
                SizedBox(height: 8),
                // Subtitle
                Text(
                  SG.allClearGreat,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
                const SizedBox(height: 8),
                // Sparkles
                Icon(
                      Icons.auto_awesome,
                      color: AppColors.primaryLight,
                      size: 24,
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.3, 1.3),
                      duration: 1500.ms,
                    ),
                const SizedBox(height: 32),
                // CTA Button
                _buildCtaButton(context)
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 500.ms)
                    .slideY(begin: 0.3, end: 0, duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorations() {
    return Stack(
      children: [
        // Top-left pink glow dot
        Positioned(
          top: 60,
          left: 30,
          child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 12,
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(duration: 2000.ms)
              .then()
              .fadeOut(duration: 2000.ms),
        ),
        // Top-right sparkle
        Positioned(
          top: 80,
          right: 50,
          child: Icon(
                Icons.auto_awesome,
                color: AppColors.primaryLight.withValues(alpha: 0.3),
                size: 20,
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .rotate(begin: 0, end: 0.1, duration: 3000.ms),
        ),
        // Bottom-left dot
        Positioned(
          bottom: 200,
          left: 40,
          child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.gradientCoral.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.5, 1.5),
                duration: 2500.ms,
              ),
        ),
        // Right middle glow
        Positioned(
          top: 200,
          right: 30,
          child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryLight.withValues(alpha: 0.3),
                      blurRadius: 16,
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(duration: 1800.ms)
              .then()
              .fadeOut(duration: 1800.ms),
        ),
      ],
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Bell icon with heart
          Stack(
            clipBehavior: Clip.none,
            children: [
              ShaderMask(
                shaderCallback:
                    (bounds) => const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.gradientPink,
                        AppColors.gradientCoral,
                        AppColors.gradientPeach,
                      ],
                    ).createShader(bounds),
                child: const Icon(
                  Icons.notifications_rounded,
                  size: 72,
                  color: Colors.white,
                ),
              ),
              Positioned(
                right: -8,
                top: -4,
                child: Icon(Icons.favorite, color: AppColors.primary, size: 24),
              ),
            ],
          ),
          SizedBox(height: 12),
          // "Giỏi quá!" badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              SG.awesomeJob,
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaButton(BuildContext context) {
    return TapScale(
      onTap: onCreateReminder ?? () => context.push('/select-recipient'),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              SG.remindSomeone,
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
