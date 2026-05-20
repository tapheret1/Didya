import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/l10n/app_strings.dart';

void main() {
  group('AppLanguage', () {
    test('has two values: vi and en', () {
      expect(AppLanguage.values.length, 2);
      expect(AppLanguage.values, contains(AppLanguage.vi));
      expect(AppLanguage.values, contains(AppLanguage.en));
    });
  });

  group('AppStrings.of', () {
    test('returns AppStrings instance for English', () {
      final s = AppStrings.of(AppLanguage.en);
      expect(s, isA<AppStrings>());
    });

    test('returns AppStrings instance for Vietnamese', () {
      final s = AppStrings.of(AppLanguage.vi);
      expect(s, isA<AppStrings>());
    });

    test('appName is always Didya', () {
      expect(AppStrings.of(AppLanguage.en).appName, 'Didya');
      expect(AppStrings.of(AppLanguage.vi).appName, 'Didya');
    });
  });

  group('AppStrings — English', () {
    final s = AppStrings.of(AppLanguage.en);

    test('common strings are English', () {
      expect(s.ok, 'OK');
      expect(s.cancel, 'Cancel');
      expect(s.confirm, 'Confirm');
      expect(s.save, 'Save');
      expect(s.delete, 'Delete');
      expect(s.loading, 'Loading...');
    });

    test('login strings are English', () {
      expect(s.loginTitle, 'Sign In');
      expect(s.loginButton, 'Sign In');
      expect(s.register, 'Sign Up');
      expect(s.forgotPassword, 'Forgot password?');
    });

    test('parameteric methods work', () {
      expect(s.loginError('test'), 'Login error: test');
      expect(s.removedFriend('Alice'), 'Removed Alice');
      expect(s.freezeCooldown(3), 'Cooldown: 3 days left');
      expect(s.daysRemaining(5), '5 days left');
      expect(s.earnedDate(1, 2, 2025), 'Earned 1/2/2025');
    });

    test('ratingBody with review', () {
      final result = s.ratingBody('Alice', 5, 'Great!', 'Buy milk');
      expect(result, contains('Alice'));
      expect(result, contains('5 stars'));
      expect(result, contains('Great!'));
    });

    test('ratingBody without review', () {
      final result = s.ratingBody('Bob', 3, null, 'Exercise');
      expect(result, contains('Bob'));
      expect(result, contains('3 stars'));
      expect(result, isNot(contains('null')));
    });
  });

  group('AppStrings — Vietnamese', () {
    final s = AppStrings.of(AppLanguage.vi);

    test('common strings are Vietnamese', () {
      expect(s.cancel, 'Hủy');
      expect(s.confirm, 'Xác nhận');
      expect(s.save, 'Lưu');
      expect(s.delete, 'Xóa');
    });

    test('login strings are Vietnamese', () {
      expect(s.loginTitle, 'Đăng nhập');
      expect(s.register, 'Đăng ký');
    });

    test('parameteric methods work in Vietnamese', () {
      expect(s.removedFriend('An'), 'Đã xóa An');
      expect(s.freezeCooldown(3), 'Cooldown: còn 3 ngày');
    });
  });

  group('AppStrings — bilingual consistency', () {
    test('all non-parameterized getters return non-empty strings', () {
      final en = AppStrings.of(AppLanguage.en);
      final vi = AppStrings.of(AppLanguage.vi);

      // Spot-check multiple sections
      final enValues = [
        en.ok,
        en.cancel,
        en.confirm,
        en.loginTitle,
        en.settings,
        en.premium,
        en.streaksTitle,
        en.notifications,
        en.allDone,
        en.sendProof,
      ];
      final viValues = [
        vi.ok,
        vi.cancel,
        vi.confirm,
        vi.loginTitle,
        vi.settings,
        vi.premium,
        vi.streaksTitle,
        vi.notifications,
        vi.allDone,
        vi.sendProof,
      ];

      for (int i = 0; i < enValues.length; i++) {
        expect(
          enValues[i].isNotEmpty,
          isTrue,
          reason: 'EN string at index $i is empty',
        );
        expect(
          viValues[i].isNotEmpty,
          isTrue,
          reason: 'VI string at index $i is empty',
        );
      }
    });
  });
}
