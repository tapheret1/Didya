import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/vip_rank.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../streaks/data/streak_provider.dart';
import '../../../task/data/task_model.dart';
import '../../../../core/l10n/app_strings.dart';

/// Friend Profile Screen — View another user's profile with VIP rank
class FriendProfileScreen extends ConsumerStatefulWidget {
  final String friendUid;
  const FriendProfileScreen({super.key, required this.friendUid});

  @override
  ConsumerState<FriendProfileScreen> createState() =>
      _FriendProfileScreenState();
}

class _FriendProfileScreenState extends ConsumerState<FriendProfileScreen>
    with TickerProviderStateMixin {
  Map<String, dynamic>? _userData;
  bool _loading = true;
  int _tasksDone = 0;
  double _avgRating = 0;
  int _ratingCount = 0;
  int _streak = 0;

  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadUserData();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final myUid = ref.read(currentUserIdProvider) ?? '';

      // Read from publicProfiles (users collection is blocked for non-owner)
      final userDoc =
          await FirebaseFirestore.instance
              .collection('publicProfiles')
              .doc(widget.friendUid)
              .get();

      // Query tasks between ME and this friend only (Firestore rules
      // only allow reading tasks where you're sender or recipient).
      // Query 1: I sent tasks to this friend
      final sentToFriend =
          await FirebaseFirestore.instance
              .collection('tasks')
              .where('senderId', isEqualTo: myUid)
              .where('recipientId', isEqualTo: widget.friendUid)
              .get();

      // Query 2: This friend sent tasks to me
      final receivedFromFriend =
          await FirebaseFirestore.instance
              .collection('tasks')
              .where('senderId', isEqualTo: widget.friendUid)
              .where('recipientId', isEqualTo: myUid)
              .get();

      // Merge both query results
      final allDocs = [...sentToFriend.docs, ...receivedFromFriend.docs];
      final allTasks =
          allDocs
              .map((doc) => TaskModel.fromMap(doc.data(), id: doc.id))
              .toList();

      // Calculate real streak from task completion dates
      final streakData = StreakCalculator.calculate(allTasks);

      // Count done tasks and ratings
      final doneTasks =
          allTasks.where((t) => t.status == TaskStatus.done).toList();
      int totalRating = 0;
      int ratingCount = 0;
      for (final doc in allDocs) {
        final data = doc.data();
        if (data['status'] == 'done') {
          final rating = data['rating'] as int?;
          if (rating != null && rating > 0) {
            totalRating += rating;
            ratingCount++;
          }
        }
      }

      if (mounted) {
        setState(() {
          _userData = userDoc.data();
          _tasksDone = doneTasks.length;
          _avgRating = ratingCount > 0 ? totalRating / ratingCount : 0;
          _ratingCount = ratingCount;
          _streak = streakData.currentStreak;
          _loading = false;
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading friend profile: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_userData == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Text(
            SG.userNotFound,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      );
    }

    final displayName = _userData!['displayName'] as String? ?? SG.defaultUser;
    final avatarUrl = _userData!['avatarUrl'] as String?;
    final rank = VipRankCalculator.calculate(
      streak: _streak,
      avgRating: _avgRating,
    );
    final nextRank = VipRankCalculator.getNextRank(rank);
    final progress = VipRankCalculator.progressToNextRank(
      streak: _streak,
      avgRating: _avgRating,
      current: rank,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildRankHero(displayName, avatarUrl, rank),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildStatsRow(_streak),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildRankProgress(rank, nextRank, progress),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildRankHero(String name, String? avatarUrl, VipRankInfo rank) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 100, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            rank.gradientColors.first.withValues(alpha: 0.3),
            AppColors.background,
          ],
        ),
      ),
      child: Column(
        children: [
          // Animated avatar with rank glow
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              final glowOpacity = 0.3 + (_glowController.value * 0.4);
              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: rank.color.withValues(alpha: glowOpacity),
                      blurRadius: 30 + (_glowController.value * 20),
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: rank.gradientColors),
                  ),
                ),
                CircleAvatar(
                  radius: 45,
                  backgroundColor: AppColors.surface,
                  backgroundImage:
                      avatarUrl != null ? NetworkImage(avatarUrl) : null,
                  child:
                      avatarUrl == null
                          ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                          : null,
                ),
              ],
            ),
          ).animate().scale(
            begin: const Offset(0.5, 0.5),
            duration: 600.ms,
            curve: Curves.elasticOut,
          ),
          const SizedBox(height: 16),
          // Name
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 10),
          // Rank badge (custom widget, no emoji)
          VipRankLabel(
            rank: rank,
            badgeSize: 28,
            fontSize: 15,
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int streak) {
    return Row(
      children: [
        _buildStatCard(
          Icons.local_fire_department_rounded,
          Color(0xFFFF6B35),
          '$streak',
          'Streak',
        ),
        SizedBox(width: 12),
        _buildStatCard(
          Icons.star_rounded,
          Color(0xFFFFD700),
          _avgRating > 0 ? _avgRating.toStringAsFixed(1) : '—',
          SG.ratingsCount(_ratingCount),
        ),
        SizedBox(width: 12),
        _buildStatCard(
          Icons.check_circle_rounded,
          Color(0xFF4CAF50),
          '$_tasksDone',
          SG.completedTasks,
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildStatCard(
    IconData icon,
    Color accentColor,
    String value,
    String label,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: accentColor, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: accentColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankProgress(
    VipRankInfo current,
    VipRankInfo? next,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: current.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VipBadge(rank: current, size: 32),
              SizedBox(width: 10),
              Expanded(
                child:
                    next != null
                        ? Row(
                          children: [
                            Text(
                              SG.progressTo(''),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            VipBadge(rank: next, size: 22),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                next.name,
                                style: TextStyle(
                                  color: next.color,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                        : Text(
                          SG.topRankReached,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
              ),
              if (next != null)
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    color: current.color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(current.color),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Streak ≥${next.requiredStreak}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (next.requiredRating > 0)
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Rating ≥${next.requiredRating}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1);
  }
}
