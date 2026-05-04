import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/auth/data/auth_repository.dart';

void main() {
  group('AuthRepository.phoneToEmail', () {
    test('converts clean phone number to virtual email', () {
      expect(
        AuthRepository.phoneToEmail('0912345678'),
        'p84912345678@didya.app',
      );
    });

    test('strips non-digit characters from phone', () {
      expect(
        AuthRepository.phoneToEmail('+84 912-345-678'),
        'p84912345678@didya.app',
      );
    });

    test('strips parentheses and spaces', () {
      expect(
        AuthRepository.phoneToEmail('(091) 234 5678'),
        'p84912345678@didya.app',
      );
    });

    test('handles already-clean digits', () {
      expect(
        AuthRepository.phoneToEmail('84912345678'),
        'p84912345678@didya.app',
      );
    });
  });

  group('AuthRepository.phoneEmailCandidates', () {
    test('includes current and legacy Vietnam mappings for local input', () {
      expect(
        AuthRepository.phoneEmailCandidates('0912345678', countryCode: '+84'),
        [
          'p84912345678@didya.app',
          '0912345678@didya.app',
          '84912345678@didya.app',
          '912345678@didya.app',
        ],
      );
    });

    test('includes legacy leading-zero mapping when input omits zero', () {
      expect(
        AuthRepository.phoneEmailCandidates('912345678', countryCode: '+84'),
        [
          'p84912345678@didya.app',
          '912345678@didya.app',
          '84912345678@didya.app',
          '0912345678@didya.app',
        ],
      );
    });

    test(
      'includes local and E.164 legacy mappings for non-Vietnam numbers',
      () {
        expect(
          AuthRepository.phoneEmailCandidates('2025551234', countryCode: '+1'),
          [
            'p12025551234@didya.app',
            '2025551234@didya.app',
            '12025551234@didya.app',
          ],
        );
      },
    );
  });

  group('AuthRepository.isValidPhoneNumber', () {
    // Vietnamese format (default)
    test('accepts valid Vietnamese phone (10 digits starting with 0)', () {
      expect(AuthRepository.isValidPhoneNumber('0912345678'), isTrue);
    });

    test('accepts valid Vietnamese phone (11 digits starting with 0)', () {
      expect(AuthRepository.isValidPhoneNumber('09123456789'), isTrue);
    });

    test('rejects too-short Vietnamese phone', () {
      expect(AuthRepository.isValidPhoneNumber('091234'), isFalse);
    });

    test('rejects phone not starting with 0 or + (no country code)', () {
      expect(AuthRepository.isValidPhoneNumber('912345678'), isFalse);
    });

    // E.164 format
    test('accepts valid E.164 phone number', () {
      expect(AuthRepository.isValidPhoneNumber('+84912345678'), isTrue);
    });

    test('accepts E.164 with minimum 7 digits', () {
      expect(AuthRepository.isValidPhoneNumber('+1234567'), isTrue);
    });

    test('rejects E.164 with less than 7 digits', () {
      expect(AuthRepository.isValidPhoneNumber('+12345'), isFalse);
    });

    test('accepts E.164 with maximum 15 digits', () {
      expect(AuthRepository.isValidPhoneNumber('+123456789012345'), isTrue);
    });

    test('rejects E.164 with more than 15 digits', () {
      expect(AuthRepository.isValidPhoneNumber('+1234567890123456'), isFalse);
    });

    // With country code context
    test('accepts local number with country code context', () {
      expect(
        AuthRepository.isValidPhoneNumber('912345678', countryCode: '+84'),
        isTrue,
      );
    });

    test('rejects too-short local number with country code', () {
      expect(
        AuthRepository.isValidPhoneNumber('123', countryCode: '+1'),
        isFalse,
      );
    });

    // Formatting tolerance
    test('strips spaces and dashes before validating', () {
      expect(AuthRepository.isValidPhoneNumber('091-234-5678'), isTrue);
    });

    test('strips parentheses before validating', () {
      expect(AuthRepository.isValidPhoneNumber('(091) 234 5678'), isTrue);
    });
  });

  group('AuthRepository.formatToE164', () {
    // Default Vietnam (+84)
    test('formats Vietnamese phone starting with 0 to E.164', () {
      expect(AuthRepository.formatToE164('0912345678'), '+84912345678');
    });

    test('does not modify already-E.164 phone', () {
      expect(AuthRepository.formatToE164('+84912345678'), '+84912345678');
    });

    test('prepends +84 to number without leading 0', () {
      expect(AuthRepository.formatToE164('912345678'), '+84912345678');
    });

    // Custom country code
    test('formats with custom country code +1', () {
      expect(
        AuthRepository.formatToE164('2025551234', countryCode: '+1'),
        '+12025551234',
      );
    });

    test('strips leading 0 when using custom country code', () {
      expect(
        AuthRepository.formatToE164('0912345678', countryCode: '+84'),
        '+84912345678',
      );
    });

    test('strips spaces and dashes before formatting', () {
      expect(AuthRepository.formatToE164('091-234 5678'), '+84912345678');
    });

    test('does not double-prepend if already has +', () {
      expect(
        AuthRepository.formatToE164('+12025551234', countryCode: '+1'),
        '+12025551234',
      );
    });
  });
}
