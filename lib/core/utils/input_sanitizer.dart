/// Client-side text sanitizer — mirrors server-side `sanitizeText()`.
///
/// Strips dangerous Unicode (RTL overrides, zero-width chars) and
/// control characters from user-supplied text.
class InputSanitizer {
  InputSanitizer._();

  /// Dangerous Unicode characters to strip.
  static final _dangerousChars = RegExp(
    '['
    '\u200B' // Zero Width Space
    '\u200C' // Zero Width Non-Joiner
    '\u200D' // Zero Width Joiner
    '\u200E' // Left-to-Right Mark
    '\u200F' // Right-to-Left Mark
    '\u202A' // Left-to-Right Embedding
    '\u202B' // Right-to-Left Embedding
    '\u202C' // Pop Directional Formatting
    '\u202D' // Left-to-Right Override
    '\u202E' // Right-to-Left Override
    '\u2060' // Word Joiner
    '\u2061' // Function Application
    '\u2062' // Invisible Times
    '\u2063' // Invisible Separator
    '\u2064' // Invisible Plus
    '\uFEFF' // Zero Width No-Break Space (BOM)
    ']',
  );

  /// Control characters (ASCII 0x00-0x1F) except \t (0x09), \n (0x0A), \r (0x0D).
  static final _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  /// Sanitize user-supplied text.
  ///
  /// - Strips dangerous Unicode characters
  /// - Strips control characters (preserves \n, \t, \r)
  /// - Trims whitespace
  /// - Enforces max length (default 500)
  static String sanitize(String input, {int maxLength = 500}) {
    var result =
        input
            .replaceAll(_dangerousChars, '')
            .replaceAll(_controlChars, '')
            .trim();

    if (result.length > maxLength) {
      result = result.substring(0, maxLength);
    }

    return result;
  }

  /// Check if text contains dangerous characters.
  static bool isClean(String input) {
    return !_dangerousChars.hasMatch(input) && !_controlChars.hasMatch(input);
  }
}
