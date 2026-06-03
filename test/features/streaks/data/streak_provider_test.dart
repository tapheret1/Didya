import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/streaks/data/streak_provider.dart';

void main() {
  group('StreakData', () {
    test('default constructor values', () {
      const data = StreakData();
      expect(data.currentStreak, 0);
      expect(data.bestStreak, 0);
      expect(data.totalCompleted, 0);
    });

    test('constructor with values', () {
      const data = StreakData(
        currentStreak: 7,
        bestStreak: 14,
        totalCompleted: 50,
      );
      expect(data.currentStreak, 7);
      expect(data.bestStreak, 14);
      expect(data.totalCompleted, 50);
    });
  });

  group('StreakPenaltyNotifier', () {
    late StreakPenaltyNotifier notifier;

    setUp(() {
      notifier = StreakPenaltyNotifier();
    });

    test('initial state is 0', () {
      expect(notifier.state, 0);
    });

    test('applyPenalty increments by 1', () {
      notifier.applyPenalty();
      expect(notifier.state, 1);
      notifier.applyPenalty();
      expect(notifier.state, 2);
    });

    test('reset sets state to 0', () {
      notifier.applyPenalty();
      notifier.applyPenalty();
      notifier.applyPenalty();
      notifier.reset();
      expect(notifier.state, 0);
    });

    test('5 penalties should equal 1 streak day reduction', () {
      for (int i = 0; i < 5; i++) {
        notifier.applyPenalty();
      }
      // The adjusted streak formula: penaltyCount ~/ 5
      final penaltyDays = notifier.state ~/ 5;
      expect(penaltyDays, 1);
    });

    test('9 penalties should equal 1 streak day reduction', () {
      for (int i = 0; i < 9; i++) {
        notifier.applyPenalty();
      }
      final penaltyDays = notifier.state ~/ 5;
      expect(penaltyDays, 1);
    });

    test('10 penalties should equal 2 streak day reductions', () {
      for (int i = 0; i < 10; i++) {
        notifier.applyPenalty();
      }
      final penaltyDays = notifier.state ~/ 5;
      expect(penaltyDays, 2);
    });
  });
}
