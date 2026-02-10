import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Open-source licenses screen — wraps Flutter's built-in LicensePage
/// with the app's design system.
class OpenSourceLicensesScreen extends StatelessWidget {
  const OpenSourceLicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        cardColor: AppColors.surface,
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: Colors.white70,
          displayColor: Colors.white,
        ),
      ),
      child: const LicensePage(
        applicationName: 'Didya',
        applicationVersion: '1.0.1',
        applicationIcon: Padding(
          padding: EdgeInsets.all(16),
          child: Icon(
            Icons.favorite_rounded,
            size: 48,
            color: AppColors.primary,
          ),
        ),
        applicationLegalese: '© 2026 Peganyx. All rights reserved.',
      ),
    );
  }
}
