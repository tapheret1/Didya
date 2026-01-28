import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../../core/services/native_widget_service.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../user/data/user_repository.dart';
import '../../../friend/data/friend_repository.dart';
import '../../../streaks/data/streak_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/quick_stats_bar.dart';
import '../widgets/home_shared.dart';
import '../widgets/inbox_cards.dart';
import '../widgets/outbox_cards.dart';
import '../widgets/proof_tile.dart';

import '../../../../core/l10n/app_strings.dart';

/// Provider that handles auto-expire and auto-activate side effects.
/// This ensures Firestore writes only happen when stream data changes,
/// NOT on every widget rebuild.
final _autoExpireActivateProvider = Provider.family<void, String>((
  ref,
  userId,
) {
  final taskRepo = ref.read(taskRepositoryProvider);
  final processed = <String>{}; // guard against duplicate processing

  void processTasks(List<TaskModel> tasks) {
    final now = DateTime.now();
    for (final t in tasks) {
      if (processed.contains(t.id)) continue;
      // Auto-expire overdue pending/buzzed tasks
      if ((t.status == TaskStatus.pending || t.status == TaskStatus.buzzed) &&
          t.deadline != null &&
          t.deadline!.isBefore(now)) {
        processed.add(t.id);
        taskRepo.expireTask(t.id);
      }
      // Auto-activate scheduled tasks whose time has passed
      if (t.status == TaskStatus.scheduled &&
          t.scheduledAt != null &&
          t.scheduledAt!.isBefore(now)) {
        processed.add(t.id);
        taskRepo.activateScheduledTask(t.id);
      }
    }
  }

  ref.listen<AsyncValue<List<TaskModel>>>(
    inboxTasksProvider(userId),
    (_, next) => next.whenData(processTasks),
  );
  ref.listen<AsyncValue<List<TaskModel>>>(
    outboxTasksProvider(userId),
    (_, next) => next.whenData(processTasks),
  );
});

