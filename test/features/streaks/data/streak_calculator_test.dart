import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/task/data/task_model.dart';
import 'package:didya/features/streaks/data/streak_provider.dart';

/// Helper to create a TaskModel with given status and createdAt date.
TaskModel _task({
  required TaskStatus status,
  required DateTime createdAt,
  String id = '',
}) {
  return TaskModel(
    id: id.isEmpty ? createdAt.toIso8601String() : id,
    senderId: 'sender',
    senderName: 'Sender',
    recipientId: 'recipient',
    recipientName: 'Recipient',
    content: 'Test',
    createdAt: createdAt,
    status: status,
  );
}

void main() {
  group('StreakCalculator', () {
    test('returns zero streak for empty task list', () {
      final result = StreakCalculator.calculate([]);
      expect(result.currentStreak, 0);
      expect(result.bestStreak, 0);
      expect(result.totalCompleted, 0);
    });

    test('returns zero streak when no tasks are done', () {
      final tasks = [
        _task(status: TaskStatus.pending, createdAt: DateTime.now()),
        _task(status: TaskStatus.expired, createdAt: DateTime.now()),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 0);
      expect(result.bestStreak, 0);
      expect(result.totalCompleted, 0);
    });

    test('counts totalCompleted correctly', () {
      final today = DateTime.now();
      final tasks = [
        _task(status: TaskStatus.done, createdAt: today),
        _task(status: TaskStatus.done, createdAt: today),
        _task(status: TaskStatus.pending, createdAt: today),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.totalCompleted, 2);
    });

    test('single completed task today gives streak of 1', () {
      final today = DateTime.now();
      final tasks = [_task(status: TaskStatus.done, createdAt: today)];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 1);
      expect(result.bestStreak, 1);
    });

    test('3 consecutive days gives streak of 3', () {
      final today = DateTime.now();
      final tasks = [
        _task(status: TaskStatus.done, createdAt: today),
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 1)),
        ),
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 2)),
        ),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 3);
      expect(result.bestStreak, 3);
    });

    test('gap in streak breaks the count', () {
      final today = DateTime.now();
      final tasks = [
        _task(status: TaskStatus.done, createdAt: today),
        // Day 1 skipped
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 2)),
        ),
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 3)),
        ),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 1);
      expect(result.bestStreak, 2); // the 2-day block (days 2-3)
    });

    test('yesterday start is allowed when today has no completions', () {
      final today = DateTime.now();
      final tasks = [
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 1)),
        ),
        _task(
          status: TaskStatus.done,
          createdAt: today.subtract(const Duration(days: 2)),
        ),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 2);
    });

    test('multiple tasks on the same day count as one day', () {
      final today = DateTime.now();
      final tasks = [
        _task(status: TaskStatus.done, createdAt: today, id: 'a'),
        _task(status: TaskStatus.done, createdAt: today, id: 'b'),
        _task(status: TaskStatus.done, createdAt: today, id: 'c'),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.currentStreak, 1);
      expect(result.totalCompleted, 3);
    });

    test(
      'best streak is larger than current when historical streak was longer',
      () {
        final today = DateTime.now();
        final tasks = [
          // Current streak: today only (1 day)
          _task(status: TaskStatus.done, createdAt: today),
          // Gap: yesterday missing
          // Old streak: 3 days in a row
          _task(
            status: TaskStatus.done,
            createdAt: today.subtract(const Duration(days: 10)),
          ),
          _task(
            status: TaskStatus.done,
            createdAt: today.subtract(const Duration(days: 11)),
          ),
          _task(
            status: TaskStatus.done,
            createdAt: today.subtract(const Duration(days: 12)),
          ),
        ];
        final result = StreakCalculator.calculate(tasks);
        expect(result.currentStreak, 1);
        expect(result.bestStreak, 3);
      },
    );

    test('only done tasks are counted, not pending/buzzed', () {
      final today = DateTime.now();
      final tasks = [
        _task(status: TaskStatus.done, createdAt: today),
        _task(status: TaskStatus.pending, createdAt: today),
        _task(status: TaskStatus.buzzed, createdAt: today),
        _task(status: TaskStatus.rejected, createdAt: today),
      ];
      final result = StreakCalculator.calculate(tasks);
      expect(result.totalCompleted, 1);
    });
  });

  group('StreakPenaltyNotifier', () {
    test('starts at 0', () {
      final notifier = StreakPenaltyNotifier();
      expect(notifier.state, 0);
    });

    test('applyPenalty increments state', () {
      final notifier = StreakPenaltyNotifier();
      notifier.applyPenalty();
      expect(notifier.state, 1);
      notifier.applyPenalty();
      expect(notifier.state, 2);
    });

    test('reset sets state to 0', () {
      final notifier = StreakPenaltyNotifier();
      notifier.applyPenalty();
      notifier.applyPenalty();
      notifier.reset();
      expect(notifier.state, 0);
    });
  });
}
