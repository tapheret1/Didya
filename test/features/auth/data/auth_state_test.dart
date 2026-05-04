import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/auth/data/auth_state.dart';

void main() {
  group('AuthStatus', () {
    test('has all expected values', () {
      expect(
        AuthStatus.values,
        containsAll([
          AuthStatus.initial,
          AuthStatus.phoneInputting,
          AuthStatus.codeSending,
          AuthStatus.codeSent,
          AuthStatus.codeVerifying,
          AuthStatus.registering,
          AuthStatus.loggingIn,
          AuthStatus.authenticated,
          AuthStatus.error,
        ]),
      );
    });
  });

  group('AuthState', () {
    test('default constructor has expected defaults', () {
      const state = AuthState();
      expect(state.status, AuthStatus.initial);
      expect(state.user, isNull);
      expect(state.phoneNumber, isNull);
      expect(state.countryCode, isNull);
      expect(state.verificationId, isNull);
      expect(state.resendToken, isNull);
      expect(state.errorMessage, isNull);
    });

    test('isLoading is true for loading states', () {
      const loadingStatuses = [
        AuthStatus.codeSending,
        AuthStatus.codeVerifying,
        AuthStatus.registering,
        AuthStatus.loggingIn,
      ];
      for (final status in loadingStatuses) {
        final state = AuthState(status: status);
        expect(
          state.isLoading,
          isTrue,
          reason: '$status should be a loading state',
        );
      }
    });

    test('isLoading is false for non-loading states', () {
      const nonLoadingStatuses = [
        AuthStatus.initial,
        AuthStatus.phoneInputting,
        AuthStatus.codeSent,
        AuthStatus.authenticated,
        AuthStatus.error,
      ];
      for (final status in nonLoadingStatuses) {
        final state = AuthState(status: status);
        expect(
          state.isLoading,
          isFalse,
          reason: '$status should not be a loading state',
        );
      }
    });

    test('isAuthenticated requires authenticated status AND user', () {
      const noUser = AuthState(status: AuthStatus.authenticated);
      expect(
        noUser.isAuthenticated,
        isFalse,
        reason: 'Should be false when user is null',
      );

      const notAuth = AuthState(status: AuthStatus.initial);
      expect(
        notAuth.isAuthenticated,
        isFalse,
        reason: 'Should be false when status is not authenticated',
      );
    });

    test('copyWith preserves unchanged fields', () {
      const original = AuthState(
        status: AuthStatus.codeSent,
        phoneNumber: '+84123456789',
        countryCode: 'VN',
        verificationId: 'verify123',
        resendToken: 42,
      );
      final copied = original.copyWith(status: AuthStatus.codeVerifying);
      expect(copied.status, AuthStatus.codeVerifying);
      expect(copied.phoneNumber, '+84123456789');
      expect(copied.countryCode, 'VN');
      expect(copied.verificationId, 'verify123');
      expect(copied.resendToken, 42);
    });

    test('copyWith errorMessage is always replaced (can be set to null)', () {
      final withError = const AuthState().copyWith(errorMessage: 'oops');
      expect(withError.errorMessage, 'oops');

      final cleared = withError.copyWith();
      // errorMessage becomes null when not passed (default parameter)
      expect(cleared.errorMessage, isNull);
    });

    test('Equatable props work correctly', () {
      const a = AuthState(status: AuthStatus.initial, phoneNumber: '123');
      const b = AuthState(status: AuthStatus.initial, phoneNumber: '123');
      const c = AuthState(status: AuthStatus.initial, phoneNumber: '999');

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });
}
