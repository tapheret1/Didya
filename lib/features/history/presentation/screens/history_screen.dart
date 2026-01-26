import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../user/data/user_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// History Screen - Kỷ Niệm Feed
/// Shows real completed tasks from Firestore
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref);
    final userId = ref.watch(currentUserIdProvider) ?? '';
    final inboxAsync = ref.watch(inboxTasksProvider(userId));
    final outboxAsync = ref.watch(outboxTasksProvider(userId));
    final userProfile = ref.watch(currentUserProfileProvider).valueOrNull;
    final streak = userProfile?.streak ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, streak),
            Expanded(
              child: inboxAsync.when(
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                error:
                    (e, _) => Center(
                      child: Text(
                        s.dataLoadError,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                data: (inboxTasks) {
                  final outboxTasks = outboxAsync.valueOrNull ?? [];
                  // Combine completed tasks from both inbox and outbox
                  final completedTasks = [
                    ...inboxTasks.where((t) => t.status == TaskStatus.done),
                    ...outboxTasks.where((t) => t.status == TaskStatus.done),
                  ];
                  // Sort by creation date, newest first
                  completedTasks.sort(
                    (a, b) => b.createdAt.compareTo(a.createdAt),
                  );

                  if (completedTasks.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: completedTasks.length,
                    itemBuilder: (context, index) {
                      final task = completedTasks[index];
                      final isSender = task.senderId == userId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildMemoryCard(task: task, isSender: isSender),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DidyaBottomNav(currentTab: NavTab.home),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.photo_library_outlined,
              color: AppColors.primary.withValues(alpha: 0.5),
              size: 40,
            ),
          ),
          SizedBox(height: 20),
          Text(
            SG.noMemories,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            SG.firstCompletionPrompt(),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int streak) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            SG.historyTitle,
            style: AppTypography.headlineMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Spacer(),
          GestureDetector(
            onTap: () => context.push('/completion-history'),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    SG.detail,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: AppColors.textOnPrimary,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak Streak',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryCard({required TaskModel task, required bool isSender}) {
    final hasProof = task.proof != null && task.proof!.photoUrl.isNotEmpty;
    final timeAgo = _timeAgo(task.createdAt);
    final otherName = isSender ? task.recipientName : task.senderName;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo / proof area
          Stack(
            children: [
              Container(
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.surface,
                    ],
                  ),
                  image:
                      hasProof
                          ? DecorationImage(
                            image: NetworkImage(task.proof!.photoUrl),
                            fit: BoxFit.cover,
                          )
                          : null,
                ),
                child:
                    hasProof
                        ? null
                        : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: AppColors.success.withValues(alpha: 0.6),
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                SG.completedLabel,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
              ),
              // Task label badge
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    task.content,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          // Footer: avatars + info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Overlapping avatars
                SizedBox(
                  width: 56,
                  height: 36,
                  child: Stack(
                    children: [
                      Positioned(left: 0, child: _buildAvatar()),
                      Positioned(left: 20, child: _buildAvatar()),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                // Names & time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SG.youAndName(otherName),
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Reaction
                if (task.reaction != null)
                  Text(task.reaction!, style: const TextStyle(fontSize: 24)),
                Icon(Icons.favorite, color: Colors.pink.shade300, size: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: const Icon(Icons.person, color: AppColors.textSecondary, size: 18),
    );
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return SG.justNow;
    if (diff.inMinutes < 60) return SG.minutesAgoFull(diff.inMinutes);
    if (diff.inHours < 24) return SG.hoursAgoFull(diff.inHours);
    if (diff.inDays < 7) return SG.daysAgoFull(diff.inDays);
    return '${dateTime.day}/${dateTime.month}';
  }
}
