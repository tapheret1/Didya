import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/auth_state.dart';
import '../../../../core/l10n/app_strings.dart';

/// OTP Screen - Verify 6-digit OTP code with Firebase Auth
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  AppStrings get s => S(ref);
  final List<String> _otpDigits = ['', '', '', '', '', ''];
  int _activeIndex = 0;
  int _resendSeconds = 30;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendSeconds = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  void _onKeyPress(String key) {
    final authState = ref.read(authControllerProvider);
    if (authState.isLoading) return;

    HapticFeedback.lightImpact();

    if (key == 'back') {
      if (_activeIndex > 0 && _otpDigits[_activeIndex].isEmpty) {
        _activeIndex--;
      }
      if (_otpDigits[_activeIndex].isNotEmpty) {
        setState(() => _otpDigits[_activeIndex] = '');
      }
    } else if (key == 'emoji') {
      // Future: emoji picker
    } else {
      if (_activeIndex < 6) {
        setState(() {
          _otpDigits[_activeIndex] = key;
          if (_activeIndex < 5) _activeIndex++;
        });

        if (_otpDigits.every((d) => d.isNotEmpty)) {
          _verifyOtp();
        }
      }
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpDigits.join();

    final controller = ref.read(authControllerProvider.notifier);
    final success = await controller.verifyOtp(code);

    if (success && mounted) {
      context.go('/create-password');
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _resendOtp() {
    if (_resendSeconds == 0) {
      HapticFeedback.mediumImpact();
      ref.read(authControllerProvider.notifier).resendOtp();
      setState(() {
        _otpDigits.fillRange(0, 6, '');
        _activeIndex = 0;
      });
      _startResendTimer();
    }
  }

  void _showHelpDialog() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  s.otpGuideTitle,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                _helpItem(
                  Icons.sms,
                  SG.otpSentSms,
                ),
                SizedBox(height: 12),
                _helpItem(
                  Icons.timer,
                  'Mã có hiệu lực trong 5 phút. Nếu hết hạn, nhấn SG.resend.',
                ),
                SizedBox(height: 12),
                _helpItem(
                  Icons.help_outline,
                  SG.otpNotReceived,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textOnPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(s.understood,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
  }

  Widget _helpItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: AppTypography.bodyMedium)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallPhone = size.width < 360;
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isSmallPhone),
            SizedBox(height: isSmallPhone ? AppSpacing.l : AppSpacing.xl),
            _buildPhoneSection(authState, isSmallPhone),
            SizedBox(height: isSmallPhone ? AppSpacing.m : AppSpacing.l),
            _buildOtpBoxes(authState, isSmallPhone),
            const SizedBox(height: AppSpacing.m),
            _buildStateIndicator(authState),
            const SizedBox(height: AppSpacing.m),
            _buildResendRow(authState),
            const Spacer(),
            _buildNumpad(authState, isSmallPhone),
            SizedBox(height: isSmallPhone ? AppSpacing.s : AppSpacing.m),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isSmallPhone) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.s,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.go('/phone'),
            iconSize: AppSizing.iconM,
            constraints: BoxConstraints(
              minWidth: AppSizing.minTouchTarget,
              minHeight: AppSizing.minTouchTarget,
            ),
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Didya',
                  style: AppTypography.headlineMedium.copyWith(
                    fontSize: isSmallPhone ? 20 : 22,
                  ),
                ),
                Text(
                  '•',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.primary,
                    fontSize: isSmallPhone ? 20 : 22,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showHelpDialog(),
            constraints: BoxConstraints(
              minWidth: AppSizing.minTouchTarget,
              minHeight: AppSizing.minTouchTarget,
            ),
            icon: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.textSecondary, width: 1.5),
              ),
              child: Center(
                child: Text(
                  '?',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneSection(AuthState authState, bool isSmallPhone) {
    final phone = authState.phoneNumber ?? '0xx xxx xxxx';

    return Column(
      children: [
        Text(SG.verifyPhoneTitle, style: AppTypography.labelMedium),
        const SizedBox(height: AppSpacing.s),
        Text(
          _formatDisplayPhone(phone),
          style: AppTypography.headlineLarge.copyWith(
            fontSize: isSmallPhone ? 24 : 28,
          ),
        ),
        SizedBox(height: isSmallPhone ? AppSpacing.l : AppSpacing.xl),
        Text(
          s.enterOtp,
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontSize: isSmallPhone ? 20 : 22,
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Text('Mình sẽ nhắn mã code liền nè', style: AppTypography.bodyMedium),
      ],
    );
  }

  String _formatDisplayPhone(String phone) {
    final clean = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (clean.length >= 10) {
      return '${clean.substring(0, 3)} ${clean.substring(3, 6)} ${clean.substring(6)}';
    }
    return phone;
  }

  Widget _buildOtpBoxes(AuthState authState, bool isSmallPhone) {
    final boxWidth = isSmallPhone ? 42.0 : 48.0;
    final boxHeight = isSmallPhone ? 52.0 : 56.0;
    final gap = isSmallPhone ? 6.0 : 8.0;

    final isError = authState.status == AuthStatus.error;
    final isSuccess = authState.status == AuthStatus.authenticated;
    final isLoading = authState.status == AuthStatus.codeVerifying;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (index) {
          final isActive =
              index == _activeIndex && !isError && !isSuccess && !isLoading;
          final isFilled = _otpDigits[index].isNotEmpty;
          final isCompleted =
              index < _activeIndex || (index == _activeIndex && isFilled);

          Color borderColor;
          if (isSuccess) {
            borderColor = AppColors.success;
          } else if (isError) {
            borderColor = AppColors.urgent;
          } else if (isActive) {
            borderColor = AppColors.primary;
          } else if (isFilled) {
            borderColor = AppColors.primary.withValues(alpha: 0.5);
          } else {
            borderColor = AppColors.divider;
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: gap / 2),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: AppAnimation.fast,
                  width: boxWidth,
                  height: boxHeight,
                  decoration: BoxDecoration(
                    color: isFilled ? AppColors.surface : AppColors.background,
                    border: Border.all(
                      color: borderColor,
                      width: isActive ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.otpBox),
                  ),
                  child: Center(
                    child:
                        isLoading && index == 5 && isFilled
                            ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                            : isFilled
                            ? Text(
                              _otpDigits[index],
                              style: AppTypography.otpInput.copyWith(
                                fontSize: isSmallPhone ? 24 : 28,
                              ),
                            )
                            : isActive
                            ? const _CursorBlink()
                            : null,
                  ),
                ),
                const SizedBox(height: 8),
                if (isCompleted && !isError)
                  Icon(
                    Icons.check_circle,
                    color: isSuccess ? AppColors.success : AppColors.primary,
                    size: 18,
                  )
                else
                  const SizedBox(height: 18),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStateIndicator(AuthState authState) {
    if (authState.status == AuthStatus.error &&
        authState.errorMessage != null) {
      return AnimatedOpacity(
        opacity: 1.0,
        duration: AppAnimation.fast,
        child: Text(
          authState.errorMessage!,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.urgent),
        ),
      );
    }
    if (authState.status == AuthStatus.codeVerifying) {
      return Text(
        s.verifying,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      );
    }
    return const SizedBox(height: 20);
  }

  Widget _buildResendRow(AuthState authState) {
    final canResend = _resendSeconds == 0 && !authState.isLoading;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(SG.notReceivedPrefix, style: AppTypography.bodyMedium),
        GestureDetector(
          onTap: canResend ? _resendOtp : null,
          child: Text(
            _resendSeconds > 0 ? 'Gửi lại (${_resendSeconds}s)' : s.resend,
            style: AppTypography.resendLink.copyWith(
              color: canResend ? AppColors.primary : AppColors.textTertiary,
              decoration: canResend ? TextDecoration.underline : null,
              decorationColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumpad(AuthState authState, bool isSmallPhone) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.l),
      decoration: BoxDecoration(
        color: AppColors.numpadBg.withValues(alpha: 0.5),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.numpadTop),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: AppSpacing.l),
          _buildNumpadRow(['1', '2', '3'], authState, isSmallPhone),
          _buildNumpadRow(['4', '5', '6'], authState, isSmallPhone),
          _buildNumpadRow(['7', '8', '9'], authState, isSmallPhone),
          _buildNumpadRow(['emoji', '0', 'back'], authState, isSmallPhone),
        ],
      ),
    );
  }

  Widget _buildNumpadRow(
    List<String> keys,
    AuthState authState,
    bool isSmallPhone,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 6 : 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children:
            keys
                .map((k) => _buildNumpadKey(k, authState, isSmallPhone))
                .toList(),
      ),
    );
  }

  Widget _buildNumpadKey(String key, AuthState authState, bool isSmallPhone) {
    final keyWidth = isSmallPhone ? 70.0 : AppSizing.numpadKeyWidth;
    final keyHeight = isSmallPhone ? 50.0 : AppSizing.numpadKeyHeight;
    final isDisabled = authState.isLoading;

    Widget child;
    if (key == 'emoji') {
      child = Icon(
        Icons.emoji_emotions_outlined,
        color:
            isDisabled
                ? AppColors.textTertiary.withValues(alpha: 0.5)
                : AppColors.textTertiary,
        size: isSmallPhone ? 24 : 28,
      );
    } else if (key == 'back') {
      child = Icon(
        Icons.backspace_outlined,
        color:
            isDisabled
                ? AppColors.textTertiary.withValues(alpha: 0.5)
                : AppColors.textTertiary,
        size: isSmallPhone ? 24 : 28,
      );
    } else {
      child = Text(
        key,
        style: AppTypography.numpad.copyWith(
          fontSize: isSmallPhone ? 24 : 28,
          color:
              isDisabled ? AppColors.textPrimary.withValues(alpha: 0.5) : null,
        ),
      );
    }

    return GestureDetector(
      onTap: isDisabled ? null : () => _onKeyPress(key),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: keyWidth,
        height: keyHeight,
        child: Center(child: child),
      ),
    );
  }
}

/// Blinking cursor
class _CursorBlink extends StatefulWidget {
  const _CursorBlink();

  @override
  State<_CursorBlink> createState() => _CursorBlinkState();
}

class _CursorBlinkState extends State<_CursorBlink>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimation.cursorBlink,
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(width: 2, height: 28, color: AppColors.primary),
    );
  }
}
