import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../friend/data/friend_repository.dart';
import '../../../../core/l10n/app_strings.dart';

// ═══════════════════════════════════════════════════════════════
// Notification Types
// ═══════════════════════════════════════════════════════════════

enum NotifType {
  taskReceived, // inbox: pending task
  buzzed, // inbox: buzzed
  completed, // outbox: recipient completed your task
  reacted, // outbox: recipient reacted to proof
  reviewed, // outbox: recipient rated/reviewed
  rejected, // outbox: recipient rejected
  expired, // both: task expired
}

class _NotifItem {
  final NotifType type;
  final TaskModel task;
  final bool isOutbox; // true = I sent this task
  final DateTime timestamp;

  _NotifItem({
    required this.type,
    required this.task,
    required this.isOutbox,
    required this.timestamp,
  });
}

// ═══════════════════════════════════════════════════════════════
// Notifications Inbox Screen — Redesigned with unified feed
// ═══════════════════════════════════════════════════════════════

class NotificationsInboxScreen extends ConsumerWidget {
  const NotificationsInboxScreen({super.key});

  static const _avatarGradients = [
    [Color(0xFFFF6B9D), Color(0xFFC44569)],
    [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    [Color(0xFF00B894), Color(0xFF55EFC4)],
    [Color(0xFFFF7675), Color(0xFFD63031)],
    [Color(0xFF0984E3), Color(0xFF74B9FF)],
    [Color(0xFFFD79A8), Color(0xFFE84393)],
    [Color(0xFFE17055), Color(0xFFFAB1A0)],
    [Color(0xFF00CEC9), Color(0xFF81ECEC)],
  ];

  static List<Color> _gradFor(String name) {
    return _avatarGradients[name.hashCode.abs() % _avatarGradients.length];
  }

  /// Look up friend avatar from the friends list provider
  static String? _lookupFriendAvatar(String friendUid, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider) ?? '';
    final friendsAsync = ref.watch(friendsListProvider(userId));
    if (!friendsAsync.hasValue) return null;
    try {
      final friend = friendsAsync.value!.firstWhere(
        (f) => f.friendUid == friendUid,
      );
      return friend.avatarUrl;
    } catch (_) {
      return null;
    }
  }

