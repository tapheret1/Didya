import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/password_validator.dart';
import '../../data/auth_repository.dart';

/// Forgot Password Screen — 3 steps: Phone → OTP → New Password
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  // Step: 0 = phone, 1 = OTP, 2 = new password
  int _step = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Phone step
  final _phoneController = TextEditingController();
  final String _countryCode = '+84';

  // OTP step
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocuses = List.generate(6, (_) => FocusNode());
  String? _verificationId;

  // Password step
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocuses) {
      f.dispose();
    }
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  AppStrings get s => S(ref);

  String get _fullPhone {
    final phone = _phoneController.text.trim();
    return AuthRepository.formatToE164(phone, countryCode: _countryCode);
  }

  bool get _isPhoneValid => AuthRepository.isValidPhoneNumber(
    _phoneController.text,
    countryCode: _countryCode,
  );

  // ─── Step 1: Send OTP ───
  Future<void> _sendOtp() async {
    if (!_isPhoneValid) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // V-06: Removed isPhoneRegistered check — don't reveal which phones are registered
    // If phone isn't registered, Firebase simply won't send an OTP

    // Send OTP
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.verifyPhoneNumber(
      phoneNumber: _fullPhone,
      onVerificationCompleted: (_) {},
      onVerificationFailed: (e) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.message ?? 'Verification failed';
        });
      },
      onCodeSent: (verificationId, resendToken) {
        setState(() {
          _verificationId = verificationId;
          _isLoading = false;
          _step = 1;
        });
      },
      onCodeAutoRetrievalTimeout: (id) {
        _verificationId = id;
      },
    );
  }

  // ─── Step 2: Verify OTP ───
  Future<void> _verifyOtp() async {
    final code = _otpControllers.map((c) => c.text).join();
    if (code.length < 6 || _verificationId == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      setState(() {
        _isLoading = false;
        _step = 2;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Invalid OTP code';
      });
    }
  }

  // ─── Step 3: Reset Password ───
  Future<void> _resetPassword() async {
    final pw = _passwordController.text;
    final confirm = _confirmController.text;

    if (!PasswordValidator.isValid(pw)) {
      setState(() => _errorMessage = PasswordValidator.validate(pw));
      return;
    }
    if (pw != confirm) {
      setState(() => _errorMessage = s.passwordMismatch);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update the password
        await user.updatePassword(pw);
        // Also update the email/password credential
        final email = AuthRepository.phoneToEmail(_fullPhone);
        try {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: pw,
          );
        } catch (_) {}
      }
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.passwordResetSuccess),
            backgroundColor: const Color(0xFF2ECC71),
          ),
        );
        context.go('/login');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () {
            if (_step > 0) {
              setState(() {
                _step--;
                _errorMessage = null;
              });
            } else {
              context.go('/login');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step indicator
              _buildStepIndicator(),
              const SizedBox(height: 32),

              // Title
              Text(
                s.forgotPasswordTitle,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _stepSubtitle,
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Step content
              if (_step == 0) _buildPhoneStep(),
              if (_step == 1) _buildOtpStep(),
              if (_step == 2) _buildPasswordStep(),

              // Error
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.urgent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: 32),

              // CTA button
              SizedBox(
                height: AppSizing.minTouchTarget,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _onCtaPressed,
                  child:
                      _isLoading
                          ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.textOnPrimary,
                            ),
                          )
                          : Text(_ctaLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _stepSubtitle {
    switch (_step) {
      case 0:
        return s.forgotPasswordSubtitle;
      case 1:
        return 'Enter the 6-digit code sent to $_fullPhone';
      case 2:
        return 'Choose a new password for your account';
      default:
        return '';
    }
  }

  String get _ctaLabel {
    switch (_step) {
      case 0:
        return s.continueText;
      case 1:
        return s.confirm;
      case 2:
        return s.resetPasswordButton;
      default:
        return '';
    }
  }

  VoidCallback? get _onCtaPressed {
    switch (_step) {
      case 0:
        return _isPhoneValid ? _sendOtp : null;
      case 1:
        final code = _otpControllers.map((c) => c.text).join();
        return code.length == 6 ? _verifyOtp : null;
      case 2:
        return PasswordValidator.isValid(_passwordController.text)
            ? _resetPassword
            : null;
      default:
        return null;
    }
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final isActive = i <= _step;
        return Row(
          children: [
            Container(
              width: i == _step ? 28 : 10,
              height: 10,
              decoration: BoxDecoration(
                color:
                    isActive
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            if (i < 2) const SizedBox(width: 8),
          ],
        );
      }),
    );
  }

  Widget _buildPhoneStep() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(
          color: _isPhoneValid ? AppColors.primary : AppColors.divider,
          width: _isPhoneValid ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _countryCode,
              style: AppTypography.headlineLarge.copyWith(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(width: 1, height: 30, color: AppColors.divider),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: AppTypography.headlineLarge.copyWith(fontSize: 20),
              decoration: InputDecoration(
                hintText: '09x xxx xxxx',
                hintStyle: AppTypography.headlineLarge.copyWith(
                  fontSize: 20,
                  color: AppColors.textTertiary,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) {
        return Container(
          width: 48,
          height: 56,
          margin: EdgeInsets.only(right: i < 5 ? 8 : 0),
          child: TextField(
            controller: _otpControllers[i],
            focusNode: _otpFocuses[i],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: AppTypography.headlineLarge.copyWith(fontSize: 22),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              if (value.isNotEmpty && i < 5) {
                _otpFocuses[i + 1].requestFocus();
              }
              setState(() {});
            },
          ),
        );
      }),
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      children: [
        // New password
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.m),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: AppTypography.headlineLarge.copyWith(fontSize: 18),
            decoration: InputDecoration(
              hintText: s.newPassword,
              hintStyle: AppTypography.headlineLarge.copyWith(
                fontSize: 18,
                color: AppColors.textTertiary,
              ),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.textTertiary,
                size: 22,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                onPressed:
                    () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s.newPasswordHint,
          style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
        ),
        const SizedBox(height: 16),

        // Confirm password
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.m),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: _confirmController,
            obscureText: _obscureConfirm,
            style: AppTypography.headlineLarge.copyWith(fontSize: 18),
            decoration: InputDecoration(
              hintText: s.confirmPassword,
              hintStyle: AppTypography.headlineLarge.copyWith(
                fontSize: 18,
                color: AppColors.textTertiary,
              ),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.textTertiary,
                size: 22,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                onPressed:
                    () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}
