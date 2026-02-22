import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/data/auth_repository.dart';
import '../../task/data/task_repository.dart';
import '../../task/data/task_model.dart';

/// Streak calculation logic based on completed tasks.
/// Counts consecutive days where at least 1 task was marked done.
class StreakData {
  final int currentStreak;
  final int bestStreak;
  final int totalCompleted;

  const StreakData({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalCompleted = 0,
  });
}

class StreakCalculator {
  /// Calculate streak from a list of tasks
  static StreakData calculate(List<TaskModel> tasks) {
    final completedTasks =
        tasks.where((t) => t.status == TaskStatus.done).toList();

    if (completedTasks.isEmpty) {
      return const StreakData();
    }

    // Extract unique completion dates (day-level)
    final Set<String> dateKeys = {};
    final List<DateTime> dates = [];
    for (final task in completedTasks) {
      final dt = task.createdAt;
      final key = '${dt.year}-${dt.month}-${dt.day}';
      if (!dateKeys.contains(key)) {
        dateKeys.add(key);
        dates.add(DateTime(dt.year, dt.month, dt.day));
      }
    }
    dates.sort((a, b) => b.compareTo(a)); // newest first

    // Calculate current streak
    int currentStreak = 0;
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);

    for (int i = 0; i < dates.length; i++) {
      final expected = todayNorm.subtract(Duration(days: i));
      if (dates[i].isAtSameMomentAs(expected)) {
        currentStreak++;
      } else if (i == 0 &&
          dates[i].isAtSameMomentAs(
            todayNorm.subtract(const Duration(days: 1)),
          )) {
        // Allow yesterday as start if today hasn't been completed yet
        currentStreak = 1;
        for (int j = 1; j < dates.length; j++) {
          final exp = todayNorm.subtract(Duration(days: j + 1));
          if (dates[j].isAtSameMomentAs(exp)) {
            currentStreak++;
          } else {
            break;
          }
        }
        break;
      } else {
        break;
      }
    }

    // Calculate best streak
    int bestStreak = 0;
    int running = 1;
    final sortedAsc = List<DateTime>.from(dates)..sort();
    for (int i = 1; i < sortedAsc.length; i++) {
      final diff = sortedAsc[i].difference(sortedAsc[i - 1]).inDays;
      if (diff == 1) {
        running++;
      } else {
        if (running > bestStreak) bestStreak = running;
        running = 1;
      }
    }
    if (running > bestStreak) bestStreak = running;

    return StreakData(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalCompleted: completedTasks.length,
    );
  }
}

/// Provider that streams streak data from inbox tasks
final streakDataProvider = StreamProvider<StreakData>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return Stream.value(const StreakData());
  }
  final taskRepo = ref.watch(taskRepositoryProvider);
  return taskRepo.watchInboxTasks(userId).map((tasks) {
    return StreakCalculator.calculate(tasks);
  });
});

/// Streak penalty notifier — tracks rejected/expired task count.
/// Every 5 penalties deducts 1 day from the current streak.
class StreakPenaltyNotifier extends StateNotifier<int> {
  StreakPenaltyNotifier() : super(0);

  /// Call when user rejects a task or a task expires
  void applyPenalty() {
    state = state + 1;
  }

  /// Reset penalties (e.g. on new day)
  void reset() {
    state = 0;
  }
}

final streakPenaltyCountProvider =
    StateNotifierProvider<StreakPenaltyNotifier, int>(
      (ref) => StreakPenaltyNotifier(),
    );

/// Adjusted streak that accounts for rejection/expiry penalties.
/// Every 5 penalties reduces current streak by 1 (floor 0).
final adjustedStreakDataProvider = Provider<AsyncValue<StreakData>>((ref) {
  final streakAsync = ref.watch(streakDataProvider);
  final penaltyCount = ref.watch(streakPenaltyCountProvider);

  return streakAsync.whenData((data) {
    final penaltyDays = penaltyCount ~/ 5; // 5 penalties = -1 streak day
    final adjusted = (data.currentStreak - penaltyDays).clamp(
      0,
      data.currentStreak,
    );
    return StreakData(
      currentStreak: adjusted,
      bestStreak: data.bestStreak,
      totalCompleted: data.totalCompleted,
    );
  });
});

// ═══ Streak Freeze / Booster (Premium) ═══

const _freezeKey = 'streak_last_freeze_date';

/// Check if streak freeze is available (1x per 7 days)
final streakFreezeAvailableProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final lastFreeze = prefs.getString(_freezeKey);
  if (lastFreeze == null) return true;
  final lastDate = DateTime.parse(lastFreeze);
  return DateTime.now().difference(lastDate).inDays >= 7;
});

/// Use streak freeze — mark as used for 7 days
Future<bool> useStreakFreeze() async {
  final prefs = await SharedPreferences.getInstance();
  final lastFreeze = prefs.getString(_freezeKey);
  if (lastFreeze != null) {
    final lastDate = DateTime.parse(lastFreeze);
    if (DateTime.now().difference(lastDate).inDays < 7) return false;
  }
  await prefs.setString(_freezeKey, DateTime.now().toIso8601String());
  return true;
}

/// Days until freeze is available again
final streakFreezeCooldownProvider = FutureProvider<int>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final lastFreeze = prefs.getString(_freezeKey);
  if (lastFreeze == null) return 0;
  final lastDate = DateTime.parse(lastFreeze);
  final daysSince = DateTime.now().difference(lastDate).inDays;
  return (7 - daysSince).clamp(0, 7);
});
