import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../data/auth_controller.dart';
import '../../data/auth_repository.dart';
import '../../data/auth_state.dart';

/// Country model for the picker
class _Country {
  final String flag;
  final String name;
  final String code;
  final String hint;

  const _Country({
    required this.flag,
    required this.name,
    required this.code,
    required this.hint,
  });
}

/// All supported countries
const _countries = [
  _Country(flag: '🇻🇳', name: 'Việt Nam', code: '+84', hint: '09x xxx xxxx'),
  _Country(
    flag: '🇺🇸',
    name: 'United States',
    code: '+1',
    hint: '(201) 555-0123',
  ),
  _Country(
    flag: '🇬🇧',
    name: 'United Kingdom',
    code: '+44',
    hint: '7911 123456',
  ),
  _Country(flag: '🇯🇵', name: 'Japan', code: '+81', hint: '90-1234-5678'),
  _Country(
    flag: '🇰🇷',
    name: 'South Korea',
    code: '+82',
    hint: '10-1234-5678',
  ),
  _Country(flag: '🇨🇳', name: 'China', code: '+86', hint: '131 2345 6789'),
  _Country(flag: '🇹🇭', name: 'Thailand', code: '+66', hint: '81 234 5678'),
  _Country(flag: '🇸🇬', name: 'Singapore', code: '+65', hint: '8123 4567'),
  _Country(flag: '🇲🇾', name: 'Malaysia', code: '+60', hint: '12-345 6789'),
  _Country(flag: '🇮🇩', name: 'Indonesia', code: '+62', hint: '812-345-6789'),
  _Country(
    flag: '🇵🇭',
    name: 'Philippines',
    code: '+63',
    hint: '917 123 4567',
  ),
  _Country(flag: '🇮🇳', name: 'India', code: '+91', hint: '98765 43210'),
  _Country(flag: '🇦🇺', name: 'Australia', code: '+61', hint: '412 345 678'),
  _Country(flag: '🇩🇪', name: 'Germany', code: '+49', hint: '151 23456789'),
  _Country(flag: '🇫🇷', name: 'France', code: '+33', hint: '6 12 34 56 78'),
  _Country(flag: '🇧🇷', name: 'Brazil', code: '+55', hint: '11 91234-5678'),
  _Country(flag: '🇨🇦', name: 'Canada', code: '+1', hint: '(204) 555-0123'),
  _Country(flag: '🇲🇽', name: 'Mexico', code: '+52', hint: '55 1234 5678'),
  _Country(flag: '🇷🇺', name: 'Russia', code: '+7', hint: '912 345-67-89'),
  _Country(flag: '🇹🇼', name: 'Taiwan', code: '+886', hint: '912 345 678'),
  _Country(flag: '🇭🇰', name: 'Hong Kong', code: '+852', hint: '5123 4567'),
];

