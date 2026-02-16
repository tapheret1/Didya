import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_repository.dart';
import '../../../task/data/task_model.dart';
import '../../../../core/l10n/app_strings.dart';

/// Premium Statistics Dashboard
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref);
    final userId = ref.watch(currentUserIdProvider);
    final taskRepo = ref.watch(taskRepositoryProvider);

    if (userId == null) {
      return Scaffold(
        backgroundColor: Color(0xFF0D0D1A),
        body: Center(
          child: Text(s.notSignedIn, style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      s.statsTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),

              // Stats powered by task streams
              StreamBuilder<List<TaskModel>>(
                stream: taskRepo.watchInboxTasks(userId),
                builder: (context, inboxSnap) {
                  return StreamBuilder<List<TaskModel>>(
                    stream: taskRepo.watchOutboxTasks(userId),
                    builder: (context, outboxSnap) {
                      if (!inboxSnap.hasData || !outboxSnap.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFFD700),
                          ),
                        );
                      }

                      final inbox = inboxSnap.data!;
                      final outbox = outboxSnap.data!;
                      final allTasks = [...inbox, ...outbox];
                      final doneTasks =
                          allTasks
                              .where((t) => t.status == TaskStatus.done)
                              .toList();
                      final pendingTasks =
                          allTasks
                              .where((t) => t.status == TaskStatus.pending)
                              .toList();

                      // Weekly stats
                      final now = DateTime.now();
                      final weekAgo = now.subtract(const Duration(days: 7));
                      final doneThisWeek =
                          doneTasks
                              .where((t) => t.createdAt.isAfter(weekAgo))
                              .length;

                      // Completion rate
                      final total = allTasks.length;
                      final rate =
                          total > 0 ? (doneTasks.length / total * 100) : 0.0;

                      // Most active friend (from inbox senders)
                      final senderCounts = <String, int>{};
                      final senderNames = <String, String>{};
                      for (final t in inbox) {
                        senderCounts[t.senderId] =
                            (senderCounts[t.senderId] ?? 0) + 1;
                        senderNames[t.senderId] = t.senderName;
                      }
                      String? topFriendName;
                      int topFriendCount = 0;
                      senderCounts.forEach((id, count) {
                        if (count > topFriendCount) {
                          topFriendCount = count;
                          topFriendName = senderNames[id];
                        }
                      });

                      // Average rating
                      final ratedTasks =
                          allTasks.where((t) => t.rating != null).toList();
                      final avgRating =
                          ratedTasks.isNotEmpty
                              ? ratedTasks
                                      .map((t) => t.rating!)
                                      .reduce((a, b) => a + b) /
                                  ratedTasks.length
                              : 0.0;

                      // Daily completion for chart (last 7 days)
                      final dailyCounts = List.generate(7, (i) {
                        final day = now.subtract(Duration(days: 6 - i));
                        final dayNorm = DateTime(day.year, day.month, day.day);
                        return doneTasks.where((t) {
                          final td = DateTime(
                            t.createdAt.year,
                            t.createdAt.month,
                            t.createdAt.day,
                          );
                          return td.isAtSameMomentAs(dayNorm);
                        }).length;
                      });
                      final maxDaily = dailyCounts
                          .reduce((a, b) => a > b ? a : b)
                          .clamp(1, 999);

                      return Column(
                        children: [
                          // Overview cards
                          Row(
                            children: [
                              _statCard(
                                Icons.bar_chart_rounded,
                                s.totalTasks,
                                '$total',
                                const [Color(0xFF7B2FF7), Color(0xFF2196F3)],
                              ),
                              const SizedBox(width: 12),
                              _statCard(
                                Icons.check_circle_rounded,
                                s.completedTasks,
                                '${doneTasks.length}',
                                const [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _statCard(
                                Icons.hourglass_bottom_rounded,
                                s.pendingTasks,
                                '${pendingTasks.length}',
                                const [Color(0xFFFF9800), Color(0xFFFF5722)],
                              ),
                              const SizedBox(width: 12),
                              _statCard(
                                Icons.local_fire_department_rounded,
                                s.thisWeek,
                                '$doneThisWeek',
                                const [Color(0xFFE91E63), Color(0xFFF44336)],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Completion rate
                          _buildSection(
                            s.completionRate,
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox(
                                        width: 120,
                                        height: 120,
                                        child: CircularProgressIndicator(
                                          value: rate / 100,
                                          strokeWidth: 10,
                                          backgroundColor: Colors.white10,
                                          valueColor:
                                              const AlwaysStoppedAnimation(
                                                Color(0xFFFFD700),
                                              ),
                                        ),
                                      ),
                                      Text(
                                        '${rate.toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          color: Color(0xFFFFD700),
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Weekly bar chart
                          _buildSection(
                            s.last7Days,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(7, (i) {
                                  final day = now.subtract(
                                    Duration(days: 6 - i),
                                  );
                                  final dayNames = [
                                    'T2',
                                    'T3',
                                    'T4',
                                    'T5',
                                    'T6',
                                    'T7',
                                    'CN',
                                  ];
                                  final label = dayNames[day.weekday - 1];
                                  final count = dailyCounts[i];
                                  final height = (count / maxDaily * 80).clamp(
                                    4.0,
                                    80.0,
                                  );

                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$count',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: 28,
                                        height: height,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            colors: [
                                              const Color(
                                                0xFFFFD700,
                                              ).withValues(alpha: 0.6),
                                              const Color(0xFFFF8C00),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        label,
                                        style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Top friend
                          if (topFriendName != null)
                            _buildSection(
                              s.topFriend,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundColor: const Color(
                                        0xFFFFD700,
                                      ).withValues(alpha: 0.2),
                                      child: Text(
                                        topFriendName![0],
                                        style: const TextStyle(
                                          color: Color(0xFFFFD700),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            topFriendName!,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            SG.topFriendStat(topFriendCount),
                                            style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.workspace_premium,
                                      color: Color(0xFFFFD700),
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Average rating
                          if (ratedTasks.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            _buildSection(
                              s.avgRating,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      avgRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: List.generate(5, (i) {
                                        return Icon(
                                          i < avgRating.round()
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: const Color(0xFFFFD700),
                                          size: 24,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 40),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    IconData icon,
    String label,
    String value,
    List<Color> gradient,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gradient[0].withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: gradient[0],
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
