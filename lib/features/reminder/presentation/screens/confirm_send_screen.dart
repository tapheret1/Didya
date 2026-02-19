import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../user/data/user_repository.dart';
import '../../data/reminder_draft_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Confirm Send Screen - Reads draft data and creates task
/// Reference: design_by_googlestich/xác_nhận_gửi_nhắc_nhở
class ConfirmSendScreen extends ConsumerStatefulWidget {
  const ConfirmSendScreen({super.key});

  @override
  ConsumerState<ConfirmSendScreen> createState() => _ConfirmSendScreenState();
}

class _ConfirmSendScreenState extends ConsumerState<ConfirmSendScreen> {
  AppStrings get s => S(ref);
  bool _isSending = false;

  Future<void> _handleSend() async {
    final draft = ref.read(reminderDraftProvider);

    setState(() => _isSending = true);

    try {
      final taskRepo = ref.read(taskRepositoryProvider);
      final userId = ref.read(currentUserIdProvider);
      final userRepo = ref.read(userRepositoryProvider);
      final user = await userRepo.getUser(userId ?? '');

      // If scheduledAt is in the future, create with 'scheduled' status
      final isScheduled =
          !draft.sendNow &&
          draft.scheduledAt != null &&
          draft.scheduledAt!.isAfter(DateTime.now());

      await taskRepo.createTask(
        TaskModel(
          id: '',
          senderId: userId ?? '',
          senderName: user?.displayName ?? SG.you,
          senderAvatar: user?.avatarUrl,
          recipientId: draft.recipientId ?? '',
          recipientName: draft.recipientName ?? '',
          content: draft.content ?? '',
          status: isScheduled ? TaskStatus.scheduled : TaskStatus.pending,
          createdAt: DateTime.now(),
          scheduledAt: draft.sendNow ? null : draft.scheduledAt,
          deadline: draft.deadline,
          backgroundColor: draft.backgroundColor,
          recurringRule: draft.recurringRule,
        ),
      );

      // Reset draft
      ref.read(reminderDraftProvider.notifier).reset();

      if (mounted) {
        context.go(
          '/send-success',
          extra: {'recipientName': draft.recipientName ?? SG.friends},
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.sendError(e.toString()));
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(reminderDraftProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildProgressDots(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPreviewCard(draft),
                    const SizedBox(height: 16),
                    _buildRecurringToggle(draft),
                    const SizedBox(height: 24),
                    _buildNotice(draft),
                  ],
                ),
              ),
            ),
            _buildSendButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(
              child: Text(
                s.confirmAndSend,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildProgressDots() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          final isActive = index <= 3;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: index == 3 ? 24 : 8,
            height: 4,
            decoration: BoxDecoration(
              color: isActive ? Colors.red : Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPreviewCard(ReminderDraft draft) {
    // Parse background color
    Color bgColor;
    try {
      final hex = draft.backgroundColor.replaceFirst('#', '');
      final intColor = int.parse('FF$hex', radix: 16);
      bgColor = Color.fromARGB(
        (intColor >> 24) & 0xFF,
        (intColor >> 16) & 0xFF,
        (intColor >> 8) & 0xFF,
        intColor & 0xFF,
      );
    } catch (_) {
      bgColor = const Color(0xFFF9F506);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Note preview with background color
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '"${draft.content ?? ''}"',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.black87,
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          // Details
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.messageLabel,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '"${draft.content ?? ''}"',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white12),
                const SizedBox(height: 12),
                // Recipient
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.surfaceLight,
                      child: Text(
                        (draft.recipientName ?? 'U')[0].toUpperCase(),
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.sendTo,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          draft.recipientName ?? 'Unknown',
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Time cards
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeCard(
                        s.atTime,
                        draft.sendTimeDisplay,
                        Icons.schedule,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTimeCard(
                        s.deadlineLabel,
                        draft.deadlineDisplay,
                        Icons.timer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard(String label, String time, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.red, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            time,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ═══ Recurring Task toggle (Premium) ═══
  Widget _buildRecurringToggle(ReminderDraft draft) {
    final isPremium = ref.watch(isPremiumProvider);
    final hasRule = draft.recurringRule != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasRule ? AppColors.primary.withValues(alpha: 0.4) : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.repeat_rounded,
                color: hasRule ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                s.recurringToggle,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!isPremium) ...[
                SizedBox(width: 6),
                Icon(
                  Icons.workspace_premium,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
              Spacer(),
              Switch(
                value: hasRule,
                activeThumbColor: AppColors.primary,
                onChanged: (val) async {
                  if (val && !isPremium) {
                    await showPremiumGate(
                      context,
                      ref,
                      feature: SG.autoRepeatFeature,
                    );
                    return;
                  }
                  if (val) {
                    ref
                        .read(reminderDraftProvider.notifier)
                        .setRecurringRule('daily');
                  } else {
                    ref
                        .read(reminderDraftProvider.notifier)
                        .setRecurringRule(null);
                  }
                },
              ),
            ],
          ),
          if (hasRule) ...[
            SizedBox(height: 12),
            Row(
              children: [
                _recurringChip('daily', SG.daily, draft.recurringRule),
                SizedBox(width: 8),
                _recurringChip('weekly', SG.weekly, draft.recurringRule),
                SizedBox(width: 8),
                _recurringChip('monthly', SG.monthlyPlan, draft.recurringRule),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _recurringChip(String rule, String label, String? current) {
    final isSelected = current == rule;
    return GestureDetector(
      onTap:
          () => ref.read(reminderDraftProvider.notifier).setRecurringRule(rule),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNotice(ReminderDraft draft) {
    final noticeText =
        draft.sendNow
            ? SG.recipientWillReceiveNow(draft.recipientName ?? '')
            : SG.recipientWillReceiveAt(draft.recipientName ?? '', draft.sendTimeDisplay);
    return Text(
      noticeText,
      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSendButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isSending ? null : _handleSend,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.red.withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child:
              _isSending
                  ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s.sendNowBtn,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('🚀', style: TextStyle(fontSize: 18)),
                    ],
                  ),
        ),
      ),
    );
  }
}