/// Login Screen — Enter phone number + password
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  AppStrings get s => S(ref);
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPhoneValid = false;
  bool _obscurePassword = true;
  _Country _selectedCountry = _countries[0]; // Default: Vietnam

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPhoneChanged(String value) {
    setState(() {
      _isPhoneValid = AuthRepository.isValidPhoneNumber(
        value,
        countryCode: _selectedCountry.code,
      );
    });
  }

  // For login: only require phone valid + non-empty password
  // Strong password policy is enforced during registration, not login
  bool get _canSubmit => _isPhoneValid && _passwordController.text.isNotEmpty;

  Future<void> _login() async {
    if (!_canSubmit) return;

    HapticFeedback.mediumImpact();
    final controller = ref.read(authControllerProvider.notifier);
    final success = await controller.login(
      phone: _phoneController.text,
      password: _passwordController.text,
      countryCode: _selectedCountry.code,
    );

    if (success && mounted) {
      context.go('/home');
    }
  }

  void _showCountryPicker() {
    HapticFeedback.lightImpact();
    final s = S(ref);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder:
          (context) => _CountryPickerSheet(
            countries: _countries,
            selected: _selectedCountry,
            title: s.selectCountry,
            searchHint: s.searchCountry,
            onSelect: (country) {
              setState(() => _selectedCountry = country);
              _onPhoneChanged(_phoneController.text);
              Navigator.pop(context);
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.loggingIn;
    final s = S(ref);

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xxl),

              // Header — logo
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/icons/app_icon.png',
                        width: 36,
                        height: 36,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('Didya', style: AppTypography.headlineMedium),
                    Text(
                      '•',
                      style: AppTypography.headlineMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Title
              Text(
                s.loginTitle,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.s),

              Text(
                s.loginSubtitle,
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Phone input with country picker
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  border: Border.all(
                    color:
                        _isPhoneValid ? AppColors.primary : AppColors.divider,
                    width: _isPhoneValid ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Country code button with flag
                    Semantics(
                      button: true,
                      label: 'Select country code',
                      child: GestureDetector(
                        onTap: _showCountryPicker,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.m,
                            vertical: AppSpacing.m,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedCountry.flag,
                                style: const TextStyle(fontSize: 22),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _selectedCountry.code,
                                style: AppTypography.headlineLarge.copyWith(
                                  fontSize: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.textTertiary,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 30, color: AppColors.divider),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: AppTypography.headlineLarge.copyWith(
                          fontSize: 20,
                        ),
                        decoration: InputDecoration(
                          hintText: _selectedCountry.hint,
                          hintStyle: AppTypography.headlineLarge.copyWith(
                            fontSize: 20,
                            color: AppColors.textTertiary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.m,
                            vertical: AppSpacing.m,
                          ),
                        ),
                        onChanged: _onPhoneChanged,
                      ),
                    ),
                  ],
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
                    hintText: s.password,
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

              const SizedBox(height: AppSpacing.s),

              // Forgot password link
              Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  button: true,
                  label: s.forgotPassword,
                  child: GestureDetector(
                    onTap: () => context.push('/forgot-password'),
                    child: Text(
                      s.forgotPassword,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Error message
              if (authState.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.m),
                Text(
                  authState.errorMessage!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.urgent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: AppSpacing.xl),

              // Register link
              Center(
                child: Semantics(
                  button: true,
                  label: s.register,
                  child: GestureDetector(
                    onTap: () {
                      ref.read(authControllerProvider.notifier).reset();
                      context.go('/phone');
                    },
                    child: RichText(
                      text: TextSpan(
                        style: AppTypography.bodyMedium,
                        children: [
                          TextSpan(text: s.noAccount),
                          TextSpan(
                            text: s.register,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl * 2),

              // Login button
              SizedBox(
                height: AppSizing.minTouchTarget,
                child: ElevatedButton(
                  onPressed: (_canSubmit && !isLoading) ? _login : null,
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
                          : Text(s.loginButton),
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

// ─── Country Picker Bottom Sheet (shared) ───
class _CountryPickerSheet extends StatefulWidget {
  final List<_Country> countries;
  final _Country selected;
  final String title;
  final String searchHint;
  final ValueChanged<_Country> onSelect;

  const _CountryPickerSheet({
    required this.countries,
    required this.selected,
    required this.title,
    required this.searchHint,
    required this.onSelect,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  late List<_Country> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.countries;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filtered = widget.countries;
      } else {
        final q = query.toLowerCase();
        _filtered =
            widget.countries
                .where(
                  (c) => c.name.toLowerCase().contains(q) || c.code.contains(q),
                )
                .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.85,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: _onSearch,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final country = _filtered[index];
                  final isSelected =
                      country.code == widget.selected.code &&
                      country.name == widget.selected.name;
                  return ListTile(
                    onTap: () => widget.onSelect(country),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isSelected,
                    selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(
                      country.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: Text(
                      country.code,
                      style: AppTypography.bodyMedium.copyWith(
                        color:
                            isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
