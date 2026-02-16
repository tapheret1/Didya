import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/billing_service.dart';

import '../../../../core/l10n/app_strings.dart';

/// Premium Upsell & Activation Screen — with Google Play Billing
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String _selectedPlan = kPremiumMonthly;

  @override
  void initState() {
    super.initState();
    // Initialize billing service
    ref.read(billingServiceProvider);
  }

  Future<void> _purchase() async {
    final billing = ref.read(billingServiceProvider);
    final products = ref.read(productsProvider);

    final product = products.cast().firstWhere(
      (p) => p.id == _selectedPlan,
      orElse: () => null,
    );

    if (product != null) {
      await billing.buyProduct(product);
    } else {
      // F-01 FIX: Show error instead of mock-activating premium.
      // Previously this called _mockActivate() which was a backdoor.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SG.genericError(
                      'Product not available. Please try again later.',
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _restore() async {
    final billing = ref.read(billingServiceProvider);
    await billing.restorePurchases();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(SG.restoringPurchase),
          backgroundColor: Color(0xFF1A1A2E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);

    final billingStatus = ref.watch(billingStatusProvider);
    final products = ref.watch(productsProvider);
    final isPurchasing = billingStatus == BillingStatus.purchasing;

    // Try to get prices from products, fallback to defaults
    String monthlyPrice = '49.000đ';
    String yearlyPrice = '399.000đ';
    for (final p in products) {
      if (p.id == kPremiumMonthly) monthlyPrice = p.price;
      if (p.id == kPremiumYearly) yearlyPrice = p.price;
    }

    return Scaffold(
      backgroundColor: Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Text(
                        SG.premium,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Premium badge
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              if (isPremium) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        SG.premiumAlreadyActive,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ShaderMask(
                  shaderCallback:
                      (bounds) => LinearGradient(
                        colors: [AppColors.primary, AppColors.gradientCoral],
                      ).createShader(bounds),
                  child: Text(
                    SG.upgradeNow,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],

              SizedBox(height: 8),
              Text(
                isPremium ? SG.enjoyingPremium : SG.unlockAllFeatures,
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),

              // ─── Plan selection (only if not premium) ───
              if (!isPremium) ...[
                SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _planCard(
                          title: SG.monthlyPlan,
                          price: monthlyPrice,
                          subtitle: SG.perMonth,
                          isSelected: _selectedPlan == kPremiumMonthly,
                          onTap:
                              () => setState(
                                () => _selectedPlan = kPremiumMonthly,
                              ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _planCard(
                              title: SG.yearlyPlan,
                              price: yearlyPrice,
                              subtitle: SG.yearSavings,
                              isSelected: _selectedPlan == kPremiumYearly,
                              onTap:
                                  () => setState(
                                    () => _selectedPlan = kPremiumYearly,
                                  ),
                              highlight: true,
                            ),
                            Positioned(
                              top: -10,
                              right: 8,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFFF6B6B),
                                      Color(0xFFFF8E53),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  SG.popular,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 24),

              // Features grid
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _featureCard(
                      Icons.palette,
                      'Theme Premium',
                      SG.exclusiveThemes,
                      [Color(0xFF7B2FF7), Color(0xFF2196F3)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.favorite,
                      SG.anniversaryUnlimited,
                      SG.unlimitedAnniversaries,
                      [Color(0xFFE91E63), Color(0xFFF44336)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.bar_chart,
                      SG.stats,
                      SG.detailedDashboard,
                      [Color(0xFF00BCD4), Color(0xFF009688)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.repeat,
                      SG.repeatTask,
                      SG.autoRepeatTasks,
                      [Color(0xFFFF9800), Color(0xFFFF5722)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.shield,
                      'Streak Booster',
                      SG.streakProtection,
                      [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.star,
                      SG.ratingReview,
                      SG.ratingReviewDesc,
                      [Color(0xFFFF6B8A), Color(0xFFFF9DB5)],
                    ),
                    SizedBox(height: 12),
                    _featureCard(
                      Icons.videocam,
                      'Video Proof',
                      SG.videoProofDesc,
                      const [Color(0xFF9C27B0), Color(0xFFE91E63)],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child:
                      isPremium
                          // F-01 FIX: Removed client-side _deactivatePremium.
                          // Premium cancellation should go through Google Play
                          // subscription management, not direct Firestore manipulation.
                          ? Container(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: AppColors.primaryGradient,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  SG.premiumAlreadyActive,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : ElevatedButton(
                            onPressed: isPurchasing ? null : _purchase,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child:
                                isPurchasing
                                    ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.workspace_premium, size: 20),
                                        SizedBox(width: 6),
                                        Text(
                                          SG.subscribePremium,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                          ),
                ),
              ),

              // Restore purchases
              if (!isPremium) ...[
                SizedBox(height: 12),
                TextButton(
                  onPressed: _restore,
                  child: Text(
                    SG.restorePurchase,
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _planCard({
    required String title,
    required String price,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: isSelected ? AppColors.primary : Colors.white38,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.white38,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(
    IconData icon,
    String title,
    String subtitle,
    List<Color> gradient,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gradient[0].withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: gradient[0], size: 22),
        ],
      ),
    );
  }
}
