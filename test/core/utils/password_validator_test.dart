import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/utils/password_validator.dart';

void main() {
  group('PasswordValidator', () {
    test('rejects short passwords', () {
      expect(PasswordValidator.validate('Ab1!'), isNotNull);
      expect(PasswordValidator.validate('Abc12!'), isNotNull);
      expect(PasswordValidator.validate(''), isNotNull);
      expect(PasswordValidator.isValid('short'), isFalse);
    });

    test('rejects passwords without uppercase', () {
      expect(PasswordValidator.validate('abcdefg1!'), isNotNull);
      expect(PasswordValidator.validate('abcdefg1!'), contains('uppercase'));
    });

    test('rejects passwords without number', () {
      expect(PasswordValidator.validate('Abcdefgh!'), isNotNull);
      expect(PasswordValidator.validate('Abcdefgh!'), contains('number'));
    });

    test('rejects passwords without special character', () {
      expect(PasswordValidator.validate('Abcdefg1'), isNotNull);
      expect(PasswordValidator.validate('Abcdefg1'), contains('special'));
    });

    test('accepts valid passwords', () {
      expect(PasswordValidator.validate('Abcdefg1!'), isNull);
      expect(PasswordValidator.isValid('Abcdefg1!'), isTrue);
      expect(PasswordValidator.validate('MyP@ssw0rd'), isNull);
      expect(PasswordValidator.validate('Str0ng!Pass'), isNull);
    });

    test('isValid matches validate result', () {
      expect(PasswordValidator.isValid('weak'), isFalse);
      expect(PasswordValidator.isValid('Abcdefg1!'), isTrue);
    });

    test('minLength constant is 8', () {
      expect(PasswordValidator.minLength, 8);
    });

    test('hint string is not empty', () {
      expect(PasswordValidator.hint.isNotEmpty, isTrue);
    });

    test('exactly min length with all requirements passes', () {
      // 8 chars: A + bcdefg + 1 + !
      expect(PasswordValidator.validate('Abcdef1!'), isNull);
    });

    test('various special characters are accepted', () {
      final specials = [
        '!',
        '@',
        '#',
        '\$',
        '%',
        '^',
        '&',
        '*',
        '(',
        ')',
        ',',
        '.',
        '?',
      ];
      for (final s in specials) {
        final password = 'Abcdef1$s';
        expect(
          PasswordValidator.validate(password),
          isNull,
          reason: 'Failed for special char: $s',
        );
      }
    });
  });
}
