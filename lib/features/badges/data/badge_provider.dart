import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';

import '../../task/data/task_model.dart';

import 'badge_model.dart';

/// Provider for earned badges — reads from Firestore
final earnedBadgesProvider = StreamProvider<List<EarnedBadge>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('badges')
      .orderBy('earnedAt', descending: true)
      .snapshots()
      .map(
        (snap) => snap.docs.map((d) => EarnedBadge.fromMap(d.data())).toList(),
      );
});

/// Combined provider: badge catalog + earned status
final badgeDisplayListProvider = Provider<List<BadgeDisplayItem>>((ref) {
  final earnedAsync = ref.watch(earnedBadgesProvider);
  final earned = earnedAsync.valueOrNull ?? [];
  final earnedIds = earned.map((e) => e.badgeId).toSet();

  return BadgeCatalog.all.map((def) {
    final earndBadge = earned.cast<EarnedBadge?>().firstWhere(
      (e) => e?.badgeId == def.id,
      orElse: () => null,
    );
    return BadgeDisplayItem(
      def: def,
      isUnlocked: earnedIds.contains(def.id),
      earnedAt: earndBadge?.earnedAt,
    );
  }).toList();
});

/// Display model for UI
class BadgeDisplayItem {
  final BadgeDef def;
  final bool isUnlocked;
  final DateTime? earnedAt;

  const BadgeDisplayItem({
    required this.def,
    required this.isUnlocked,
    this.earnedAt,
  });
}

/// Check and award badges based on current stats
/// Call this from home screen after data is loaded
Future<List<BadgeDef>> checkAndAwardBadges({
  required String userId,
  required int currentStreak,
  required int bestStreak,
  required List<TaskModel> inboxTasks,
  required List<TaskModel> outboxTasks,
}) async {
  final badgesCol = FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('badges');

  // Get already earned badges
  final existing = await badgesCol.get();
  final earnedIds = existing.docs.map((d) => d.id).toSet();

  // Calculate stats
  final streakToCheck = bestStreak > currentStreak ? bestStreak : currentStreak;
  final completedCount =
      inboxTasks.where((t) => t.status == TaskStatus.done).length;
  final sentCount = outboxTasks.length;
  final fiveStarCount =
      inboxTasks.where((t) => t.rating != null && t.rating! >= 5).length;

  final newlyEarned = <BadgeDef>[];

  for (final badge in BadgeCatalog.all) {
    if (earnedIds.contains(badge.id)) continue; // Already earned

    bool qualified = false;

    // Check streak condition
    if (badge.streakDaysRequired != null) {
      qualified = streakToCheck >= badge.streakDaysRequired!;
    }
    // Check tasks completed condition
    else if (badge.tasksCompletedRequired != null) {
      qualified = completedCount >= badge.tasksCompletedRequired!;
    }
    // Check tasks sent condition
    else if (badge.tasksSentRequired != null) {
      qualified = sentCount >= badge.tasksSentRequired!;
    }
    // Check 5-star ratings condition
    else if (badge.fiveStarRatingsRequired != null) {
      qualified = fiveStarCount >= badge.fiveStarRatingsRequired!;
    }

    if (qualified) {
      await badgesCol
          .doc(badge.id)
          .set(
            EarnedBadge(badgeId: badge.id, earnedAt: DateTime.now()).toMap(),
          );
      newlyEarned.add(badge);
      if (kDebugMode) debugPrint('🏅 Badge earned: ${badge.name}');
    }
  }

  return newlyEarned;
}
