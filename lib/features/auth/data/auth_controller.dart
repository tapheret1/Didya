import '../../../../core/l10n/app_strings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../user/data/user_model.dart';
import '../../user/data/user_repository.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

/// Riverpod provider for AuthController
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(
      ref.watch(authRepositoryProvider),
      ref.watch(userRepositoryProvider),
    );
  },
);

/// Controller for Auth flow (Registration + Login)
class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final UserRepository _userRepo;

  AuthController(this._repository, this._userRepo) : super(const AuthState());

  // ─── PHONE NUMBER ───

  /// Set phone number and prepare for OTP
  void setPhoneNumber(String phone, {String? countryCode}) {
    state = state.copyWith(
      phoneNumber: phone,
      countryCode: countryCode,
      status: AuthStatus.phoneInputting,
    );
  }

  // ─── OTP FLOW (Registration) ───

  /// Send OTP to phone number
  Future<void> sendOtp() async {
    if (state.phoneNumber == null) return;

    state = state.copyWith(status: AuthStatus.codeSending, errorMessage: null);

    try {
      // Check if phone is already registered BEFORE sending OTP (saves money!)
      final e164 = AuthRepository.formatToE164(
        state.phoneNumber!,
        countryCode: state.countryCode,
      );

      // Check if phone is already registered BEFORE sending OTP (saves money!)
      final alreadyRegistered = await _repository.isPhoneRegistered(
        state.phoneNumber!,
        countryCode: state.countryCode,
      );
      if (alreadyRegistered) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: SG.phoneAlreadyUsed,
        );
        return;
      }

      await _repository.verifyPhoneNumber(
        phoneNumber: e164,
        onVerificationCompleted: _onVerificationCompleted,
        onVerificationFailed: _onVerificationFailed,
        onCodeSent: _onCodeSent,
        onCodeAutoRetrievalTimeout: _onCodeAutoRetrievalTimeout,
        forceResendingToken: state.resendToken,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: SG.notifCannotSendOtp(e.toString()),
      );
    }
  }

  /// Verify the OTP code entered by user (registration flow)
  Future<bool> verifyOtp(String code) async {
    state = state.copyWith(
      status: AuthStatus.codeVerifying,
      errorMessage: null,
    );

    if (state.verificationId == null) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: SG.noVerificationId(),
      );
      return false;
    }

    try {
      final credential = await _repository.verifyOtpCode(
        verificationId: state.verificationId!,
        smsCode: code,
      );

      // OTP verified — user is now signed in via phone.
      // After this, the user will create a password.
      state = state.copyWith(
        status: AuthStatus.codeSent, // Stay in flow, next: create password
        user: credential.user,
      );
      if (kDebugMode) {
        debugPrint('✅ OTP verified, user: ${credential.user?.uid}');
      }
      return true;
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'invalid-verification-code':
          message = SG.otpIncorrect;
          break;
        case 'session-expired':
          message = SG.otpExpired;
          break;
        default:
          message = SG.authError(e.message ?? '');
      }
      state = state.copyWith(status: AuthStatus.error, errorMessage: message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: SG.errorGeneric(e.toString()),
      );
      return false;
    }
  }

  // ─── REGISTRATION (after OTP verified, create password + profile) ───

  /// Complete registration: create email/password account + Firestore profile
  Future<bool> completeRegistration({
    required String password,
    required String displayName,
  }) async {
    state = state.copyWith(status: AuthStatus.registering, errorMessage: null);

    try {
      final phone = state.phoneNumber ?? '';
      final email = AuthRepository.phoneToEmail(
        phone,
        countryCode: state.countryCode,
      );

      // Sign out from phone auth, then create email/password account
      await _repository.signOut();

      final credential = await _repository.registerWithEmailPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        // Create user profile in Firestore
        await _userRepo.upsertUserProfile(
          UserModel(
            uid: user.uid,
            phoneNumber: AuthRepository.formatToE164(
              phone,
              countryCode: state.countryCode,
            ),
            displayName: displayName,
            email: email,
            createdAt: DateTime.now(),
          ),
        );
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: credential.user,
      );
      if (kDebugMode) {
        debugPrint('✅ Registration complete, user: ${credential.user?.uid}');
      }
      return true;
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = SG.phoneAlreadyUsed;
          break;
        case 'weak-password':
          message = SG.passwordTooWeak;
          break;
        default:
          message = SG.registerError(e.message ?? '');
      }
      state = state.copyWith(status: AuthStatus.error, errorMessage: message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: SG.errorGeneric(e.toString()),
      );
      return false;
    }
  }

  // ─── LOGIN (email/password) ───

  /// Login with phone number + password
  Future<bool> login({
    required String phone,
    required String password,
    String? countryCode,
  }) async {
    state = state.copyWith(
      status: AuthStatus.loggingIn,
      phoneNumber: phone,
      errorMessage: null,
    );

    try {
      final emails = AuthRepository.phoneEmailCandidates(
        phone,
        countryCode: countryCode,
      );
      FirebaseAuthException? lastAuthException;
      UserCredential? credential;

      for (final email in emails) {
        try {
          credential = await _repository.signInWithEmailPassword(
            email: email,
            password: password,
          );
          break;
        } on FirebaseAuthException catch (e) {
          final canTryNext =
              e.code == 'user-not-found' ||
              e.code == 'wrong-password' ||
              e.code == 'invalid-credential';
          if (!canTryNext) rethrow;
          lastAuthException = e;
        }
      }

      if (credential == null) {
        throw lastAuthException ??
            FirebaseAuthException(
              code: 'user-not-found',
              message: 'No matching phone auth mapping found.',
            );
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: credential.user,
      );
      if (kDebugMode) debugPrint('✅ Login successful');
      return true;
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          // V-06: Generic message prevents user enumeration
          message = 'Invalid phone number or password';
          break;
        case 'too-many-requests':
          message = 'Too many attempts, please wait';
          break;
        case 'keychain-error':
          // iOS Keychain access failure — typically a signing/entitlements issue
          message = 'Authentication service unavailable. Please restart the app and try again.';
          break;
        default:
          if (kDebugMode) {
            message = 'Login failed (${e.code}): ${e.message ?? ''}';
          } else {
            message = 'Login failed. Please try again.';
          }
      }
      state = state.copyWith(status: AuthStatus.error, errorMessage: message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Error: $e',
      );
      return false;
    }
  }

  // ─── UTILS ───

  /// Resend OTP
  Future<void> resendOtp() async {
    await sendOtp();
  }

  /// Reset state
  void reset() {
    state = const AuthState();
  }

  /// Sign out — clears FCM token first to prevent stale notifications (M-08)
  Future<void> signOut() async {
    try {
      final uid = _repository.currentUser?.uid;
      if (uid != null) {
        await _userRepo.updateUserFields(uid, {'fcmToken': null});
      }
    } catch (_) {
      // Non-fatal: sign out even if token clear fails
    }
    await _repository.signOut();
    state = AuthState();
  }

  // ─── FIREBASE CALLBACKS ───

  void _onVerificationCompleted(PhoneAuthCredential credential) async {
    if (kDebugMode) debugPrint('📱 Auto-verification completed');
    try {
      final userCredential = await _repository.signInWithCredential(credential);
      state = state.copyWith(
        status: AuthStatus.codeSent,
        user: userCredential.user,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Auto-verify failed: $e',
      );
    }
  }

  void _onVerificationFailed(FirebaseAuthException e) {
    if (kDebugMode) {
      debugPrint('❌ Verification failed: ${e.code} - ${e.message}');
    }
    String message;
    switch (e.code) {
      case 'invalid-phone-number':
        message = SG.invalidPhone;
        break;
      case 'too-many-requests':
        message = SG.tooManyRequests;
        break;
      case 'quota-exceeded':
        message = SG.rateLimited;
        break;
      default:
        message = SG.loginError(e.message ?? '');
    }
    state = state.copyWith(status: AuthStatus.error, errorMessage: message);
  }

  void _onCodeSent(String verificationId, int? resendToken) {
    if (kDebugMode) {
      debugPrint('📨 OTP code sent, verificationId: $verificationId');
    }
    state = state.copyWith(
      status: AuthStatus.codeSent,
      verificationId: verificationId,
      resendToken: resendToken,
    );
  }

  void _onCodeAutoRetrievalTimeout(String verificationId) {
    if (kDebugMode) debugPrint('⏰ Auto-retrieval timeout');
  }
}
