import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/streak_provider.dart';
import '../../../badges/data/badge_model.dart';
import '../../../badges/data/badge_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Streaks Screen - Chuỗi Kỷ Lục
/// Reference: design_by_googlestich/chuỗi_kỷ_lục_(streaks)
class StreaksScreen extends ConsumerWidget {
  const StreaksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakDataProvider);
    final streak = streakAsync.when(
      data: (d) => d,
      loading: () => const StreakData(),
      error: (_, __) => const StreakData(),
    );
    final badgeList = ref.watch(badgeDisplayListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStreakCircle(streak.currentStreak),
                    const SizedBox(height: 24),
                    _buildProgressCard(streak),
                    const SizedBox(height: 32),
                    _buildBadgesGrid(context, badgeList),
                    const SizedBox(height: 32),
                    _buildSkinsSection(context, streak.currentStreak),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(
              child: Text(
                SG.streaksRecordTitle,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCircle(int streakDays) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.3),
                  AppColors.primary.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
                width: 8,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  Text(
                    '$streakDays',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    SG.daysLabel,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (streakDays >= 3)
            Positioned(
              top: 10,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'On Fire!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(StreakData streak) {
    final streakMilestones =
        BadgeCatalog.all.where((b) => b.streakDaysRequired != null).toList()
          ..sort(
            (a, b) => a.streakDaysRequired!.compareTo(b.streakDaysRequired!),
          );

    final nextMilestone = streakMilestones.cast<BadgeDef?>().firstWhere(
      (b) => b!.streakDaysRequired! > streak.currentStreak,
      orElse: () => null,
    );

    final targetDays = nextMilestone?.streakDaysRequired ?? 100;
    final remaining = (targetDays - streak.currentStreak).clamp(0, targetDays);
    final progress = streak.currentStreak / targetDays;

    return Column(
      children: [
        Text(
          streak.currentStreak >= 3 ? SG.streakOnFire : SG.startStreak,
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        if (nextMilestone != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: nextMilestone.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              SG.nextMilestoneLabel(nextMilestone.emoji, nextMilestone.name),
              style: TextStyle(color: nextMilestone.color, fontSize: 13),
            ),
          ),
        SizedBox(height: 8),
        Text(
          SG.bestStreakLabel(streak.bestStreak),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SG.nextGoal,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    nextMilestone != null
                        ? '${nextMilestone.emoji} ${nextMilestone.name}'
                        : SG.allGoalsReached,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${streak.currentStreak}',
                    style: TextStyle(
                      color: nextMilestone?.color ?? AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '/$targetDays',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Stack(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            nextMilestone?.color ?? AppColors.primary,
                            (nextMilestone?.color ?? AppColors.primary)
                                .withValues(alpha: 0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                remaining > 0
                    ? SG.streakDaysRemaining(remaining)
                    : SG.goalReached,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BADGES GRID — Full badge catalog with earned/locked state
  // ═══════════════════════════════════════════════════════════════

  Widget _buildBadgesGrid(BuildContext context, List<BadgeDisplayItem> badges) {
    final earned = badges.where((b) => b.isUnlocked).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              SG.badges,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$earned/${badges.length}',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: 0.72,
          ),
          itemCount: badges.length,
          itemBuilder: (ctx, i) => _buildBadgeItem(context, badges[i]),
        ),
      ],
    );
  }

  Widget _buildBadgeItem(BuildContext context, BadgeDisplayItem item) {
    final unlocked = item.isUnlocked;
    final def = item.def;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _showBadgeDetail(context, item);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color:
                  unlocked
                      ? def.color.withValues(alpha: 0.15)
                      : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color:
                    unlocked
                        ? def.color.withValues(alpha: 0.4)
                        : AppColors.surfaceLight,
                width: 2,
              ),
              boxShadow:
                  unlocked
                      ? [
                        BoxShadow(
                          color: def.color.withValues(alpha: 0.25),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                      : null,
            ),
            child:
                unlocked
                    ? Center(
                      child: Text(
                        def.emoji,
                        style: const TextStyle(fontSize: 28),
                      ),
                    )
                    : const Icon(
                      Icons.lock_rounded,
                      color: AppColors.textTertiary,
                      size: 22,
                    ),
          ),
          const SizedBox(height: 6),
          Text(
            def.name,
            style: AppTypography.labelSmall.copyWith(
              color: unlocked ? Colors.white : AppColors.textTertiary,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showBadgeDetail(BuildContext context, BadgeDisplayItem item) {
    final def = item.def;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(
                color:
                    item.isUnlocked
                        ? def.color.withValues(alpha: 0.3)
                        : AppColors.surfaceLight,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color:
                        item.isUnlocked
                            ? def.color.withValues(alpha: 0.15)
                            : AppColors.surfaceLight,
                    shape: BoxShape.circle,
                    boxShadow:
                        item.isUnlocked
                            ? [
                              BoxShadow(
                                color: def.color.withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ]
                            : null,
                  ),
                  child:
                      item.isUnlocked
                          ? Center(
                            child: Text(
                              def.emoji,
                              style: const TextStyle(fontSize: 36),
                            ),
                          )
                          : const Icon(
                            Icons.lock_rounded,
                            color: AppColors.textTertiary,
                            size: 32,
                          ),
                ),
                const SizedBox(height: 16),
                Text(
                  def.name,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: item.isUnlocked ? def.color : Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  def.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                if (item.isUnlocked && item.earnedAt != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: def.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      SG.earnedDate(
                        item.earnedAt!.day,
                        item.earnedAt!.month,
                        item.earnedAt!.year,
                      ),
                      style: TextStyle(
                        color: def.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                if (!item.isUnlocked) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getUnlockHint(def),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
    );
  }

  String _getUnlockHint(BadgeDef def) {
    if (def.streakDaysRequired != null) {
      return SG.needStreakDays(def.streakDaysRequired!);
    }
    if (def.tasksCompletedRequired != null) {
      return SG.needCompleteTasks(def.tasksCompletedRequired!);
    }
    if (def.tasksSentRequired != null) {
      return SG.needSendTasks(def.tasksSentRequired!);
    }
    if (def.fiveStarRatingsRequired != null) {
      return SG.needFiveStarRatings(def.fiveStarRatingsRequired!);
    }
    return SG.keepGoing;
  }

  // ═══════════════════════════════════════════════════════════════
  //  SKINS SECTION — Widget skins unlocked by streak milestones
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSkinsSection(BuildContext context, int streakDays) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              SG.widgetSkins,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            TextButton(
              onPressed: () => context.push('/unlock-gift'),
              child: Text(
                SG.viewAllLabel,
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _buildSkinCard(
              'Neon City',
              streakDays >= 7,
              7,
              Colors.blue.shade900,
            ),
            _buildSkinCard(
              'Sunset',
              streakDays >= 14,
              14,
              Colors.orange.shade800,
            ),
            _buildSkinCard(
              'Forest',
              streakDays >= 21,
              21,
              Colors.green.shade900,
            ),
            _buildSkinCard(
              'Space',
              streakDays >= 30,
              30,
              Colors.purple.shade900,
            ),
            _buildSkinCard(
              'Diamond',
              streakDays >= 50,
              50,
              const Color(0xFF00D2D3),
            ),
            _buildSkinCard(
              'Phoenix',
              streakDays >= 100,
              100,
              const Color(0xFFFF6348),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSkinCard(
    String name,
    bool unlocked,
    int? daysToUnlock,
    Color bgColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow:
            unlocked
                ? [
                  BoxShadow(
                    color: bgColor.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
                : null,
      ),
      child: Stack(
        children: [
          if (!unlocked)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    color: Colors.white54,
                    size: 32,
                  ),
                  SizedBox(height: 8),
                  Text(
                    SG.streakUnlockDays(daysToUnlock ?? 0),
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          if (unlocked)
            Center(
              child: Icon(
                Icons.check_circle_rounded,
                color: Colors.white.withValues(alpha: 0.3),
                size: 48,
              ),
            ),
          Positioned(
            bottom: 12,
            left: 12,
            child: Row(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (unlocked) ...[
                  const SizedBox(width: 4),
                  Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