/// Home Screen — Premium dashboard (redesigned)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref);
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    // Trigger side-effect provider for auto-expire & auto-activate
    ref.watch(_autoExpireActivateProvider(userId));

    final inboxAsync = ref.watch(inboxTasksProvider(userId));
    final outboxAsync = ref.watch(outboxTasksProvider(userId));
    final userAsync = ref.watch(userRepositoryProvider).watchUser(userId);

    return inboxAsync.when(
      loading:
          () => Scaffold(
            backgroundColor: AppColors.background,
            body: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            bottomNavigationBar: const DidyaBottomNav(currentTab: NavTab.home),
          ),
      error:
          (e, _) => Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Text(
                'Error: $e',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            bottomNavigationBar: const DidyaBottomNav(currentTab: NavTab.home),
          ),
      data: (inboxTasks) {
        final outboxTasks = outboxAsync.valueOrNull ?? [];
        final now = DateTime.now();

        final pendingInbox =
            inboxTasks
                .where(
                  (t) =>
                      (t.status == TaskStatus.pending ||
                          t.status == TaskStatus.buzzed) &&
                      (t.deadline == null || t.deadline!.isAfter(now)),
                )
                .toList();
        final expiredInbox =
            inboxTasks.where((t) => t.status == TaskStatus.expired).toList();
        final proofedOutbox =
            outboxTasks
                .where((t) => t.status == TaskStatus.done && t.proof != null)
                .toList();
        final pendingOutbox =
            outboxTasks
                .where(
                  (t) =>
                      (t.status == TaskStatus.pending ||
                          t.status == TaskStatus.buzzed) &&
                      (t.deadline == null || t.deadline!.isAfter(now)),
                )
                .toList();
        final expiredOutbox =
            outboxTasks.where((t) => t.status == TaskStatus.expired).toList();
        final scheduledOutbox =
            outboxTasks.where((t) => t.status == TaskStatus.scheduled).toList();

        final hasAnyTasks =
            pendingInbox.isNotEmpty ||
            expiredInbox.isNotEmpty ||
            proofedOutbox.isNotEmpty ||
            pendingOutbox.isNotEmpty ||
            expiredOutbox.isNotEmpty ||
            scheduledOutbox.isNotEmpty;

        Future.microtask(() {
          // Filter out overdue tasks, keep only upcoming ones for widget
          final upcoming =
              pendingInbox
                  .where((t) => t.deadline == null || t.deadline!.isAfter(now))
                  .toList();
          // Sort by nearest deadline
          upcoming.sort((a, b) {
            if (a.deadline == null) return 1;
            if (b.deadline == null) return -1;
            return a.deadline!.compareTo(b.deadline!);
          });
          if (upcoming.isNotEmpty) {
            final t = upcoming.first;
            NativeWidgetService.setWidgetPayload(
              state: t.status == TaskStatus.buzzed ? 'urgent' : 'active',
              title: t.content,
              deadline:
                  (t.deadline ?? now.add(const Duration(hours: 1)))
                      .toIso8601String(),
              senderName: t.senderName,
              avatarUrl: t.senderAvatar,
              taskCount: upcoming.length,
            );
          } else {
            NativeWidgetService.clearWidgetPayload();
          }
        });

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                StreamBuilder(
                  stream: userAsync,
                  builder: (context, snapshot) {
                    final user = snapshot.data;
                    final streakAsync = ref.watch(streakDataProvider);
                    final streakDays =
                        streakAsync.whenOrNull(
                          data: (d) => d.currentStreak,
                        ) ??
                        0;
                    return HomeHeader(
                      userName: user?.displayName ?? s.you,
                      streak: streakDays,
                      avatarUrl: user?.avatarUrl,
                      onStreakTap: () => context.push('/streaks'),
                    );
                  },
                ),
                Expanded(
                  child:
                      hasAnyTasks
                          ? _buildContent(
                            context,
                            ref,
                            pendingInbox,
                            expiredInbox,
                            proofedOutbox,
                            pendingOutbox,
                            expiredOutbox,
                            scheduledOutbox,
                          )
                          : const EmptyState(),
                ),
              ],
            ),
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.gradientCoral],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: () => context.push('/select-recipient'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              label: Text(
                SG.remindSomeone,
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          bottomNavigationBar: const DidyaBottomNav(currentTab: NavTab.home),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<TaskModel> pendingInbox,
    List<TaskModel> expiredInbox,
    List<TaskModel> proofedOutbox,
    List<TaskModel> pendingOutbox,
    List<TaskModel> expiredOutbox,
    List<TaskModel> scheduledOutbox,
  ) {
    // Build friend avatar lookup map for outbox cards
    final userId = ref.watch(currentUserIdProvider);
    final friendsAsync =
        userId != null ? ref.watch(friendsListProvider(userId)) : null;
    final friendAvatarMap = <String, String?>{};
    if (friendsAsync != null) {
      friendsAsync.whenData((friends) {
        for (final f in friends) {
          friendAvatarMap[f.friendUid] = f.avatarUrl;
        }
      });
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuickStatsBar(
            inbox: pendingInbox.length,
            done: proofedOutbox.length,
            waiting: pendingOutbox.length,
          ),
          const SizedBox(height: 24),

          if (pendingInbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.todoSection,
              count: pendingInbox.length,
              color: AppColors.primary,
              trailing:
                  pendingInbox.length > 1
                      ? GestureDetector(
                        onTap: () => context.push('/task-cards'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              SG.viewAllLabel,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 11,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      )
                      : null,
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: HeroCard(task: pendingInbox.first)
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.06, end: 0, duration: 400.ms),
            ),
            if (pendingInbox.length > 1) ...[
              const SizedBox(height: 10),
              // Show max 2 compact cards
              ...pendingInbox
                  .skip(1)
                  .take(2)
                  .toList()
                  .asMap()
                  .entries
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: CompactCard(task: e.value)
                          .animate()
                          .fadeIn(
                            delay: (80 * (e.key + 1)).ms,
                            duration: 300.ms,
                          )
                          .slideX(begin: 0.04, end: 0, duration: 300.ms),
                    ),
                  ),
              // "View all" button when more than 3 total (1 hero + 2 compact)
              if (pendingInbox.length > 3)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.push('/task-cards');
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            SG.viewAllTasks(pendingInbox.length),
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 250.ms, duration: 300.ms),
                ),
            ],
            const SizedBox(height: 18),
          ],

          if (proofedOutbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.statusCompleted,
              count: proofedOutbox.length,
              color: const Color(0xFF2ECC71),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: proofedOutbox.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder:
                    (ctx, i) => ProofTile(
                          task: proofedOutbox[i],
                          friendAvatarMap: friendAvatarMap,
                        )
                        .animate()
                        .fadeIn(delay: (80 * i).ms, duration: 300.ms)
                        .slideX(begin: 0.08, end: 0, duration: 300.ms),
              ),
            ),
            const SizedBox(height: 18),
          ],

          if (pendingOutbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.statusWaitingFriends,
              count: pendingOutbox.length,
              color: const Color(0xFFFF9F43),
            ),
            const SizedBox(height: 14),
            ...pendingOutbox.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: OutboxCard(
                  task: e.value,
                  friendAvatarMap: friendAvatarMap,
                ).animate().fadeIn(delay: (80 * e.key).ms, duration: 300.ms),
              ),
            ),
            const SizedBox(height: 28),
          ],

          if (expiredOutbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.overdueAlreadySent,
              count: expiredOutbox.length,
              color: const Color(0xFFFF4757),
            ),
            const SizedBox(height: 14),
            ...expiredOutbox.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: ExpiredOutboxCard(
                  task: e.value,
                  friendAvatarMap: friendAvatarMap,
                ).animate().fadeIn(delay: (80 * e.key).ms, duration: 300.ms),
              ),
            ),
            const SizedBox(height: 28),
          ],

          if (expiredInbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.expired,
              count: expiredInbox.length,
              color: const Color(0xFFFF4757),
            ),
            const SizedBox(height: 14),
            ...expiredInbox.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: ExpiredInboxCard(
                  task: e.value,
                ).animate().fadeIn(delay: (80 * e.key).ms, duration: 300.ms),
              ),
            ),
            const SizedBox(height: 28),
          ],

          if (scheduledOutbox.isNotEmpty) ...[
            HomeSectionTitle(
              label: SG.scheduleTime,
              count: scheduledOutbox.length,
              color: AppColors.info,
              trailing: const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 14),
            ...scheduledOutbox.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: ScheduledCard(
                  task: e.value,
                  friendAvatarMap: friendAvatarMap,
                ).animate().fadeIn(delay: (80 * e.key).ms, duration: 300.ms),
              ),
            ),
            const SizedBox(height: 28),
          ],


        ],
      ),
    );
  }


}
