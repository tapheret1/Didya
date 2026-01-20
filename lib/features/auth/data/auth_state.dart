import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Authentication states for auth flow
enum AuthStatus {
  initial,
  phoneInputting,
  codeSending,
  codeSent,
  codeVerifying,
  registering,
  loggingIn,
  authenticated,
  error,
}

/// Auth state with all necessary data
class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final String? phoneNumber;
  final String? countryCode;
  final String? verificationId;
  final int? resendToken;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.phoneNumber,
    this.countryCode,
    this.verificationId,
    this.resendToken,
    this.errorMessage,
  });

  bool get isLoading =>
      status == AuthStatus.codeSending ||
      status == AuthStatus.codeVerifying ||
      status == AuthStatus.registering ||
      status == AuthStatus.loggingIn;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? phoneNumber,
    String? countryCode,
    String? verificationId,
    int? resendToken,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user?.uid,
    phoneNumber,
    countryCode,
    verificationId,
    resendToken,
    errorMessage,
  ];
}
