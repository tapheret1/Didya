import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../friend/data/friend_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// Completion History Screen - Nhật Ký Hoàn Thành
/// Uses real Firestore data instead of mock data
class CompletionHistoryScreen extends ConsumerStatefulWidget {
  const CompletionHistoryScreen({super.key});

  @override
  ConsumerState<CompletionHistoryScreen> createState() =>
      _CompletionHistoryScreenState();
}

class _CompletionHistoryScreenState
    extends ConsumerState<CompletionHistoryScreen> {
  AppStrings get s => S(ref);
  int _selectedFilter = 0; // 0=all, 1=sent, 2=received

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider) ?? '';
    final inboxAsync = ref.watch(inboxTasksProvider(userId));
    final outboxAsync = ref.watch(outboxTasksProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildFilterTabs(),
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

                  // Build friend avatar lookup map
                  final friendsAsync = ref.watch(friendsListProvider(userId));
                  final friendAvatarMap = <String, String?>{};
                  friendsAsync.whenData((friends) {
                    for (final f in friends) {
                      friendAvatarMap[f.friendUid] = f.avatarUrl;
                    }
                  });

                  // Apply filter
                  List<TaskModel> filteredTasks;
                  if (_selectedFilter == 1) {
                    // Sent only
                    filteredTasks = [...outboxTasks];
                  } else if (_selectedFilter == 2) {
                    // Received only
                    filteredTasks = [...inboxTasks];
                  } else {
                    // All
                    filteredTasks = [...inboxTasks, ...outboxTasks];
                  }
                  filteredTasks.sort(
                    (a, b) => b.createdAt.compareTo(a.createdAt),
                  );

                  if (filteredTasks.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      final isSender = task.senderId == userId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTaskCard(
                          task: task,
                          isSender: isSender,
                          friendAvatarMap: friendAvatarMap,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const DidyaBottomNav(currentTab: NavTab.home),
          ],
        ),
      ),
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
              Icons.checklist_rounded,
              color: AppColors.primary.withValues(alpha: 0.5),
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            s.noJournal,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            SG.firstTaskPrompt(),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.textPrimary,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              Text(
                s.completionHistoryTitle,
                style: AppTypography.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'History',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => _selectedFilter = 0),
            child: _buildFilterChip(
              s.all,
              _selectedFilter == 0,
              icon: Icons.filter_list,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedFilter = 1),
            child: _buildFilterChip(
              s.sent,
              _selectedFilter == 1,
              icon: Icons.send,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedFilter = 2),
            child: _buildFilterChip(
              s.received,
              _selectedFilter == 2,
              icon: Icons.inbox,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isActive, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border:
            isActive
                ? null
                : Border.all(
                  color: AppColors.surfaceBorder.withValues(alpha: 0.3),
                ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color:
                  isActive ? AppColors.textOnPrimary : AppColors.textSecondary,
              size: 16,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color:
                  isActive ? AppColors.textOnPrimary : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard({
    required TaskModel task,
    required bool isSender,
    required Map<String, String?> friendAvatarMap,
  }) {
    final otherName = isSender ? task.recipientName : task.senderName;
    final isDone = task.status == TaskStatus.done;
    final isBuzzed = task.status == TaskStatus.buzzed;
    final statusLabel =
        isDone
            ? s.completedStatus
            : isBuzzed
            ? s.buzzedStatus
            : s.waitingStatus;
    final statusColor =
        isDone
            ? AppColors.success
            : isBuzzed
            ? AppColors.urgent
            : const Color(0xFFFF9F43);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                backgroundImage: () {
                  // For sent tasks, look up recipient avatar from friends list
                  // For received tasks, use senderAvatar from the task
                  final avatarUrl =
                      isSender
                          ? friendAvatarMap[task.recipientId]
                          : task.senderAvatar;
                  if (avatarUrl != null && avatarUrl.isNotEmpty) {
                    return NetworkImage(avatarUrl);
                  }
                  return null;
                }(),
                child: () {
                  final avatarUrl =
                      isSender
                          ? friendAvatarMap[task.recipientId]
                          : task.senderAvatar;
                  if (avatarUrl == null || avatarUrl.isEmpty) {
                    return Text(
                      otherName.isNotEmpty ? otherName[0] : '?',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    );
                  }
                  return null;
                }(),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSender
                          ? SG.sentToName(otherName)
                          : SG.fromName(otherName),
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _timeAgo(task.createdAt),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Task content
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _parseColor(task.backgroundColor).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              task.content,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Reaction
          if (task.reaction != null) ...[
            const SizedBox(height: 8),
            Text(task.reaction!, style: const TextStyle(fontSize: 22)),
          ],
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      final cleaned = hex.replaceFirst('#', '');
      final v = int.parse('FF$cleaned', radix: 16);
      return Color.fromARGB(
        (v >> 24) & 0xFF,
        (v >> 16) & 0xFF,
        (v >> 8) & 0xFF,
        v & 0xFF,
      );
    } catch (_) {
      return AppColors.primary;
    }
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return s.justNow;
    if (diff.inMinutes < 60) return SG.minutesAgoFull(diff.inMinutes);
    if (diff.inHours < 24) return SG.hoursAgoFull(diff.inHours);
    if (diff.inDays < 7) return SG.daysAgoFull(diff.inDays);
    return '${dateTime.day}/${dateTime.month}';
  }
}
