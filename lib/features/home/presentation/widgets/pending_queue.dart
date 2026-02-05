import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../task/data/task_model.dart';
import '../../../../core/l10n/app_strings.dart';

/// Pending Queue - Horizontal scroll chips showing waiting tasks
/// Stitch: 36px height, 28px avatar, rounded-full
class PendingQueue extends StatelessWidget {
  final List<TaskModel> tasks;

  const PendingQueue({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _PendingChip(task: task);
        },
      ),
    );
  }
}

class _PendingChip extends StatelessWidget {
  final TaskModel task;

  const _PendingChip({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 4, right: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar (28px)
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            clipBehavior: Clip.antiAlias,
            child:
                task.senderAvatar != null
                    ? Image.network(
                      task.senderAvatar!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildAvatarFallback(),
                    )
                    : _buildAvatarFallback(),
          ),
          SizedBox(width: 8),
          // Text
          Text(
            SG.waitingForSender(task.senderName),
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      color: AppColors.surfaceLight,
      child: Center(
        child: Text(
          task.senderName.isNotEmpty ? task.senderName[0].toUpperCase() : '?',
          style: AppTypography.labelSmall,
        ),
      ),
    );
  }
}
