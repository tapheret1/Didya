import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/auth_state.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/password_validator.dart';

/// Create Password Screen — Set password after OTP verification
class CreatePasswordScreen extends ConsumerStatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  ConsumerState<CreatePasswordScreen> createState() =>
      _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends ConsumerState<CreatePasswordScreen> {
  AppStrings get s => S(ref);
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nameController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool get _passwordsMatch =>
      _passwordController.text == _confirmController.text;

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      PasswordValidator.isValid(_passwordController.text) &&
      _passwordsMatch;

  String? get _passwordError {
    if (_passwordController.text.isEmpty) return null;
    final error = PasswordValidator.validate(_passwordController.text);
    if (error != null) return error;
    if (_confirmController.text.isNotEmpty && !_passwordsMatch) {
      return SG.passwordMismatch;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;

    HapticFeedback.mediumImpact();
    final controller = ref.read(authControllerProvider.notifier);
    final success = await controller.completeRegistration(
      password: _passwordController.text,
      displayName: _nameController.text.trim(),
    );

    if (success && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.registering;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              Text(
                s.createAccount,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.s),

              Text(
                s.enterNameAndPassword,
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Display name input
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  border: Border.all(color: AppColors.divider),
                ),
                child: TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  style: AppTypography.headlineLarge.copyWith(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: s.hintDisplayName,
                    hintStyle: AppTypography.headlineLarge.copyWith(
                      fontSize: 18,
                      color: AppColors.textTertiary,
                    ),
                    prefixIcon: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.textTertiary,
                      size: 22,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.m,
                      vertical: AppSpacing.m,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),

              const SizedBox(height: AppSpacing.m),

              // Password input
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
                    hintText: s.hintPassword,
                    hintStyle: AppTypography.headlineLarge.copyWith(
                      fontSize: 18,
                      color: AppColors.textTertiary,
                    ),
                    prefixIcon: Icon(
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
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.m,
                      vertical: AppSpacing.m,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),

              const SizedBox(height: AppSpacing.m),

              // Confirm password input
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  border: Border.all(
                    color:
                        _confirmController.text.isNotEmpty && !_passwordsMatch
                            ? AppColors.urgent
                            : AppColors.divider,
                  ),
                ),
                child: TextField(
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  style: AppTypography.headlineLarge.copyWith(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: s.hintConfirmPassword,
                    hintStyle: AppTypography.headlineLarge.copyWith(
                      fontSize: 18,
                      color: AppColors.textTertiary,
                    ),
                    prefixIcon: Icon(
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
                      onPressed: () {
                        setState(() => _obscureConfirm = !_obscureConfirm);
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.m,
                      vertical: AppSpacing.m,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),

              // Password error
              if (_passwordError != null) ...[
                const SizedBox(height: AppSpacing.s),
                Text(
                  _passwordError!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.urgent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              // Auth error
              if (authState.errorMessage != null) ...[
                SizedBox(height: AppSpacing.m),
                Text(
                  authState.errorMessage!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.urgent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              Spacer(),

              // Submit button
              SizedBox(
                height: AppSizing.minTouchTarget,
                child: ElevatedButton(
                  onPressed: (_canSubmit && !isLoading) ? _submit : null,
                  child:
                      isLoading
                          ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.textOnPrimary,
                            ),
                          )
                          : Text(SG.completeRegistration),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
