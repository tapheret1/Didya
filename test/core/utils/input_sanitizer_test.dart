import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/utils/input_sanitizer.dart';

void main() {
  group('InputSanitizer.sanitize', () {
    test('passes through normal text unchanged', () {
      expect(InputSanitizer.sanitize('Hello World'), 'Hello World');
    });

    test('passes through emoji text', () {
      expect(InputSanitizer.sanitize('Hey 👋 buddy!'), 'Hey 👋 buddy!');
    });

    test('strips RTL override characters', () {
      // U+202E is Right-to-Left Override
      const rtlInput = 'Hello\u202EWorld';
      final result = InputSanitizer.sanitize(rtlInput);
      expect(result, isNot(contains('\u202E')));
      expect(result, 'HelloWorld');
    });

    test('strips zero-width joiner and non-joiner', () {
      const zwj = 'ab\u200Dcd\u200Cef';
      final result = InputSanitizer.sanitize(zwj);
      expect(result, 'abcdef');
    });

    test('strips zero-width space', () {
      const zws = 'ab\u200Bcd';
      final result = InputSanitizer.sanitize(zws);
      expect(result, 'abcd');
    });

    test('strips control characters (except newlines and tabs)', () {
      const withControl = 'Hello\x01World\x02Test';
      final result = InputSanitizer.sanitize(withControl);
      expect(result, 'HelloWorldTest');
    });

    test('preserves newlines and tabs', () {
      const text = 'Hello\nWorld\tTest';
      expect(InputSanitizer.sanitize(text), 'Hello\nWorld\tTest');
    });

    test('truncates text exceeding max length', () {
      final longText = 'A' * 600;
      final result = InputSanitizer.sanitize(longText, maxLength: 500);
      expect(result.length, 500);
    });

    test('does not truncate text within max length', () {
      const text = 'Short text';
      final result = InputSanitizer.sanitize(text, maxLength: 500);
      expect(result, text);
    });

    test('uses default max length of 500', () {
      final longText = 'B' * 1000;
      final result = InputSanitizer.sanitize(longText);
      expect(result.length, 500);
    });

    test('trims leading and trailing whitespace', () {
      expect(InputSanitizer.sanitize('  hello  '), 'hello');
    });

    test('handles empty string', () {
      expect(InputSanitizer.sanitize(''), '');
    });

    test('handles string that is only control characters', () {
      expect(InputSanitizer.sanitize('\u200B\u200C\u200D'), '');
    });
  });

  group('InputSanitizer.isClean', () {
    test('returns true for clean text', () {
      expect(InputSanitizer.isClean('Normal text 123'), isTrue);
    });

    test('returns false for text with RTL override', () {
      expect(InputSanitizer.isClean('Hello\u202EWorld'), isFalse);
    });

    test('returns false for text with zero-width chars', () {
      expect(InputSanitizer.isClean('abc\u200Bdef'), isFalse);
    });

    test('returns true for emoji text', () {
      expect(InputSanitizer.isClean('Hello 🎉'), isTrue);
    });
  });
}
