/// Centralized password validation utility.
///
/// Security: Enforces strong password policy — min 8 chars,
/// at least 1 uppercase, 1 digit, and 1 special character.
class PasswordValidator {
  static const int minLength = 8;

  /// Returns an error message if the password is weak, or null if valid.
  static String? validate(String password) {
    if (password.length < minLength) {
      return 'At least $minLength characters required';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'At least 1 uppercase letter required';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'At least 1 number required';
    }
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'At least 1 special character required';
    }
    return null;
  }

  /// Returns true if the password meets all requirements.
  static bool isValid(String password) => validate(password) == null;

  /// Human-readable hint for password requirements.
  static const String hint =
      'Min $minLength chars, 1 uppercase, 1 number, 1 special character';
}
