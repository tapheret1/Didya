import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Privacy Policy screen — required by Google Play.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Didya — Privacy Policy'),
            _paragraph('Last updated: February 19, 2026'),
            const SizedBox(height: 16),

            _sectionTitle('1. Information We Collect'),
            _paragraph(
              'We collect the following information when you use Didya:\n'
              '• Phone number (for registration and login)\n'
              '• Display name and avatar (for your profile)\n'
              '• Reminder content you create\n'
              '• Photos and videos you submit as proof of task completion\n'
              '• Device tokens for push notifications',
            ),

            _sectionTitle('2. How We Use Your Information'),
            _paragraph(
              'Your information is used to:\n'
              '• Provide and improve the Didya reminder service\n'
              '• Send push notifications for reminders, buzzes, and streaks\n'
              '• Display your profile to friends you connect with\n'
              '• Enable photo/video proof verification between friends',
            ),

            _sectionTitle('3. Data Storage & Security'),
            _paragraph(
              'Your data is stored securely on Firebase (Google Cloud Platform) '
              'with field-level access control. We use Firestore security rules '
              'to ensure users can only access data they are authorized to see. '
              'Photos and videos are stored in Firebase Storage with '
              'authentication-required access.',
            ),

            _sectionTitle('4. Data Sharing'),
            _paragraph(
              'We do not sell your personal data. Your information is shared '
              'only with:\n'
              '• Friends you explicitly connect with via invite codes\n'
              '• Firebase (Google) for data storage and authentication\n'
              '• Google Play for in-app purchase verification',
            ),

            _sectionTitle('5. Your Rights'),
            _paragraph(
              'You can:\n'
              '• View and edit your profile information at any time\n'
              '• Delete your account and associated data\n'
              '• Remove friends and revoke access to your reminders\n'
              '• Opt out of non-essential notifications',
            ),

            _sectionTitle('6. Children\'s Privacy'),
            _paragraph(
              'Didya is not intended for children under 13. We do not '
              'knowingly collect personal information from children under 13.',
            ),

            _sectionTitle('7. Changes to This Policy'),
            _paragraph(
              'We may update this privacy policy from time to time. We will '
              'notify you of any changes by posting the new policy in the app.',
            ),

            _sectionTitle('8. Contact Us'),
            _paragraph(
              'If you have questions about this privacy policy, please '
              'contact us at: support@peganyx.com',
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: AppTypography.headlineSmall.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _paragraph(String text) {
    return Text(
      text,
      style: AppTypography.bodyMedium.copyWith(
        color: AppColors.textSecondary,
        height: 1.6,
      ),
    );
  }
}
