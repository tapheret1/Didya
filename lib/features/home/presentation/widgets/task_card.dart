import '../../../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../task/data/task_model.dart';

/// Task card widget for inbox/outbox display
/// Applies mobile-design patterns: 48px touch, const widgets
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final bool isInbox;
  final VoidCallback? onTap;
  final VoidCallback? onCameraTap;

  const TaskCard({
    super.key,
    required this.task,
    this.isInbox = true,
    this.onTap,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          color: _parseColor(task.backgroundColor),
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: sender/recipient + status
            Row(
              children: [
                _buildAvatar(),
                const SizedBox(width: AppTheme.spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isInbox ? task.senderName : task.recipientName,
                        style: AppTypography.labelMedium.copyWith(
                          color: Colors.black87,
                        ),
                      ),
                      if (task.deadline != null) _buildDeadline(),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),

            const SizedBox(height: AppTheme.spacingM),

            // Content
            Text(
              task.content,
              style: AppTypography.headlineSmall.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: AppTheme.spacingM),

            // Actions row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (task.proof != null)
                  _buildProofIndicator()
                else if (isInbox && task.status == TaskStatus.pending)
                  _buildCameraButton()
                else
                  const SizedBox.shrink(),
                if (task.reaction != null) _buildReaction(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.3),
      ),
      child:
          task.senderAvatar != null
              ? ClipOval(
                child: Image.network(
                  task.senderAvatar!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildAvatarFallback(),
                ),
              )
              : _buildAvatarFallback(),
    );
  }

  Widget _buildAvatarFallback() {
    final name = isInbox ? task.senderName : task.recipientName;
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppTypography.labelLarge.copyWith(color: Colors.black54),
      ),
    );
  }

  Widget _buildDeadline() {
    final remaining = task.deadline!.difference(DateTime.now());
    final isUrgent = remaining.inHours < 2;

    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 12,
          color: isUrgent ? AppColors.urgent : Colors.black54,
        ),
        const SizedBox(width: 4),
        Text(
          _formatRemaining(remaining),
          style: AppTypography.labelSmall.copyWith(
            color: isUrgent ? AppColors.urgent : Colors.black54,
          ),
        ),
      ],
    );
  }

  String _formatRemaining(Duration d) {
    if (d.isNegative) return SG.overdueExclaim;
    if (d.inDays > 0) return SG.nDaysUnit(d.inDays);
    if (d.inHours > 0) return SG.nHoursUnit(d.inHours);
    return SG.nMinutesUnit(d.inMinutes);
  }

  Widget _buildStatusBadge() {
    final (icon, color) = switch (task.status) {
      TaskStatus.done => (Icons.check_circle, AppColors.success),
      TaskStatus.buzzed => (Icons.notifications_active, AppColors.orange),
      TaskStatus.expired => (Icons.error, AppColors.urgent),
      TaskStatus.pending => (Icons.pending, Colors.black38),
      TaskStatus.scheduled => (Icons.timer, Colors.blueGrey),
      TaskStatus.rejected => (Icons.cancel, Colors.red),
    };

    return Icon(icon, color: color, size: 24);
  }

  Widget _buildCameraButton() {
    return Material(
      color: Colors.white.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
      child: InkWell(
        onTap: onCameraTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.spacingM,
            vertical: AppTheme.spacingS,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.camera_alt, color: Colors.black87, size: 20),
              SizedBox(width: AppTheme.spacingXS),
              Text(
                SG.takePhoto,
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProofIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppTheme.spacingS,
        vertical: AppTheme.spacingXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo, color: AppColors.success, size: 16),
          SizedBox(width: 4),
          Text(
            SG.photoTaken,
            style: AppTypography.labelSmall.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }

  Widget _buildReaction() {
    final emoji = switch (task.reaction) {
      'heart' => '❤️',
      'haha' => '😂',
      'love' => '😍',
      _ => '👍',
    };
    return Text(emoji, style: const TextStyle(fontSize: 24));
  }

  Color _parseColor(String hex) {
    try {
      final colorHex = hex.replaceAll('#', '');
      final v = int.parse('FF$colorHex', radix: 16);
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
}
