import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';

/// Onboarding Screen - Placeholder
///
/// Will include:
/// - SG.onboardingHeadline headline
/// - Illustration of reminder flow
/// - SG.continueText button
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            children: [
              Spacer(flex: 2),

              // Illustration placeholder
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.logoGradient,
                ),
                child: Icon(
                  Icons.notifications_active,
                  size: 80,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: AppTheme.spacingXL),

              Text(
                SG.onboardingHeadline,
                style: AppTypography.headlineLarge,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: AppTheme.spacingM),

              Text(
                SG.onboardingSubtitle,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              Spacer(flex: 3),

              // Continue button (≥48px touch target)
              SizedBox(
                width: double.infinity,
                height: AppTheme.minTouchTarget,
                child: ElevatedButton(
                  onPressed: () => context.go('/otp'),
                  child: Text(SG.continueText),
                ),
              ),

              const SizedBox(height: AppTheme.spacingL),
            ],
          ),
        ),
      ),
    );
  }
}
