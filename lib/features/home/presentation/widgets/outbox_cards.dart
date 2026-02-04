import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import 'home_shared.dart';

// ═══════════════════════════════════════════════════════════
//  OUTBOX CARD — Waiting on friend
// ═══════════════════════════════════════════════════════════
class OutboxCard extends ConsumerWidget {
  final TaskModel task;
  final Map<String, String?> friendAvatarMap;

  const OutboxCard({
    super.key,
    required this.task,
    required this.friendAvatarMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const orange = Color(0xFFFF9F43);
    return IntrinsicHeight(
      child: Row(
        children: [
          // ── Orange accent bar ──
          Container(
            width: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [orange, orange.withValues(alpha: 0.3)],
              ),
            ),
          ),
          // ── Card body ──
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                  topLeft: Radius.circular(4),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: orange.withValues(alpha: 0.10)),
              ),
              child: Row(
                children: [
                  HomeAvatar(
                    name: task.recipientName,
                    size: 40,
                    avatarUrl: friendAvatarMap[task.recipientId],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.content,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_upward_rounded,
                              size: 11,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              task.recipientName,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textTertiary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: orange.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.hourglass_bottom_rounded,
                                    size: 9,
                                    color: orange,
                                  ),
                                  const SizedBox(width: 3),
                                  const Text(
                                    'Chờ',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Delete button
                  GestureDetector(
                    onTap: () => confirmDeleteTask(context, ref, task),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4757).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: Color(0xFFFF4757),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Buzz button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      context.push(
                        '/send-buzz',
                        extra: {
                          'recipientName': task.recipientName,
                          'taskId': task.id,
                        },
                      );
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.gradientCoral],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.20),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SCHEDULED CARD — Scheduled outbox task
// ═══════════════════════════════════════════════════════════
class ScheduledCard extends ConsumerWidget {
  final TaskModel task;
  final Map<String, String?> friendAvatarMap;

  const ScheduledCard({
    super.key,
    required this.task,
    required this.friendAvatarMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Format scheduled time
    String timeLabel = '';
    if (task.scheduledAt != null) {
      final now = DateTime.now();
      final sa = task.scheduledAt!;
      final hm = DateFormat('HH:mm').format(sa);
      if (sa.day == now.day && sa.month == now.month && sa.year == now.year) {
        timeLabel = SG.todayAtTime(hm);
      } else if (sa.difference(now).inDays == 0 && sa.day == now.day + 1) {
        timeLabel = SG.tomorrowAtTime(hm);
      } else {
        timeLabel = '$hm ${sa.day}/${sa.month}';
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6C5CE7).withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          HomeAvatar(
            name: task.recipientName,
            size: 42,
            avatarUrl: friendAvatarMap[task.recipientId],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.content,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.send_rounded,
                      size: 11,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      task.recipientName,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C5CE7).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 10,
                            color: Color(0xFF6C5CE7),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            timeLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6C5CE7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Delete button only (no buzz for scheduled tasks)
          GestureDetector(
            onTap: () => confirmDeleteTask(context, ref, task),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFF4757).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: Color(0xFFFF4757),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  EXPIRED OUTBOX CARD — Sender's overdue tasks (red accent)
// ═══════════════════════════════════════════════════════════
class ExpiredOutboxCard extends ConsumerWidget {
  final TaskModel task;
  final Map<String, String?> friendAvatarMap;

  const ExpiredOutboxCard({
    super.key,
    required this.task,
    required this.friendAvatarMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const red = Color(0xFFFF4757);
    return IntrinsicHeight(
      child: Row(
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [red, red.withValues(alpha: 0.3)],
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                  topLeft: Radius.circular(4),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: red.withValues(alpha: 0.10)),
              ),
              child: Row(
                children: [
                  HomeAvatar(
                    name: task.recipientName,
                    size: 40,
                    avatarUrl: friendAvatarMap[task.recipientId],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.content,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_upward_rounded,
                              size: 11,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              task.recipientName,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textTertiary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: red.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                SG.expired,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: red,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Close / delete button
                  GestureDetector(
                    onTap: () => confirmDeleteTask(context, ref, task),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared delete-task confirmation dialog used by outbox cards.
void confirmDeleteTask(BuildContext context, WidgetRef ref, TaskModel task) {
  HapticFeedback.mediumImpact();
  showDialog(
    context: context,
    builder:
        (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            SG.deleteTaskTitle,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            SG.deleteTaskConfirm(task.content, task.recipientName),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                SG.cancel,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await ref
                      .read(taskRepositoryProvider)
                      .deleteTaskWithNotification(task.id);
                  if (context.mounted) {
                    AppSnackbar.showSuccess(
                      context,
                      SG.taskDeleted(task.content),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    AppSnackbar.showError(
                      context,
                      SG.deleteFailed(e.toString()),
                    );
                  }
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Color(0xFFFF4757),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
  );
}
