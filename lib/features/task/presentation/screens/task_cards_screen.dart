import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../streaks/data/streak_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Task Cards Screen - Swipeable task cards using REAL Firestore data
class TaskCardsScreen extends ConsumerStatefulWidget {
  final String? initialTaskId;
  const TaskCardsScreen({super.key, this.initialTaskId});

  @override
  ConsumerState<TaskCardsScreen> createState() => _TaskCardsScreenState();
}

class _TaskCardsScreenState extends ConsumerState<TaskCardsScreen> {
  AppStrings get s => S(ref);
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _countdownTimer;
  bool _initialJumpDone = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider) ?? '';
    final inboxAsync = ref.watch(inboxTasksProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AppColors.textSecondary,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text(
                      SG.errorLoadingTasks,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
          data: (allTasks) {
            // Filter to only pending / buzzed tasks
            final tasks =
                allTasks
                    .where(
                      (t) =>
                          t.status == TaskStatus.pending ||
                          t.status == TaskStatus.buzzed,
                    )
                    .toList();

            if (tasks.isEmpty) {
              return _buildEmptyState();
            }

            // Jump to the tapped task on first load
            if (!_initialJumpDone && widget.initialTaskId != null) {
              _initialJumpDone = true;
              final idx = tasks.indexWhere((t) => t.id == widget.initialTaskId);
              if (idx > 0) {
                _currentPage = idx;
                _pageController = PageController(
                  viewportFraction: 0.85,
                  initialPage: idx,
                );
              }
            }

            return Column(
              children: [
                _buildHeader(tasks.length),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged:
                        (index) => setState(() => _currentPage = index),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _buildTaskCard(task, index == _currentPage);
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _buildActions(tasks),
                const SizedBox(height: 32),
              ],
            );
          },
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
              Icons.check_circle_outline_rounded,
              color: AppColors.primary.withValues(alpha: 0.5),
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            s.noMoreTasks,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.greatJob,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                s.goBack,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CURRENT DECK',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'My Tasks ($count)',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.textSecondary),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }

  /// Determine card color based on remaining time
  Color _cardColor(Duration remaining) {
    if (remaining.isNegative || remaining.inMinutes < 5) {
      return const Color(0xFFDC2626);
    } else if (remaining.inMinutes < 30) {
      return const Color(0xFFEA580C);
    } else if (remaining.inMinutes < 60) {
      return const Color(0xFFD97706);
    }
    return AppColors.primary;
  }

  bool _isUrgent(Duration remaining) => remaining.inMinutes < 30;

  Widget _buildTaskCard(TaskModel task, bool isActive) {
    final deadline =
        task.deadline ?? task.createdAt.add(const Duration(hours: 6));
    final remaining = deadline.difference(DateTime.now());
    final urgent = _isUrgent(remaining) || task.status == TaskStatus.buzzed;
    final cardColor =
        task.status == TaskStatus.buzzed
            ? const Color(0xFFDC2626)
            : _cardColor(remaining);
    final expired = remaining.isNegative;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: isActive ? 24 : 48),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(32),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: cardColor.withValues(alpha: 0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ]
                  : [],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header badges
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (urgent || expired || task.status == TaskStatus.buzzed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            expired
                                ? Icons.warning_amber
                                : task.status == TaskStatus.buzzed
                                ? Icons.notifications_active_rounded
                                : Icons.bolt,
                            color: expired ? Colors.amber : Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            expired
                                ? s.expiredLabel
                                : task.status == TaskStatus.buzzed
                                ? 'BUZZ!'
                                : 'URGENT',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              task.senderAvatar != null &&
                                      task.senderAvatar!.isNotEmpty
                                  ? NetworkImage(task.senderAvatar!)
                                  : null,
                          child:
                              task.senderAvatar == null ||
                                      task.senderAvatar!.isEmpty
                                  ? Text(
                                    task.senderName.isNotEmpty
                                        ? task.senderName[0]
                                        : '?',
                                    style: TextStyle(
                                      color: cardColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  )
                                  : null,
                        ),
                        SizedBox(width: 6),
                        Text(
                          SG.fromSenderShort(task.senderName),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Drag indicator
              const Spacer(),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 32),
              // Task title
              Text(
                task.content,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                expired ? s.expiredExclaim : "Don't break the streak",
                style: TextStyle(
                  color: expired ? Colors.white70 : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              // Countdown timer
              _buildCountdown(remaining, urgent || expired),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountdown(Duration remaining, bool isUrgent) {
    final total = remaining.isNegative ? Duration.zero : remaining;
    final h = total.inHours;
    final m = total.inMinutes.remainder(60);
    final s = total.inSeconds.remainder(60);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _buildTimeUnit(h.toString().padLeft(2, '0'), 'HRS', isUrgent),
        ),
        Text(
          ':',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: _buildTimeUnit(m.toString().padLeft(2, '0'), 'MIN', isUrgent),
        ),
        Text(
          ':',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: _buildTimeUnit(s.toString().padLeft(2, '0'), 'SEC', isUrgent),
        ),
      ],
    );
  }

  Widget _buildTimeUnit(String value, String label, bool isUrgent) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: isUrgent ? Colors.black : Colors.black87,
            borderRadius: BorderRadius.circular(20),
            border:
                isUrgent
                    ? Border.all(color: Colors.red.shade300, width: 1.5)
                    : null,
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                color: isUrgent ? Colors.red.shade200 : Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isUrgent ? Colors.white70 : Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(List<TaskModel> tasks) {
    final currentTask =
        tasks.isNotEmpty
            ? tasks[_currentPage.clamp(0, tasks.length - 1)]
            : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // Camera proof — for the CURRENT card
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  currentTask == null
                      ? null
                      : () {
                        HapticFeedback.mediumImpact();
                        context.push(
                          '/camera-proof',
                          extra: {
                            'task': currentTask,
                            'taskTitle': currentTask.content,
                            'senderName': currentTask.senderName,
                          },
                        );
                      },
              icon: Icon(Icons.camera_alt),
              label: Text(
                s.takeProof,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
          // Decline button — shows reason dialog
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  currentTask == null
                      ? null
                      : () async {
                        final shouldDismiss = await _showDismissDialog(
                          currentTask,
                        );
                        if (shouldDismiss == true && mounted) {
                          AppSnackbar.showWarning(
                            context,
                            SG.rejectedTask(currentTask.content),
                          );
                        }
                      },
              icon: const Icon(Icons.close_rounded, size: 18),
              label: Text(
                s.rejectBtn,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.withValues(alpha: 0.8),
                side: BorderSide(color: Colors.red.withValues(alpha: 0.3)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDismissDialog(TaskModel task) {
    return showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              s.skipTask,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  SG.taskFromSender(task.content, task.senderName),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                SizedBox(height: 16),
                _buildDismissOption(
                  s.busy,
                  Icons.schedule,
                  Colors.orange,
                  task: task,
                  reason: 'busy',
                ),
                SizedBox(height: 8),
                _buildDismissOption(
                  s.alreadyDone,
                  Icons.check_circle,
                  Colors.green,
                  task: task,
                  reason: 'done',
                ),
                SizedBox(height: 8),
                _buildDismissOption(
                  s.wontDo,
                  Icons.close,
                  Colors.red,
                  task: task,
                  reason: 'reject',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  SG.cancel,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildDismissOption(
    String label,
    IconData icon,
    Color color, {
    required TaskModel task,
    String reason = 'busy',
  }) {
    return GestureDetector(
      onTap: () async {
        Navigator.pop(context, true);
        // Actually reject the task in Firestore + notify sender
        try {
          await ref
              .read(taskRepositoryProvider)
              .rejectTask(
                task.id,
                reason: reason,
                recipientName: task.recipientName,
              );
        } catch (e) {
          if (kDebugMode) debugPrint('❌ rejectTask failed: $e');
        }
        // Apply streak penalty (5 rejections = -1 streak)
        ref.read(streakPenaltyCountProvider.notifier).applyPenalty();
        final penaltyCount = ref.read(streakPenaltyCountProvider);
        if (mounted) {
          AppSnackbar.showError(context, SG.declineCount(penaltyCount));
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              s.fiveRejectsWarning,
              style: TextStyle(
                color: color.withValues(alpha: 0.5),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
