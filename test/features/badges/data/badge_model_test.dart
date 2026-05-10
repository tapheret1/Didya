import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:didya/features/badges/data/badge_model.dart';

void main() {
  group('BadgeCatalog', () {
    test('catalog has 10 badges', () {
      expect(BadgeCatalog.all.length, 10);
    });

    test('all badges have unique IDs', () {
      final ids = BadgeCatalog.all.map((b) => b.id).toSet();
      expect(ids.length, BadgeCatalog.all.length);
    });

    test('all badges have required fields', () {
      for (final badge in BadgeCatalog.all) {
        expect(
          badge.id.isNotEmpty,
          isTrue,
          reason: '${badge.emoji} has empty id',
        );
        expect(
          badge.emoji.isNotEmpty,
          isTrue,
          reason: '${badge.id} has empty emoji',
        );
      }
    });

    test('each badge has exactly one condition type', () {
      for (final badge in BadgeCatalog.all) {
        final conditionCount =
            [
              badge.streakDaysRequired,
              badge.tasksCompletedRequired,
              badge.tasksSentRequired,
              badge.fiveStarRatingsRequired,
            ].where((c) => c != null).length;

        expect(
          conditionCount,
          1,
          reason:
              '${badge.id} should have exactly 1 condition, has $conditionCount',
        );
      }
    });

    test('findById returns correct badge', () {
      final badge = BadgeCatalog.findById('khoi_dong');
      expect(badge, isNotNull);
      expect(badge!.id, 'khoi_dong');
      expect(badge.streakDaysRequired, 3);
    });

    test('findById returns null for unknown id', () {
      final badge = BadgeCatalog.findById('nonexistent_badge');
      expect(badge, isNull);
    });

    test('findById returns null for empty id', () {
      final badge = BadgeCatalog.findById('');
      expect(badge, isNull);
    });

    test(
      'streak badges are: khoi_dong, kien_tri, chien_binh, huyen_thoai, sieu_nhan, bat_diet',
      () {
        final streakBadges =
            BadgeCatalog.all
                .where((b) => b.streakDaysRequired != null)
                .map((b) => b.id)
                .toSet();
        expect(
          streakBadges,
          containsAll([
            'khoi_dong',
            'kien_tri',
            'chien_binh',
            'huyen_thoai',
            'sieu_nhan',
            'bat_diet',
          ]),
        );
      },
    );

    test('streak badges have increasing requirements', () {
      final streakBadges =
          BadgeCatalog.all.where((b) => b.streakDaysRequired != null).toList()
            ..sort(
              (a, b) => a.streakDaysRequired!.compareTo(b.streakDaysRequired!),
            );
      for (int i = 0; i < streakBadges.length - 1; i++) {
        expect(
          streakBadges[i].streakDaysRequired!,
          lessThan(streakBadges[i + 1].streakDaysRequired!),
          reason:
              '${streakBadges[i].id} should require fewer days than ${streakBadges[i + 1].id}',
        );
      }
    });
  });

  group('EarnedBadge', () {
    test('toMap produces correct output', () {
      final earned = EarnedBadge(
        badgeId: 'khoi_dong',
        earnedAt: DateTime(2025, 6, 15),
      );
      final map = earned.toMap();
      expect(map['badgeId'], 'khoi_dong');
      expect(map['earnedAt'], DateTime(2025, 6, 15));
    });

    test('fromMap with missing badgeId defaults to empty', () {
      final earned = EarnedBadge.fromMap({
        'earnedAt': Timestamp.fromDate(DateTime.now()),
      });
      expect(earned.badgeId, '');
    });

    test('constructor assigns fields correctly', () {
      final now = DateTime(2025, 6, 15, 10, 30);
      final earned = EarnedBadge(badgeId: 'mvp', earnedAt: now);
      expect(earned.badgeId, 'mvp');
      expect(earned.earnedAt, now);
    });
  });

  group('BadgeDef conditions', () {
    test('khoi_dong requires 3 streak days', () {
      final badge = BadgeCatalog.findById('khoi_dong')!;
      expect(badge.streakDaysRequired, 3);
    });

    test('bat_diet requires 100 streak days', () {
      final badge = BadgeCatalog.findById('bat_diet')!;
      expect(badge.streakDaysRequired, 100);
    });

    test('ban_tot requires 10 tasks sent', () {
      final badge = BadgeCatalog.findById('ban_tot')!;
      expect(badge.tasksSentRequired, 10);
    });

    test('cham_chi requires 25 tasks completed', () {
      final badge = BadgeCatalog.findById('cham_chi')!;
      expect(badge.tasksCompletedRequired, 25);
    });

    test('mvp requires 5 five-star ratings', () {
      final badge = BadgeCatalog.findById('mvp')!;
      expect(badge.fiveStarRatingsRequired, 5);
    });
  });
}
