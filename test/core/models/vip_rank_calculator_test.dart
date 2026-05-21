import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/models/vip_rank.dart';

void main() {
  group('VipRankCalculator.calculate', () {
    test('streak 0 / rating 0 => tanBinh (lowest)', () {
      final rank = VipRankCalculator.calculate(streak: 0, avgRating: 0);
      expect(rank.tier, VipTier.tanBinh);
      expect(rank.tierIndex, 1);
    });

    test('streak 3 / rating 0 => dong', () {
      final rank = VipRankCalculator.calculate(streak: 3, avgRating: 0);
      expect(rank.tier, VipTier.dong);
      expect(rank.tierIndex, 2);
    });

    test('streak 7 / rating 2.0 => bac', () {
      final rank = VipRankCalculator.calculate(streak: 7, avgRating: 2.0);
      expect(rank.tier, VipTier.bac);
      expect(rank.tierIndex, 3);
    });

    test('streak 14 / rating 2.5 => vang', () {
      final rank = VipRankCalculator.calculate(streak: 14, avgRating: 2.5);
      expect(rank.tier, VipTier.vang);
      expect(rank.tierIndex, 4);
    });

    test('streak 21 / rating 3.0 => bachKim', () {
      final rank = VipRankCalculator.calculate(streak: 21, avgRating: 3.0);
      expect(rank.tier, VipTier.bachKim);
      expect(rank.tierIndex, 5);
    });

    test('streak 30 / rating 3.5 => kimCuong', () {
      final rank = VipRankCalculator.calculate(streak: 30, avgRating: 3.5);
      expect(rank.tier, VipTier.kimCuong);
      expect(rank.tierIndex, 6);
    });

    test('streak 45 / rating 4.0 => caoThu', () {
      final rank = VipRankCalculator.calculate(streak: 45, avgRating: 4.0);
      expect(rank.tier, VipTier.caoThu);
      expect(rank.tierIndex, 7);
    });

    test('streak 60 / rating 4.0 => daiCaoThu', () {
      final rank = VipRankCalculator.calculate(streak: 60, avgRating: 4.0);
      expect(rank.tier, VipTier.daiCaoThu);
      expect(rank.tierIndex, 8);
    });

    test('streak 90 / rating 4.5 => huyenThoai', () {
      final rank = VipRankCalculator.calculate(streak: 90, avgRating: 4.5);
      expect(rank.tier, VipTier.huyenThoai);
      expect(rank.tierIndex, 9);
    });

    test('streak 120 / rating 4.8 => thanThoai (highest)', () {
      final rank = VipRankCalculator.calculate(streak: 120, avgRating: 4.8);
      expect(rank.tier, VipTier.thanThoai);
      expect(rank.tierIndex, 10);
    });

    test('high streak but low rating stays at lower tier', () {
      // streak 120 but 0 rating => dong (only streak condition met)
      final rank = VipRankCalculator.calculate(streak: 120, avgRating: 0);
      expect(rank.tier, VipTier.dong);
    });

    test('high rating but low streak stays at lower tier', () {
      // streak 2 but rating 5.0 => tanBinh (need streak >= 3 for dong)
      final rank = VipRankCalculator.calculate(streak: 2, avgRating: 5.0);
      expect(rank.tier, VipTier.tanBinh);
    });

    test('exactly at boundary qualifies for tier', () {
      final rank = VipRankCalculator.calculate(streak: 7, avgRating: 2.0);
      expect(rank.tier, VipTier.bac);
    });

    test('just below boundary stays at lower tier', () {
      final rank = VipRankCalculator.calculate(streak: 6, avgRating: 2.0);
      expect(rank.tier, VipTier.dong);
    });
  });

  group('VipRankCalculator.getInfo', () {
    test('returns correct info for each tier', () {
      for (final tier in VipTier.values) {
        final info = VipRankCalculator.getInfo(tier);
        expect(info.tier, tier);
      }
    });

    test('tanBinh has tierIndex 1', () {
      final info = VipRankCalculator.getInfo(VipTier.tanBinh);
      expect(info.tierIndex, 1);
      expect(info.requiredStreak, 0);
      expect(info.requiredRating, 0);
    });

    test('thanThoai has tierIndex 10', () {
      final info = VipRankCalculator.getInfo(VipTier.thanThoai);
      expect(info.tierIndex, 10);
      expect(info.requiredStreak, 120);
      expect(info.requiredRating, 4.8);
    });
  });

  group('VipRankCalculator.allRanks', () {
    test('returns 10 ranks', () {
      expect(VipRankCalculator.allRanks.length, 10);
    });

    test('is ordered from lowest to highest tierIndex', () {
      final ranks = VipRankCalculator.allRanks;
      for (int i = 0; i < ranks.length - 1; i++) {
        expect(
          ranks[i].tierIndex,
          lessThan(ranks[i + 1].tierIndex),
          reason:
              '${ranks[i].tier} (${ranks[i].tierIndex}) should be < ${ranks[i + 1].tier} (${ranks[i + 1].tierIndex})',
        );
      }
    });
  });

  group('VipRankCalculator.getNextRank', () {
    test('tanBinh -> dong', () {
      final current = VipRankCalculator.getInfo(VipTier.tanBinh);
      final next = VipRankCalculator.getNextRank(current);
      expect(next, isNotNull);
      expect(next!.tier, VipTier.dong);
    });

    test('huyenThoai -> thanThoai', () {
      final current = VipRankCalculator.getInfo(VipTier.huyenThoai);
      final next = VipRankCalculator.getNextRank(current);
      expect(next, isNotNull);
      expect(next!.tier, VipTier.thanThoai);
    });

    test('thanThoai -> null (already max)', () {
      final current = VipRankCalculator.getInfo(VipTier.thanThoai);
      final next = VipRankCalculator.getNextRank(current);
      expect(next, isNull);
    });
  });

  group('VipRankCalculator.progressToNextRank', () {
    test('already max rank returns 1.0', () {
      final current = VipRankCalculator.getInfo(VipTier.thanThoai);
      final progress = VipRankCalculator.progressToNextRank(
        streak: 200,
        avgRating: 5.0,
        current: current,
      );
      expect(progress, 1.0);
    });

    test('zero progress at start of tier', () {
      final current = VipRankCalculator.getInfo(VipTier.tanBinh);
      // tanBinh: streak 0, next dong: streak 3
      final progress = VipRankCalculator.progressToNextRank(
        streak: 0,
        avgRating: 0,
        current: current,
      );
      expect(progress, 0.0);
    });

    test('halfway progress', () {
      final current = VipRankCalculator.getInfo(VipTier.dong);
      // dong: streak 3, rating 0. next bac: streak 7, rating 2.0
      // streak progress: (5-3)/(7-3) = 0.5
      // rating progress: (1.0-0)/(2.0-0) = 0.5
      final progress = VipRankCalculator.progressToNextRank(
        streak: 5,
        avgRating: 1.0,
        current: current,
      );
      expect(progress, 0.5);
    });

    test('progress is clamped below 1.0 until both conditions met', () {
      final current = VipRankCalculator.getInfo(VipTier.dong);
      // dong: streak 3, rating 0. next bac: streak 7, rating 2.0
      // streak: (10-3)/(7-3) = clamped to 1.0
      // rating: (0-0)/(2.0-0) = 0.0
      // min(1.0, 0.0) = 0.0
      final progress = VipRankCalculator.progressToNextRank(
        streak: 10,
        avgRating: 0,
        current: current,
      );
      expect(progress, 0.0);
    });

    test('progress uses minimum of streak and rating progress', () {
      final current = VipRankCalculator.getInfo(VipTier.dong);
      // dong: streak 3, rating 0. next bac: streak 7, rating 2.0
      // streak: (7-3)/(7-3) = 1.0
      // rating: (1.0-0)/(2.0-0) = 0.5
      // min(1.0, 0.5) = 0.5
      final progress = VipRankCalculator.progressToNextRank(
        streak: 7,
        avgRating: 1.0,
        current: current,
      );
      expect(progress, 0.5);
    });
  });

  group('VipTier enum', () {
    test('has exactly 10 values', () {
      expect(VipTier.values.length, 10);
    });
  });
}
