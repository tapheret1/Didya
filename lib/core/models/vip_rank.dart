import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

/// ──────────────────────────────────────────────────────────
/// VIP Rank System — 10 game-like tiers
/// Rank is computed from streak + average star rating.
/// Uses custom-designed icon badges instead of emojis.
/// ──────────────────────────────────────────────────────────

enum VipTier {
  tanBinh, // Tân binh
  dong, // Đồng
  bac, // Bạc
  vang, // Vàng
  bachKim, // Bạch Kim
  kimCuong, // Kim Cương
  caoThu, // Cao Thủ
  daiCaoThu, // Đại Cao Thủ
  huyenThoai, // Huyền Thoại
  thanThoai, // Thần Thoại
}

class VipRankInfo {
  final VipTier tier;
  final String Function() nameGetter;
  final IconData icon;
  final Color color;
  final List<Color> gradientColors;
  final int tierIndex; // 1–10
  final int requiredStreak;
  final double requiredRating;

  String get name => nameGetter();

  const VipRankInfo({
    required this.tier,
    required this.nameGetter,
    required this.icon,
    required this.color,
    required this.gradientColors,
    required this.tierIndex,
    required this.requiredStreak,
    required this.requiredRating,
  });
}

/// Builds a styled rank badge widget — gradient circle with icon
class VipBadge extends StatelessWidget {
  final VipRankInfo rank;
  final double size;
  const VipBadge({super.key, required this.rank, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: rank.gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: rank.color.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
          ),
        ],
      ),
      child: Icon(rank.icon, color: Colors.white, size: size * 0.55),
    );
  }
}

