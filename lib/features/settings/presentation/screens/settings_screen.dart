import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../auth/data/auth_controller.dart';

/// Settings Screen - Cài đặt ứng dụng
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Settings state
  bool _notificationsEnabled = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final notifStatus = await Permission.notification.status;
    if (mounted) {
      setState(() {
        _notificationsEnabled = notifStatus.isGranted;
        _soundEnabled = prefs.getBool('setting_sound') ?? true;
        _vibrationEnabled = prefs.getBool('setting_vibration') ?? true;
      });
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  Future<void> _toggleNotifications(bool enable) async {
    if (enable) {
      // Request system notification permission
      final status = await Permission.notification.request();
      if (mounted) {
        if (status.isGranted) {
          setState(() => _notificationsEnabled = true);
          AppSnackbar.showSuccess(context, S(ref).notifEnabled);
        } else if (status.isPermanentlyDenied) {
          AppSnackbar.showInfo(context, S(ref).notifSettingsGuide);
          openAppSettings();
        } else {
          setState(() => _notificationsEnabled = false);
          AppSnackbar.showError(context, S(ref).notifCannotEnable);
        }
      }
    } else {
      AppSnackbar.showInfo(context, S(ref).notifDisableGuide);
      openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref);
    final currentLang = ref.watch(appLanguageProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          s.settings,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            title: s.sectionNotifications,
            children: [
              _buildSwitchTile(
                icon: Icons.notifications_active,
                title: s.notificationTitle,
                subtitle: s.notificationSubtitle,
                value: _notificationsEnabled,
                onChanged: _toggleNotifications,
              ),
              _buildSwitchTile(
                icon: Icons.volume_up,
                title: s.soundTitle,
                subtitle: s.soundSubtitle,
                value: _soundEnabled,
                onChanged: (v) {
                  setState(() => _soundEnabled = v);
                  _saveSetting('setting_sound', v);
                },
              ),
              _buildSwitchTile(
                icon: Icons.vibration,
                title: s.vibrationTitle,
                subtitle: s.vibrationSubtitle,
                value: _vibrationEnabled,
                onChanged: (v) {
                  setState(() => _vibrationEnabled = v);
                  _saveSetting('setting_vibration', v);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            title: s.sectionAccount,
            children: [
              _buildActionTile(
                icon: Icons.person_outline,
                title: s.editProfile,
                subtitle: s.editProfileSub,
                onTap: () => context.push('/edit-profile'),
              ),
              _buildActionTile(
                icon: Icons.qr_code,
                title: s.inviteCode,
                subtitle: s.inviteCodeSub,
                onTap: () => context.push('/connect-friend'),
              ),
              _buildActionTile(
                icon: Icons.block,
                title: s.blockedList,
                subtitle: s.blockedListSub,
                onTap: () => _showBlockedList(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            title: s.sectionApp,
            children: [
              // Language switcher
              ListTile(
                leading: const Icon(Icons.language, color: AppColors.primary),
                title: Text(
                  s.language,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  currentLang == AppLanguage.vi
                      ? '🇻🇳 Tiếng Việt'
                      : '🇺🇸 English',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      final next =
                          currentLang == AppLanguage.vi
                              ? AppLanguage.en
                              : AppLanguage.vi;
                      ref.read(appLanguageProvider.notifier).setLanguage(next);
                    },
                    child: Text(
                      currentLang == AppLanguage.vi ? 'EN' : 'VI',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              _buildActionTile(
                icon: Icons.workspace_premium_rounded,
                title: s.premium,
                subtitle: s.premiumSub,
                color: AppColors.primary,
                onTap: () => context.push('/premium'),
              ),
              _buildActionTile(
                icon: Icons.bar_chart_rounded,
                title: s.stats,
                subtitle: s.statsSub,
                onTap: () async {
                  final nav = GoRouter.of(context);
                  final allowed = await showPremiumGate(
                    context,
                    ref,
                    feature: s.stats,
                  );
                  if (allowed && mounted) nav.push('/stats');
                },
              ),
              _buildActionTile(
                icon: Icons.widgets_outlined,
                title: s.widgetSettings,
                subtitle: s.widgetSettingsSub,
                onTap: () => context.push('/widget-guide'),
              ),
              _buildActionTile(
                icon: Icons.storage,
                title: s.clearCache,
                subtitle: s.clearCacheSub,
                onTap: () => _clearCache(),
              ),
              _buildActionTile(
                icon: Icons.privacy_tip_outlined,
                title: s.privacyPolicy,
                subtitle: s.privacyPolicySub,
                onTap: () => context.push('/privacy-policy'),
              ),
              _buildActionTile(
                icon: Icons.description_outlined,
                title: s.termsOfService,
                subtitle: s.termsOfServiceSub,
                onTap: () => context.push('/terms-of-service'),
              ),
              _buildActionTile(
                icon: Icons.source_outlined,
                title: s.openSourceLicenses,
                subtitle: s.openSourceLicensesSub,
                onTap: () => context.push('/licenses'),
              ),
              _buildActionTile(
                icon: Icons.info_outline,
                title: s.aboutApp,
                subtitle: 'v1.0.1',
                onTap: () => _showAboutDialog(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            title: s.sectionDanger,
            children: [
              _buildActionTile(
                icon: Icons.logout,
                title: s.logout,
                subtitle: s.logoutSub,
                color: Colors.orange,
                onTap: () => _confirmLogout(),
              ),
              _buildActionTile(
                icon: Icons.delete_forever,
                title: s.deleteAccount,
                subtitle: s.deleteAccountSub,
                color: AppColors.urgent,
                onTap: () => _confirmDeleteAccount(),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.6),
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(title, style: TextStyle(color: color ?? Colors.white)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.6),
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Colors.white.withValues(alpha: 0.3),
      ),
      onTap: onTap,
    );
  }

  void _showSnackbar(String message) {
    AppSnackbar.showInfo(context, message);
  }

  void _clearCache() {
    _showSnackbar(S(ref).cacheCleared);
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text('Didya', style: TextStyle(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(SG.versionLabel, style: TextStyle(color: Colors.white70)),
                SizedBox(height: 8),
                Text(
                  '${SG.aboutDescLines} ${SG.aboutSendTask}',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 16),
                Text('© 2026 Peganyx', style: TextStyle(color: Colors.white54)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  SG.closeBtn,
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }

  void _confirmLogout() {
    final s = S(ref);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(
              s.logoutConfirmTitle,
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              s.logoutConfirmMsg,
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  s.cancel,
                  style: const TextStyle(color: Colors.white54),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final router = GoRouter.of(this.context);
                  Navigator.pop(context);
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (mounted) router.go('/login');
                },
                child: Text(
                  s.logout,
                  style: const TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),
    );
  }

  void _confirmDeleteAccount() {
    final s = S(ref);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(
              s.deleteConfirmTitle,
              style: const TextStyle(color: AppColors.urgent),
            ),
            content: Text(
              s.deleteConfirmMsg,
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  s.cancel,
                  style: const TextStyle(color: Colors.white54),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  AppSnackbar.showInfo(context, 'Coming soon...');
                },
                child: Text(
                  s.delete,
                  style: TextStyle(color: AppColors.urgent),
                ),
              ),
            ],
          ),
    );
  }

  void _showBlockedList() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.block, color: AppColors.textSecondary, size: 24),
                SizedBox(width: 10),
                Text(
                  SG.blockedList,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16),
                Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                  size: 48,
                ),
                SizedBox(height: 12),
                Text(
                  SG.noBlockedUsers,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  SG.noBlockedUsersDesc,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  SG.closeBtn,
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }
}
