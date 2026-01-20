import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for Firebase Authentication (Phone OTP + Email/Password)
class AuthRepository {
  final FirebaseAuth _auth;

  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Current user
  User? get currentUser => _auth.currentUser;

  // ─── PHONE OTP (used for registration only) ───

  /// Send OTP to phone number
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(PhoneAuthCredential) onVerificationCompleted,
    required void Function(FirebaseAuthException) onVerificationFailed,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
    int? forceResendingToken,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: onVerificationCompleted,
      verificationFailed: onVerificationFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
    );
  }

  /// Verify OTP code
  Future<UserCredential> verifyOtpCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  /// Sign in with credential (for auto-verification)
  Future<UserCredential> signInWithCredential(
    PhoneAuthCredential credential,
  ) async {
    return await _auth.signInWithCredential(credential);
  }

  // ─── EMAIL/PASSWORD (used for login) ───

  /// Convert phone number to virtual email for Firebase Auth
  static String phoneToEmail(String phone, {String? countryCode}) {
    final e164 = formatToE164(phone, countryCode: countryCode);
    final digits = e164.replaceAll(RegExp(r'[^\d]'), '');
    return 'p$digits@didya.app';
  }

  /// Backward-compatible mapping used by older app versions.
  /// Keep this for login/lookup migration until all users are moved.
  static String legacyPhoneToEmail(String phone) {
    final clean = phone.replaceAll(RegExp(r'[^\d]'), '');
    return '$clean@didya.app';
  }

  /// Ordered auth email candidates for one phone number.
  ///
  /// Current builds use normalized E.164 digits with a `p` prefix. Older builds
  /// used whatever digits the user typed, so `0912...`, `912...`, and
  /// `84912...` may all exist for the same Vietnam number.
  static List<String> phoneEmailCandidates(
    String phone, {
    String? countryCode,
  }) {
    final e164 = formatToE164(phone, countryCode: countryCode);
    final e164Digits = e164.replaceAll(RegExp(r'[^\d]'), '');
    final rawDigits = phone.replaceAll(RegExp(r'[^\d]'), '');
    final code = countryCode ?? '+84';
    final codeDigits = code.replaceAll(RegExp(r'[^\d]'), '');
    final candidates = <String>{};

    void addDigits(String digits, {bool current = false}) {
      if (digits.isEmpty) return;
      candidates.add('${current ? 'p' : ''}$digits@didya.app');
    }

    addDigits(e164Digits, current: true);
    addDigits(rawDigits);
    addDigits(e164Digits);

    if (codeDigits.isNotEmpty && e164Digits.startsWith(codeDigits)) {
      final localDigits = e164Digits.substring(codeDigits.length);
      addDigits(localDigits);

      if (codeDigits == '84' && localDigits.isNotEmpty) {
        addDigits(localDigits.startsWith('0') ? localDigits : '0$localDigits');
      }
    }

    if (codeDigits == '84' && rawDigits.isNotEmpty) {
      if (rawDigits.startsWith('0')) {
        addDigits(rawDigits.substring(1));
      } else if (!rawDigits.startsWith(codeDigits)) {
        addDigits('0$rawDigits');
      }
    }

    return List.unmodifiable(candidates);
  }

  /// Check if phone number is already registered.
  /// Uses fetchSignInMethodsForEmail with the virtual email.
  Future<bool> isPhoneRegistered(String phone, {String? countryCode}) async {
    for (final email in phoneEmailCandidates(phone, countryCode: countryCode)) {
      try {
        // ignore: deprecated_member_use
        final methods = await _auth.fetchSignInMethodsForEmail(email);
        if (methods.isNotEmpty) return true;
      } catch (_) {
        // Keep checking other mappings; duplicates are still caught by Auth.
      }
    }

    return false;
  }

  /// Register with email/password (called after OTP verification)
  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
  }) async {
    // If user is signed in with phone, link email/password credential
    final current = _auth.currentUser;
    if (current != null) {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await current.linkWithCredential(credential);
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    }
    // Otherwise create new user
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sign in with email/password
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Reset password via email (sends Firebase reset email)
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Sign out — clear per-session caches
  Future<void> signOut() async {
    // Clear anniversary local cache to prevent leak between accounts
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('anniversary_dates');
    await _auth.signOut();
  }

  /// Check if phone number is valid format
  /// If [countryCode] is provided, validates for that country.
  /// Otherwise defaults to Vietnam (+84) validation.
  static bool isValidPhoneNumber(String phone, {String? countryCode}) {
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // If already E.164, accept if 7-15 digits after +
    if (cleanPhone.startsWith('+')) {
      final digits = cleanPhone.substring(1);
      return digits.length >= 7 && digits.length <= 15;
    }
    // With country code context, just check reasonable length (local number)
    if (countryCode != null) {
      final digitsOnly = cleanPhone.replaceAll(RegExp(r'[^\d]'), '');
      return digitsOnly.length >= 6 && digitsOnly.length <= 12;
    }
    // Default Vietnam format: 0xxxxxxxxx
    if (cleanPhone.startsWith('0')) {
      return cleanPhone.length == 10 || cleanPhone.length == 11;
    }
    return false;
  }

  /// Format phone to E.164 format.
  /// If [countryCode] is provided (e.g. '+84', '+1'), uses that code.
  /// Otherwise defaults to +84 (Vietnam).
  static String formatToE164(String phone, {String? countryCode}) {
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final digitsOnly = cleanPhone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.startsWith('+')) return '+$digitsOnly';

    final code = countryCode ?? '+84';
    final codeDigits = code.replaceAll(RegExp(r'[^\d]'), '');

    // Already includes country prefix (e.g. "84912345678" or "12025551234").
    if (digitsOnly.startsWith(codeDigits)) {
      return '+$digitsOnly';
    }

    if (digitsOnly.startsWith('0')) {
      return '$code${digitsOnly.substring(1)}';
    }

    return '$code$digitsOnly';
  }
}

// ============================================
// Riverpod Providers
// ============================================

/// AuthRepository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// Auth state stream provider
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Current user ID provider (nullable)
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.valueOrNull?.uid;
});

/// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.valueOrNull;
});