  // ── Build unified notification list from inbox + outbox ──
  List<_NotifItem> _buildNotifItems(
    List<TaskModel> inbox,
    List<TaskModel> outbox,
  ) {
    final items = <_NotifItem>[];

    // Inbox items
    for (final t in inbox) {
      NotifType type;
      switch (t.status) {
        case TaskStatus.buzzed:
          type = NotifType.buzzed;
          break;
        case TaskStatus.expired:
          type = NotifType.expired;
          break;
        case TaskStatus.rejected:
          type = NotifType.rejected;
          break;
        default:
          type = NotifType.taskReceived;
      }
      items.add(
        _NotifItem(
          type: type,
          task: t,
          isOutbox: false,
          timestamp: t.buzzedAt ?? t.createdAt,
        ),
      );
    }

    // Outbox items — only tasks with interesting events
    for (final t in outbox) {
      // Task completed by recipient
      if (t.status == TaskStatus.done && t.proof != null) {
        items.add(
          _NotifItem(
            type: NotifType.completed,
            task: t,
            isOutbox: true,
            timestamp: t.proof!.capturedAt,
          ),
        );
      }
      // Reaction received
      if (t.reaction != null && t.reaction!.isNotEmpty) {
        items.add(
          _NotifItem(
            type: NotifType.reacted,
            task: t,
            isOutbox: true,
            timestamp: t.proof?.capturedAt ?? t.createdAt,
          ),
        );
      }
      // Rating/review received
      if (t.rating != null) {
        items.add(
          _NotifItem(
            type: NotifType.reviewed,
            task: t,
            isOutbox: true,
            timestamp: t.proof?.capturedAt ?? t.createdAt,
          ),
        );
      }
      // Task rejected
      if (t.status == TaskStatus.rejected) {
        items.add(
          _NotifItem(
            type: NotifType.rejected,
            task: t,
            isOutbox: true,
            timestamp: t.createdAt,
          ),
        );
      }
      // Task expired
      if (t.status == TaskStatus.expired) {
        items.add(
          _NotifItem(
            type: NotifType.expired,
            task: t,
            isOutbox: true,
            timestamp: t.deadline ?? t.createdAt,
          ),
        );
      }
    }

    // Sort by timestamp, newest first
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref);
    final userId = ref.watch(currentUserIdProvider) ?? '';
    final inboxAsync = ref.watch(inboxTasksProvider(userId));
    final outboxAsync = ref.watch(outboxTasksProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: inboxAsync.when(
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                error: (e, _) => _buildErrorState(),
                data: (inboxTasks) {
                  final outboxTasks = outboxAsync.valueOrNull ?? [];
                  final items = _buildNotifItems(inboxTasks, outboxTasks);

                  if (items.isEmpty) return _buildEmptyState();

                  final today = DateTime.now();
                  final todayStart = DateTime(
                    today.year,
                    today.month,
                    today.day,
                  );
                  final newItems =
                      items
                          .where((n) => n.timestamp.isAfter(todayStart))
                          .toList();
                  final olderItems =
                      items
                          .where((n) => !n.timestamp.isAfter(todayStart))
                          .toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      if (newItems.isNotEmpty) ...[
                        _buildSectionLabel(s.todaySection, newItems.length),
                        const SizedBox(height: 10),
                        ...newItems.asMap().entries.map(
                          (e) =>
                              _buildNotifCard(context, e.value, ref, e.key),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (olderItems.isNotEmpty) ...[
                        _buildSectionLabel(
                          s.earlierSection,
                          olderItems.length,
                        ),
                        const SizedBox(height: 10),
                        ...olderItems.asMap().entries.map(
                          (e) => _buildNotifCard(
                            context,
                            e.value,
                            ref,
                            e.key + newItems.length,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const DidyaBottomNav(currentTab: NavTab.notifications),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Header
  // ═══════════════════════════════════════════════════════════════

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.gradientCoral],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            SG.notifications,
            style: AppTypography.headlineSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Section label
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSectionLabel(String title, int count) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Notification type config
  // ═══════════════════════════════════════════════════════════════

  _NotifTypeConfig _configFor(NotifType type) {
    switch (type) {
      case NotifType.taskReceived:
        return _NotifTypeConfig(
          icon: Icons.touch_app_rounded,
          color: AppColors.primary,
          label: 'Tap',
        );
      case NotifType.buzzed:
        return _NotifTypeConfig(
          icon: Icons.notifications_active_rounded,
          color: AppColors.urgent,
          label: 'Buzz',
        );
      case NotifType.completed:
        return _NotifTypeConfig(
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF2ECC71),
          label: 'Done',
        );
      case NotifType.reacted:
        return _NotifTypeConfig(
          icon: Icons.favorite_rounded,
          color: const Color(0xFFE84393),
          label: 'Reacted',
        );
      case NotifType.reviewed:
        return _NotifTypeConfig(
          icon: Icons.star_rounded,
          color: const Color(0xFFF39C12),
          label: 'Reviewed',
        );
      case NotifType.rejected:
        return _NotifTypeConfig(
          icon: Icons.cancel_rounded,
          color: const Color(0xFFE74C3C),
          label: 'Rejected',
        );
      case NotifType.expired:
        return _NotifTypeConfig(
          icon: Icons.timer_off_rounded,
          color: const Color(0xFF636E72),
          label: 'Expired',
        );
    }
  }

  String _descriptionFor(_NotifItem item, AppStrings s) {
    switch (item.type) {
      case NotifType.taskReceived:
        return s.notifSentYouTask;
      case NotifType.buzzed:
        return s.notifBuzzedYou;
      case NotifType.completed:
        return s.notifCompletedTask;
      case NotifType.reacted:
        return s.notifReacted(item.task.reaction ?? '❤️');
      case NotifType.reviewed:
        if (item.task.rating != null) {
          return s.notifRated(item.task.rating!);
        }
        return s.notifReviewed;
      case NotifType.rejected:
        return s.notifRejectedTask;
      case NotifType.expired:
        return s.notifTaskExpired;
    }
  }

  Widget _buildNotifCard(
    BuildContext context,
    _NotifItem item,
    WidgetRef ref,
    int index,
  ) {
    final s = S(ref);
    final config = _configFor(item.type);
    final task = item.task;
    final description = _descriptionFor(item, s);
    final timeAgo = _timeAgo(item.timestamp);
    final personName = item.isOutbox ? task.recipientName : task.senderName;
    final personAvatar =
        item.isOutbox
            ? _lookupFriendAvatar(task.recipientId, ref)
            : _lookupFriendAvatar(task.senderId, ref) ?? task.senderAvatar;
    final grad = _gradFor(personName);

    return GestureDetector(
          onTap: () => _onTapNotif(context, item),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF252640),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: item.type == NotifType.buzzed
                    ? config.color.withValues(alpha: 0.20)
                    : Colors.white.withValues(alpha: 0.04),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Left color accent stripe
                  Container(
                    width: 3.5,
                    decoration: BoxDecoration(
                      color: config.color,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                      child: Row(
                        children: [
                          // Avatar
                          _buildIconAvatar(
                            config,
                            personName,
                            grad,
                            item.type == NotifType.buzzed,
                            avatarUrl: personAvatar,
                          ),
                          const SizedBox(width: 12),
                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: RichText(
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: personName,
                                              style: AppTypography.bodyMedium.copyWith(
                                                color: Colors.white.withValues(alpha: 0.9),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' $description',
                                              style: AppTypography.bodyMedium.copyWith(
                                                color: Colors.white.withValues(alpha: 0.50),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      timeAgo,
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.textTertiary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  task.content,
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.65),
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Chevron for actionable
                          if (_isActionable(item)) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white.withValues(alpha: 0.25),
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 40), duration: 280.ms)
        .slideX(begin: 0.04, end: 0);
  }


  // ═══════════════════════════════════════════════════════════════
  // Icon + Avatar composite
  // ═══════════════════════════════════════════════════════════════

  Widget _buildIconAvatar(
    _NotifTypeConfig config,
    String name,
    List<Color> grad,
    bool isBuzzed, {
    String? avatarUrl,
  }) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main type icon circle — gradient with glow
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment.topLeft,
                radius: 1.2,
                colors: [
                  config.color.withValues(alpha: 0.25),
                  config.color.withValues(alpha: 0.08),
                ],
              ),
              border: Border.all(
                color: config.color.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: config.color.withValues(alpha: 0.2),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Icon(config.icon, color: config.color, size: 22),
          ),
          // Avatar overlay (bottom-right) — with white ring
          Positioned(
            bottom: -2,
            right: -4,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: ClipOval(
                child:
                    avatarUrl != null && avatarUrl.isNotEmpty
                        ? CachedNetworkImage(
                          imageUrl: avatarUrl,
                          width: 19,
                          height: 19,
                          fit: BoxFit.cover,
                          errorWidget:
                              (_, __, ___) => _miniGradientCircle(grad, name),
                        )
                        : _miniGradientCircle(grad, name),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniGradientCircle(List<Color> grad, String name) {
    return Container(
      width: 19,
      height: 19,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: grad,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }



  // ═══════════════════════════════════════════════════════════════
  // Navigation
  // ═══════════════════════════════════════════════════════════════

  bool _isActionable(_NotifItem item) {
    switch (item.type) {
      case NotifType.taskReceived:
      case NotifType.buzzed:
      case NotifType.completed:
      case NotifType.reacted:
      case NotifType.reviewed:
        return true;
      case NotifType.rejected:
      case NotifType.expired:
        return false;
    }
  }

  void _onTapNotif(BuildContext context, _NotifItem item) {
    final task = item.task;

    switch (item.type) {
      case NotifType.buzzed:
        HapticFeedback.mediumImpact();
        context.push(
          '/buzz',
          extra: {
            'senderName': task.senderName,
            'taskContent': task.content,
            'task': task,
          },
        );
        break;

      case NotifType.taskReceived:
        if (task.status != TaskStatus.done) {
          context.push(
            '/camera-proof',
            extra: {
              'task': task,
              'taskTitle': task.content,
              'senderName': task.senderName,
            },
          );
        }
        break;

      case NotifType.completed:
      case NotifType.reacted:
      case NotifType.reviewed:
        // View proof
        if (task.proof != null) {
          context.push(
            '/view-proof',
            extra: {
              'proofPhotoUrl': task.proof!.photoUrl,
              'taskContent': task.content,
              'recipientName': task.recipientName,
              'recipientAvatar': null,
              'taskId': task.id,
              'isVideoProof': task.isVideoProof,
              'completedAt': task.proof!.capturedAt,
            },
          );
        }
        break;

      case NotifType.rejected:
      case NotifType.expired:
        // No action needed
        break;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Empty / Error states
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 40,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            SG.quietHere,
            style: AppTypography.bodyLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.6),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            SG.checkConnection,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            SG.cannotLoadNotifs,
            style: AppTypography.bodyLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Helpers
  // ═══════════════════════════════════════════════════════════════

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}

// ═══════════════════════════════════════════════════════════════
// Data class for type config
// ═══════════════════════════════════════════════════════════════

class _NotifTypeConfig {
  final IconData icon;
  final Color color;
  final String label;

  const _NotifTypeConfig({
    required this.icon,
    required this.color,
    required this.label,
  });
}
