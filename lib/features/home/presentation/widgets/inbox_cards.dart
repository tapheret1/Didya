import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../task/data/task_model.dart';
import 'home_shared.dart';

// ═══════════════════════════════════════════════════════════
//  HERO CARD — Featured task, glassmorphic, premium
// ═══════════════════════════════════════════════════════════
class HeroCard extends StatelessWidget {
  final TaskModel task;

  const HeroCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final isBuzzed = task.status == TaskStatus.buzzed;
    final grad = gradientForName(task.senderName);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/task-cards', extra: {'initialTaskId': task.id});
      },
      child: IntrinsicHeight(
        child: Row(
          children: [
            // ── Accent bar left ──
            Container(
              width: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors:
                      isBuzzed
                          ? [
                            AppColors.urgent,
                            AppColors.urgent.withValues(alpha: 0.4),
                          ]
                          : [grad[0], grad[1]],
                ),
              ),
            ),
            const SizedBox(width: 0),
            // ── Card body ──
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      grad[0].withValues(alpha: 0.10),
                      grad[1].withValues(alpha: 0.04),
                      AppColors.surface.withValues(alpha: 0.7),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(22),
                    bottomRight: Radius.circular(22),
                    topLeft: Radius.circular(6),
                    bottomLeft: Radius.circular(6),
                  ),
                  border: Border.all(
                    color:
                        isBuzzed
                            ? AppColors.urgent.withValues(alpha: 0.30)
                            : grad[0].withValues(alpha: 0.12),
                  ),
                  boxShadow: [
                    if (isBuzzed)
                      BoxShadow(
                        color: AppColors.urgent.withValues(alpha: 0.10),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    BoxShadow(
                      color: grad[0].withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        HomeAvatar(
                          name: task.senderName,
                          size: 48,
                          avatarUrl: task.senderAvatar,
                          glow: isBuzzed,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      task.senderName,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.95,
                                        ),
                                        fontWeight: FontWeight.w700,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isBuzzed) ...[
                                    const SizedBox(width: 8),
                                    const BuzzedBadge(),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                timeAgo(task.createdAt),
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textTertiary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ArrowButton(),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      task.content,
                      style: AppTypography.headlineSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        fontSize: 22,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (task.deadline != null) ...[
                      const SizedBox(height: 14),
                      DeadlinePill(deadline: task.deadline!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  COMPACT CARD — Secondary inbox task row
// ═══════════════════════════════════════════════════════════
class CompactCard extends StatelessWidget {
  final TaskModel task;

  const CompactCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final isBuzzed = task.status == TaskStatus.buzzed;
    final grad = gradientForName(task.senderName);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/task-cards', extra: {'initialTaskId': task.id});
      },
      child: IntrinsicHeight(
        child: Row(
          children: [
            // ── Accent bar ──
            Container(
              width: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors:
                      isBuzzed
                          ? [
                            AppColors.urgent,
                            AppColors.urgent.withValues(alpha: 0.3),
                          ]
                          : [
                            grad[0].withValues(alpha: 0.7),
                            grad[1].withValues(alpha: 0.3),
                          ],
                ),
              ),
            ),
            // ── Card body ──
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    topLeft: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                  border: Border.all(
                    color:
                        isBuzzed
                            ? AppColors.urgent.withValues(alpha: 0.15)
                            : AppColors.divider.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    HomeAvatar(
                      name: task.senderName,
                      size: 36,
                      avatarUrl: task.senderAvatar,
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
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                task.senderName,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textTertiary,
                                  fontSize: 11,
                                ),
                              ),
                              if (isBuzzed) ...[
                                const SizedBox(width: 6),
                                const BuzzedDot(),
                              ],
                              if (task.deadline != null) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 10,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  shortDeadline(task.deadline!),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const ArrowButton(small: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  EXPIRED INBOX CARD — Recipient's overdue tasks (red)
// ═══════════════════════════════════════════════════════════
class ExpiredInboxCard extends StatelessWidget {
  final TaskModel task;

  const ExpiredInboxCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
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
                    name: task.senderName,
                    size: 40,
                    avatarUrl: task.senderAvatar,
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
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_downward_rounded,
                              size: 11,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              task.senderName,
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