/// Builds a full rank label: [badge] + [name text]
class VipRankLabel extends StatelessWidget {
  final VipRankInfo rank;
  final double badgeSize;
  final double fontSize;
  const VipRankLabel({
    super.key,
    required this.rank,
    this.badgeSize = 24,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            rank.gradientColors.first.withValues(alpha: 0.25),
            rank.gradientColors.last.withValues(alpha: 0.1),
          ],
        ),
        border: Border.all(color: rank.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VipBadge(rank: rank, size: badgeSize),
          const SizedBox(width: 8),
          Text(
            rank.name,
            style: TextStyle(
              color: rank.color,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class VipRankCalculator {
  VipRankCalculator._();

  static final List<VipRankInfo> _ranks = [
    VipRankInfo(
      tier: VipTier.thanThoai,
      nameGetter: () => SG.rankThanThoai,
      icon: Icons.auto_awesome,
      color: Color(0xFFFF6B6B),
      gradientColors: [
        Color(0xFFFF6B6B),
        Color(0xFFFFD93D),
        Color(0xFF6BCB77),
        Color(0xFF4D96FF),
      ],
      tierIndex: 10,
      requiredStreak: 120,
      requiredRating: 4.8,
    ),
    VipRankInfo(
      tier: VipTier.huyenThoai,
      nameGetter: () => SG.rankHuyenThoai,
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFF9B59B6),
      gradientColors: [Color(0xFF8E44AD), Color(0xFFE74C3C)],
      tierIndex: 9,
      requiredStreak: 90,
      requiredRating: 4.5,
    ),
    VipRankInfo(
      tier: VipTier.daiCaoThu,
      nameGetter: () => SG.rankDaiCaoThu,
      icon: Icons.bolt_rounded,
      color: Color(0xFFFFD700),
      gradientColors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
      tierIndex: 8,
      requiredStreak: 60,
      requiredRating: 4.0,
    ),
    VipRankInfo(
      tier: VipTier.caoThu,
      nameGetter: () => SG.rankCaoThu,
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF6B35),
      gradientColors: [Color(0xFFFF6B35), Color(0xFFFF4500)],
      tierIndex: 7,
      requiredStreak: 45,
      requiredRating: 4.0,
    ),
    VipRankInfo(
      tier: VipTier.kimCuong,
      nameGetter: () => SG.rankKimCuong,
      icon: Icons.diamond_rounded,
      color: Color(0xFF00BCD4),
      gradientColors: [Color(0xFF00BCD4), Color(0xFF80DEEA)],
      tierIndex: 6,
      requiredStreak: 30,
      requiredRating: 3.5,
    ),
    VipRankInfo(
      tier: VipTier.bachKim,
      nameGetter: () => SG.rankBachKim,
      icon: Icons.shield_rounded,
      color: Color(0xFFE5E4E2),
      gradientColors: [Color(0xFFE5E4E2), Color(0xFFBDBDBD)],
      tierIndex: 5,
      requiredStreak: 21,
      requiredRating: 3.0,
    ),
    VipRankInfo(
      tier: VipTier.vang,
      nameGetter: () => SG.rankVang,
      icon: Icons.stars_rounded,
      color: Color(0xFFFFD700),
      gradientColors: [Color(0xFFFFD700), Color(0xFFFFA500)],
      tierIndex: 4,
      requiredStreak: 14,
      requiredRating: 2.5,
    ),
    VipRankInfo(
      tier: VipTier.bac,
      nameGetter: () => SG.rankBac,
      icon: Icons.military_tech_rounded,
      color: Color(0xFFC0C0C0),
      gradientColors: [Color(0xFFC0C0C0), Color(0xFF9E9E9E)],
      tierIndex: 3,
      requiredStreak: 7,
      requiredRating: 2.0,
    ),
    VipRankInfo(
      tier: VipTier.dong,
      nameGetter: () => SG.rankDong,
      icon: Icons.verified_rounded,
      color: Color(0xFFCD7F32),
      gradientColors: [Color(0xFFCD7F32), Color(0xFFA0522D)],
      tierIndex: 2,
      requiredStreak: 3,
      requiredRating: 0,
    ),
    VipRankInfo(
      tier: VipTier.tanBinh,
      nameGetter: () => SG.rankTanBinh,
      icon: Icons.eco_rounded,
      color: Color(0xFF9E9E9E),
      gradientColors: [Color(0xFF9E9E9E), Color(0xFF757575)],
      tierIndex: 1,
      requiredStreak: 0,
      requiredRating: 0,
    ),
  ];

  /// Calculate VIP rank from streak and average rating.
  /// Iterates from highest to lowest tier — returns first match.
  static VipRankInfo calculate({
    required int streak,
    required double avgRating,
  }) {
    for (final rank in _ranks) {
      if (streak >= rank.requiredStreak && avgRating >= rank.requiredRating) {
        return rank;
      }
    }
    return _ranks.last; // Tân binh
  }

  /// Get info for a specific tier
  static VipRankInfo getInfo(VipTier tier) {
    return _ranks.firstWhere((r) => r.tier == tier, orElse: () => _ranks.last);
  }

  /// Get all ranks, ordered from lowest to highest (for progress display)
  static List<VipRankInfo> get allRanks => _ranks.reversed.toList();

  /// Get next rank above the current one (null if max)
  static VipRankInfo? getNextRank(VipRankInfo current) {
    final allAscending = allRanks;
    final idx = allAscending.indexWhere((r) => r.tier == current.tier);
    if (idx < 0 || idx >= allAscending.length - 1) return null;
    return allAscending[idx + 1];
  }

  /// Calculate progress percentage toward the next rank (0.0 – 1.0)
  static double progressToNextRank({
    required int streak,
    required double avgRating,
    required VipRankInfo current,
  }) {
    final next = getNextRank(current);
    if (next == null) return 1.0; // already max rank

    final streakProgress =
        next.requiredStreak > current.requiredStreak
            ? ((streak - current.requiredStreak) /
                    (next.requiredStreak - current.requiredStreak))
                .clamp(0.0, 1.0)
            : 1.0;

    final ratingProgress =
        next.requiredRating > current.requiredRating
            ? ((avgRating - current.requiredRating) /
                    (next.requiredRating - current.requiredRating))
                .clamp(0.0, 1.0)
            : 1.0;

    // Both conditions must be met, so use the minimum
    return (streakProgress < ratingProgress) ? streakProgress : ratingProgress;
  }
}
