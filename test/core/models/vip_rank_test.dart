import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/models/vip_rank.dart';

void main() {
  group('VipRankCalculator.calculate', () {
    test('returns Tan Binh for 0 streak, 0 rating', () {
      final rank = VipRankCalculator.calculate(streak: 0, avgRating: 0);
      expect(rank.tier, VipTier.tanBinh);
      expect(rank.tierIndex, 1);
    });

    test('returns Dong for 3 streak, 0 rating', () {
      final rank = VipRankCalculator.calculate(streak: 3, avgRating: 0);
      expect(rank.tier, VipTier.dong);
      expect(rank.tierIndex, 2);
    });

    test('returns Bac for 7 streak, 2.0 rating', () {
      final rank = VipRankCalculator.calculate(streak: 7, avgRating: 2.0);
      expect(rank.tier, VipTier.bac);
      expect(rank.tierIndex, 3);
    });

    test('returns Vang for 14 streak, 2.5 rating', () {
      final rank = VipRankCalculator.calculate(streak: 14, avgRating: 2.5);
      expect(rank.tier, VipTier.vang);
      expect(rank.tierIndex, 4);
    });

    test('returns Kim Cuong for 30 streak, 3.5 rating', () {
      final rank = VipRankCalculator.calculate(streak: 30, avgRating: 3.5);
      expect(rank.tier, VipTier.kimCuong);
      expect(rank.tierIndex, 6);
    });

    test('returns Than Thoai for 120 streak, 4.8 rating', () {
      final rank = VipRankCalculator.calculate(streak: 120, avgRating: 4.8);
      expect(rank.tier, VipTier.thanThoai);
      expect(rank.tierIndex, 10);
    });

    test('high streak but low rating stays lower tier', () {
      final rank = VipRankCalculator.calculate(streak: 120, avgRating: 0);
      // Has 120 streak but 0 rating — only Dong (streak>=3, rating>=0)
      expect(rank.tier, VipTier.dong);
    });

    test('high rating but low streak stays lower tier', () {
      final rank = VipRankCalculator.calculate(streak: 1, avgRating: 5.0);
      // Has 5.0 rating but only 1 streak — Tan Binh
      expect(rank.tier, VipTier.tanBinh);
    });
  });

  group('VipRankCalculator.getInfo', () {
    test('returns info for each tier', () {
      for (final tier in VipTier.values) {
        final info = VipRankCalculator.getInfo(tier);
        expect(info.tier, tier);
      }
    });
  });

  group('VipRankCalculator.allRanks', () {
    test('returns 10 ranks', () {
      expect(VipRankCalculator.allRanks.length, 10);
    });

    test('first rank is Tan Binh (lowest)', () {
      expect(VipRankCalculator.allRanks.first.tier, VipTier.tanBinh);
    });

    test('last rank is Than Thoai (highest)', () {
      expect(VipRankCalculator.allRanks.last.tier, VipTier.thanThoai);
    });

    test('tier indices ascend from 1 to 10', () {
      final indices =
          VipRankCalculator.allRanks.map((r) => r.tierIndex).toList();
      expect(indices, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    });
  });

  group('VipRankCalculator.getNextRank', () {
    test('next rank of Tan Binh is Dong', () {
      final tanBinh = VipRankCalculator.getInfo(VipTier.tanBinh);
      final next = VipRankCalculator.getNextRank(tanBinh);
      expect(next, isNotNull);
      expect(next!.tier, VipTier.dong);
    });

    test('next rank of Than Thoai is null (max)', () {
      final max = VipRankCalculator.getInfo(VipTier.thanThoai);
      final next = VipRankCalculator.getNextRank(max);
      expect(next, isNull);
    });
  });

  group('VipRankCalculator.progressToNextRank', () {
    test('returns 1.0 for max rank', () {
      final max = VipRankCalculator.getInfo(VipTier.thanThoai);
      final progress = VipRankCalculator.progressToNextRank(
        streak: 200,
        avgRating: 5.0,
        current: max,
      );
      expect(progress, 1.0);
    });

    test('returns 0.0 at start of Tan Binh', () {
      final tanBinh = VipRankCalculator.getInfo(VipTier.tanBinh);
      final progress = VipRankCalculator.progressToNextRank(
        streak: 0,
        avgRating: 0,
        current: tanBinh,
      );
      expect(progress, 0.0);
    });

    test('returns partial progress mid-tier', () {
      final dong = VipRankCalculator.getInfo(VipTier.dong);
      // Dong: streak 3, rating 0. Bac: streak 7, rating 2.0
      // At streak 5 = (5-3)/(7-3) = 0.5, rating 1.0 = (1-0)/(2-0) = 0.5
      final progress = VipRankCalculator.progressToNextRank(
        streak: 5,
        avgRating: 1.0,
        current: dong,
      );
      expect(progress, 0.5);
    });

    test('progress capped at 1.0', () {
      final dong = VipRankCalculator.getInfo(VipTier.dong);
      final progress = VipRankCalculator.progressToNextRank(
        streak: 100,
        avgRating: 5.0,
        current: dong,
      );
      expect(progress, 1.0);
    });
  });

  group('VipTier enum', () {
    test('has 10 tiers', () {
      expect(VipTier.values.length, 10);
    });
  });
}
