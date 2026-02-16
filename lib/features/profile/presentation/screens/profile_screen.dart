import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/friend_avatar.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../../core/providers/widget_theme_provider.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../friend/data/friend_repository.dart';
import '../../../friend/data/friend_model.dart';
import '../../../user/data/user_repository.dart';
import '../../../../core/services/native_widget_service.dart';
import '../../../../core/services/anniversary_service.dart';
import '../../../../core/models/vip_rank.dart';
import '../../../streaks/data/streak_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Profile Screen - Stitch Design Lock
/// Reference: design_by_googlestich/trang_cá_nhân_&_widget
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  AppStrings get s => S(ref);
  int _localSelectedTheme = 1; // Default: Didya Rose
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  // Matches widget_style_screen.dart _WidgetSkin list exactly
  List<_ThemeOption> get _themes => [
    // ─── BASE THEMES ────────────────────────
    _ThemeOption(
      icon: Icons.auto_awesome,
      label: s.themeDidyaRose,
      primary: const Color(0xFFFF6B8A),
      bg: const Color(0xFF1A1B2E),
      text: const Color(0xFFFFFFFF),
      accent: const Color(0xFF252640),
      previewEmoji: '🌸',
      scatterEmojis: ['✨', '💖', '🌷', '💫'],
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      hasGlow: true,
    ),
    _ThemeOption(
      icon: Icons.gamepad_rounded,
      label: 'Retro',
      primary: const Color(0xFF39FF14),
      bg: const Color(0xFF0A0A0A),
      text: const Color(0xFF39FF14),
      accent: const Color(0xFF1A1A2E),
      previewEmoji: '👾',
      scatterEmojis: ['🕹️', '🎮', '💾', '📟'],
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      borderWidth: 3,
      hasDashedBorder: true,
    ),
    _ThemeOption(
      icon: Icons.auto_awesome,
      label: 'Y2K',
      primary: const Color(0xFFD500F9),
      bg: const Color(0xFF1A0033),
      text: const Color(0xFFEA80FC),
      accent: const Color(0xFF7C4DFF),
      previewEmoji: '💜',
      scatterEmojis: ['✨', '💎', '⭐', '🔮'],
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      hasGlow: true,
      isPremium: true,
      gradientBg: [const Color(0xFF1A0033), const Color(0xFF0D003F)],
    ),

    // ─── SEASONAL THEMES ────────────────────
    _ThemeOption(
      icon: Icons.celebration,
      label: s.themeTet,
      primary: const Color(0xFFD32F2F),
      bg: const Color(0xFFFFF8E1),
      text: const Color(0xFFB71C1C),
      accent: const Color(0xFFFFD600),
      previewEmoji: '🧧',
      scatterEmojis: ['🏮', '🧨', '🌸', '🎋'],
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      borderWidth: 3,
      isSeasonal: true,
      isPremium: true,
      gradientBg: [const Color(0xFFFFF8E1), const Color(0xFFFFECB3)],
    ),
    _ThemeOption(
      icon: Icons.favorite,
      label: 'Valentine',
      primary: const Color(0xFFEC407A),
      bg: const Color(0xFFFCE4EC),
      text: const Color(0xFFAD1457),
      accent: const Color(0xFFF48FB1),
      previewEmoji: '💕',
      scatterEmojis: ['💌', '🌹', '💋', '🦢'],
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      borderWidth: 2,
      hasGlow: true,
      isSeasonal: true,
      isPremium: true,
      gradientBg: [const Color(0xFFFCE4EC), const Color(0xFFF8BBD0)],
    ),
    _ThemeOption(
      icon: Icons.wb_sunny,
      label: s.themeSummer,
      primary: const Color(0xFFFF8F00),
      bg: const Color(0xFFFFF3E0),
      text: const Color(0xFFE65100),
      accent: const Color(0xFF00897B),
      previewEmoji: '☀️',
      scatterEmojis: ['🌊', '🏖️', '🐚', '🍉'],
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      isSeasonal: true,
      isPremium: true,
      gradientBg: [const Color(0xFFFFF3E0), const Color(0xFFE0F7FA)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -110,
            left: -120,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            top: 220,
            right: -110,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gradientCoral.withValues(alpha: 0.08),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionShell(
                          child: Center(child: _buildProfileCard()),
                        ),
                        const SizedBox(height: 14),
                        if (!ref.watch(isPremiumProvider)) ...[
                          _buildPremiumBanner(),
                          const SizedBox(height: 14),
                        ],
                        _buildSectionShell(child: _buildWidgetPreview()),
                        const SizedBox(height: 14),
                        _buildSectionShell(child: _buildFriendsList()),
                        const SizedBox(height: 14),
                        _buildSectionShell(child: _buildAnniversarySection()),
                        const SizedBox(height: 18),
                        _buildSaveButtonInline(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const DidyaBottomNav(currentTab: NavTab.profile),
    );
  }

  Widget _buildHeader() {
    final isPremium = ref.watch(isPremiumProvider);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.gradientCoral],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.profileTitle,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.workspace_premium_rounded,
              color: isPremium ? AppColors.primary : Colors.white54,
            ),
            onPressed: () => context.push('/premium'),
            tooltip: isPremium ? 'Premium ✓' : 'Nâng cấp Premium',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final avatarUrl = profile?.avatarUrl;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        width: 114,
        height: 114,
        errorBuilder:
            (_, __, ___) => Container(
              color: AppColors.surface,
              child: const Icon(
                Icons.person_rounded,
                size: 56,
                color: AppColors.textSecondary,
              ),
            ),
      );
    }
    return Container(
      color: AppColors.surface,
      child: const Icon(
        Icons.person_rounded,
        size: 56,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B2D4A), Color(0xFF23253E)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Builder(
                builder: (context) {
                  final isPremium = ref.watch(isPremiumProvider);
                  return Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.logoGradient,
                        ),
                        child: Container(
                          width: 114,
                          height: 114,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.background,
                            border: Border.all(
                              color: AppColors.background,
                              width: 3,
                            ),
                          ),
                          child: ClipOval(child: _buildProfileAvatar()),
                        ),
                      ),
                      if (isPremium)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => context.push('/edit-profile'),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              )
              .animate()
              .fadeIn(duration: 400.ms)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1, 1),
                duration: 400.ms,
              ),
          const SizedBox(height: 16),
          Text(
            ref.watch(currentUserProfileProvider).valueOrNull?.displayName ??
                'Didya User',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final streakAsync = ref.watch(streakDataProvider);
              final userStreak =
                  streakAsync.whenOrNull(data: (d) => d.currentStreak) ?? 0;
              final rank = VipRankCalculator.calculate(
                streak: userStreak,
                avgRating: 0,
              );
              return GestureDetector(
                onTap: () {
                  final uid = ref.read(authRepositoryProvider).currentUser?.uid;
                  if (uid != null) context.push('/friend-profile/$uid');
                },
                child: VipRankLabel(rank: rank),
              );
            },
          ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildPremiumBanner() {
    return GestureDetector(
      onTap: () => context.push('/premium'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF35263D), Color(0xFF251E35), Color(0xFF1A1B2E)],
          ),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Crown icon — pink gradient
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.upgradePremium,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.premiumFeatures,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primary.withValues(alpha: 0.6),
              size: 16,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildWidgetPreview() {
    final selectedTheme = _themes[_localSelectedTheme];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with gradient icon
        Row(
          children: [
            ShaderMask(
              shaderCallback:
                  (bounds) => AppColors.logoGradient.createShader(bounds),
              child: const Icon(
                Icons.palette_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              s.changeWidgetSkin,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push('/widget-style'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'PREVIEW',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
        const SizedBox(height: 20),

        // ═══ THEMED WIDGET PREVIEW (matches widget_style_screen) ═══
        AnimatedBuilder(
              animation: _floatController,
              builder: (context, child) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color:
                        selectedTheme.gradientBg != null
                            ? null
                            : selectedTheme.bg,
                    gradient:
                        selectedTheme.gradientBg != null
                            ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: selectedTheme.gradientBg!,
                            )
                            : null,
                    borderRadius: selectedTheme.borderRadius,
                    border:
                        selectedTheme.hasDashedBorder
                            ? null
                            : Border.all(
                              color: selectedTheme.primary.withValues(
                                alpha: 0.6,
                              ),
                              width: selectedTheme.borderWidth,
                            ),
                    boxShadow:
                        selectedTheme.hasGlow
                            ? [
                              BoxShadow(
                                color: selectedTheme.primary.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ]
                            : [
                              BoxShadow(
                                color: selectedTheme.primary.withValues(
                                  alpha: 0.1,
                                ),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                  ),
                  child: Stack(
                    children: [
                      // ── Dashed border overlay for Retro ──
                      if (selectedTheme.hasDashedBorder)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _DashedBorderPainter(
                              color: selectedTheme.primary,
                              borderRadius: selectedTheme.borderRadius,
                              strokeWidth: selectedTheme.borderWidth,
                            ),
                          ),
                        ),

                      // ── Main content (matches real widget layout) ──
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row: avatar + sender name + badge
                            Row(
                              children: [
                                // Sender avatar
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: selectedTheme.primary
                                      .withValues(alpha: 0.2),
                                  child: Icon(
                                    Icons.person,
                                    color: selectedTheme.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Sender name + subtitle
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.playLabel,
                                        style: TextStyle(
                                          color: selectedTheme.text,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        s.sentToYou,
                                        style: TextStyle(
                                          color: selectedTheme.text.withValues(
                                            alpha: 0.5,
                                          ),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Task count circle badge
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: selectedTheme.text,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '1',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            // Task title (larger, bold)
                            Text(
                              SG.buyBoba,
                              style: TextStyle(
                                color: selectedTheme.text,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Countdown row
                            Row(
                              children: [
                                Text('⏱', style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Text(
                                  '02 : 45',
                                  style: TextStyle(
                                    color: selectedTheme.text,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  s.remaining,
                                  style: TextStyle(
                                    color: selectedTheme.text.withValues(
                                      alpha: 0.5,
                                    ),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // CTA button — full width
                            Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                color: selectedTheme.primary,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow:
                                    selectedTheme.hasGlow
                                        ? [
                                          BoxShadow(
                                            color: selectedTheme.primary
                                                .withValues(alpha: 0.5),
                                            blurRadius: 8,
                                          ),
                                        ]
                                        : [],
                              ),
                              child: Center(
                                child: Text(
                                  s.takePhotoNow,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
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
                );
              },
            )
            .animate()
            .fadeIn(delay: 400.ms, duration: 500.ms)
            .scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1, 1),
              duration: 500.ms,
              curve: Curves.easeOut,
            ),

        const SizedBox(height: 24),

        // ═══ THEME SELECTOR CAROUSEL ═══
        SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _themes.length,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (context, index) {
                  final theme = _themes[index];
                  final isSelected = _localSelectedTheme == index;

                  return GestureDetector(
                    onTap: () async {
                      if (theme.isPremium) {
                        final allowed = await showPremiumGate(
                          context,
                          ref,
                          feature: 'theme "${theme.label}"',
                        );
                        if (!allowed) return;
                      }
                      setState(() => _localSelectedTheme = index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      width: 72,
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          // Swatch circle with gradient
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: isSelected ? 60 : 52,
                            height: isSelected ? 60 : 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                isSelected ? 20 : 16,
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: theme.gradientColors,
                              ),
                              border:
                                  isSelected
                                      ? Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                        width: 2.5,
                                      )
                                      : Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                        width: 1,
                                      ),
                              boxShadow:
                                  isSelected
                                      ? [
                                        BoxShadow(
                                          color: theme.gradientColors[0]
                                              .withValues(alpha: 0.5),
                                          blurRadius: 16,
                                          offset: const Offset(0, 4),
                                        ),
                                        BoxShadow(
                                          color: theme.gradientColors[1]
                                              .withValues(alpha: 0.3),
                                          blurRadius: 24,
                                          offset: const Offset(0, 8),
                                        ),
                                      ]
                                      : [
                                        BoxShadow(
                                          color: theme.gradientColors[0]
                                              .withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  theme.icon,
                                  color: Colors.white.withValues(
                                    alpha: isSelected ? 1 : 0.7,
                                  ),
                                  size: isSelected ? 26 : 22,
                                ),
                                if (theme.isPremium &&
                                    !ref.watch(isPremiumProvider))
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD700),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.lock,
                                        size: 10,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Label
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: AppTypography.labelSmall.copyWith(
                              color:
                                  isSelected
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                              fontSize: isSelected ? 12 : 11,
                            ),
                            child: Text(theme.label),
                          ),
                          // Active dot
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: isSelected ? 5 : 0,
                            height: isSelected ? 5 : 0,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient:
                                  isSelected
                                      ? LinearGradient(
                                        colors: theme.gradientColors,
                                      )
                                      : null,
                              boxShadow:
                                  isSelected
                                      ? [
                                        BoxShadow(
                                          color: theme.gradientColors[0]
                                              .withValues(alpha: 0.6),
                                          blurRadius: 4,
                                        ),
                                      ]
                                      : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
            .animate()
            .fadeIn(delay: 550.ms, duration: 400.ms)
            .slideY(begin: 0.15, end: 0, duration: 400.ms),

        const SizedBox(height: 16),

        // ═══ ADD WIDGET TO HOME SCREEN ═══
        GestureDetector(
          onTap: () async {
            final pinned = await NativeWidgetService.requestPinWidget();
            if (mounted && pinned) {
              AppSnackbar.showSuccess(context, s.widgetAddedToHome);
            }
          },
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_to_home_screen_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  s.addWidgetToHome,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 600.ms, duration: 400.ms),
      ],
    );
  }

  Widget _buildFriendsList() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const SizedBox.shrink();

    final friendsAsync = ref.watch(friendsListProvider(userId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.people, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              s.friends,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => context.push('/connect-friend'),
              child: Text(
                s.addPlus,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        friendsAsync.when(
          loading:
              () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
          error:
              (e, _) => Text(
                s.loadFriendsError,
                style: TextStyle(color: AppColors.textSecondary),
              ),
          data: (friends) {
            if (friends.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.surfaceBorder.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.noFriendsYet,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => context.push('/connect-friend'),
                        child: Text(
                          s.connectFriendNow,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children:
                  friends.map((friend) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildFriendItem(friend, userId),
                    );
                  }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFriendItem(FriendModel friend, String myUid) {
    final name = friend.displayName;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          FriendAvatar(name: name, avatarUrl: friend.avatarUrl, radius: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.more_horiz_rounded,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder:
                    (ctx) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.divider,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            leading: const Icon(
                              Icons.person_outline,
                              color: AppColors.textSecondary,
                            ),
                            title: Text(
                              s.viewProfile,
                              style: AppTypography.bodyMedium,
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              context.push(
                                '/friend-profile/${friend.friendUid}',
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.notifications_off_outlined,
                              color: AppColors.textSecondary,
                            ),
                            title: Text(
                              s.muteNotifs,
                              style: AppTypography.bodyMedium,
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              AppSnackbar.showInfo(context, s.notifDisabled);
                            },
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.person_remove_outlined,
                              color: AppColors.urgent,
                            ),
                            title: Text(
                              s.unfriend,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.urgent,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              showDialog(
                                context: context,
                                builder:
                                    (dialogCtx) => AlertDialog(
                                      backgroundColor: AppColors.surface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      title: Text(
                                        SG.unfriendConfirmQ(name),
                                        style: AppTypography.titleMedium
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      content: Text(
                                        SG.unfriendWarning(name),
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(dialogCtx),
                                          child: Text(
                                            s.close,
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            Navigator.pop(dialogCtx);
                                            try {
                                              await ref
                                                  .read(
                                                    friendRepositoryProvider,
                                                  )
                                                  .removeFriend(
                                                    myUid,
                                                    friend.friendUid,
                                                    myName:
                                                        ref
                                                            .read(
                                                              currentUserProfileProvider,
                                                            )
                                                            .valueOrNull
                                                            ?.displayName,
                                                  );
                                              if (mounted) {
                                                AppSnackbar.showSuccess(
                                                  context,
                                                  SG.unfriendDoneMsg(name),
                                                );
                                              }
                                            } catch (e) {
                                              if (mounted) {
                                                AppSnackbar.showError(
                                                  context,
                                                  SG.genericError(e.toString()),
                                                );
                                              }
                                            }
                                          },
                                          child: Text(
                                            s.confirmSend,
                                            style: TextStyle(
                                              color: AppColors.urgent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ─── ANNIVERSARY SECTION ──────────────────────────────────
  Widget _buildAnniversarySection() {
    final service = AnniversaryService();
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    return FutureBuilder<List<Anniversary>>(
      future: service.getAll(uid: uid),
      builder: (context, snapshot) {
        final list = snapshot.data ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  s.anniversarySection,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Text(
                  '${list.length}/${ref.watch(isPremiumProvider) ? '∞' : '${AnniversaryService.maxFreeAnniversaries}'}',
                  style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              s.notifyDayBefore,
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 12),
            ...list.asMap().entries.map((e) {
              final i = e.key;
              final ann = e.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE84393).withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE84393).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text('💕', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ann.label,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            ann.displayDate,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await service.remove(i, uid: uid);
                        setState(() {});
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFFF4757,
                          ).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: Color(0xFFFF4757),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (list.length < AnniversaryService.maxFreeAnniversaries ||
                ref.watch(isPremiumProvider))
              GestureDetector(
                onTap: () => _showAddAnniversaryDialog(context, service),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE84393).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE84393).withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: Color(0xFFE84393),
                      ),
                      SizedBox(width: 6),
                      Text(
                        s.addAnniversary,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFE84393),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showAddAnniversaryDialog(
    BuildContext context,
    AnniversaryService service,
  ) {
    final labelController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                s.addAnniversary,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: labelController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: s.hintAnniversaryName,
                      hintStyle: TextStyle(color: AppColors.textTertiary),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: Color(0xFFE84393),
                                surface: Color(0xFF1E1E2E),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: Color(0xFFE84393),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    s.close,
                    style: TextStyle(color: AppColors.textTertiary),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFE84393),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final label = labelController.text.trim();
                    if (label.isEmpty) return;
                    final uid =
                        ref.read(authRepositoryProvider).currentUser?.uid;
                    final success = await service.add(
                      Anniversary(
                        label: label,
                        month: selectedDate.month,
                        day: selectedDate.day,
                      ),
                      isPremium: ref.read(isPremiumProvider),
                      uid: uid,
                    );
                    if (!success && ctx.mounted) {
                      // Show premium gate for free users hitting limit
                      if (ctx.mounted) {
                        await showPremiumGate(
                          ctx,
                          ref,
                          feature: SG.unlimitedAnniversaryGate,
                        );
                      }
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    setState(() {});
                  },
                  child: Text(
                    s.saveChanges,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSectionShell({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: child,
    );
  }

  Widget _buildSaveButtonInline() {
    return ElevatedButton.icon(
      onPressed: () async {
        // Save theme to Riverpod provider (for in-app state)
        ref.read(widgetThemeProvider.notifier).setTheme(_localSelectedTheme);

        // Save theme to native Android widget via MethodChannel
        await NativeWidgetService.setWidgetTheme(_localSelectedTheme);

        if (mounted) {
          AppSnackbar.showSuccess(
            context,
            SG.savedSkinMsg(_themes[_localSelectedTheme].label),
          );
        }
      },
      icon: Icon(Icons.save),
      label: Text(SG.saveSkinLabel),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    );
  }
}

class _ThemeOption {
  final IconData icon;
  final String label;
  final Color primary;
  final Color bg;
  final Color text;
  final Color accent;
  final String previewEmoji;
  final List<String> scatterEmojis;
  final BorderRadius borderRadius;
  final double borderWidth;
  final bool hasDashedBorder;
  final bool hasGlow;
  final bool isSeasonal;
  final bool isPremium;
  final List<Color>? gradientBg;

  // Backwards-compat getters for gradient swatches
  Color get color => primary;
  List<Color> get gradientColors =>
      gradientBg ?? [primary.withValues(alpha: 0.8), bg];

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.primary,
    required this.bg,
    required this.text,
    required this.accent,
    this.previewEmoji = '',
    this.scatterEmojis = const [],
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.borderWidth = 2,
    this.hasDashedBorder = false,
    this.hasGlow = false,
    this.isSeasonal = false,
    this.isPremium = false,
    this.gradientBg,
  });
}

/// Dashed border painter for Retro theme
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final BorderRadius borderRadius;
  final double strokeWidth;

  _DashedBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

    final path =
        Path()..addRRect(
          borderRadius
              .resolve(TextDirection.ltr)
              .toRRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        );

    final dashWidth = 6.0;
    final dashSpace = 4.0;
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, end.clamp(0, metric.length)),
          paint,
        );
        distance = end + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}
