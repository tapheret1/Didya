import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Terms of Service screen — required by Google Play & App Store.
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Terms of Service',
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
            _sectionTitle('Didya — Terms of Service'),
            _paragraph('Last updated: February 22, 2026'),
            const SizedBox(height: 16),

            _sectionTitle('1. Acceptance of Terms'),
            _paragraph(
              'By downloading, installing, or using Didya ("the App"), you agree '
              'to be bound by these Terms of Service. If you do not agree to '
              'these terms, please do not use the App.',
            ),

            _sectionTitle('2. Description of Service'),
            _paragraph(
              'Didya is a photo-reminder app that allows users to send reminders '
              'to friends, submit photo or video proof of task completion, and '
              'track streaks and achievements. The App uses Firebase for '
              'authentication, data storage, and push notifications.',
            ),

            _sectionTitle('3. User Accounts'),
            _paragraph(
              '• You must provide a valid phone number to create an account.\n'
              '• You are responsible for maintaining the security of your account.\n'
              '• You must be at least 13 years old to use the App.\n'
              '• One account per person; sharing accounts is not permitted.',
            ),

            _sectionTitle('4. Acceptable Use'),
            _paragraph(
              'You agree not to:\n'
              '• Use the App for illegal, harmful, or abusive purposes.\n'
              '• Harass, bully, or send inappropriate content to other users.\n'
              '• Attempt to hack, reverse-engineer, or circumvent App security.\n'
              '• Send spam or automated messages through the App.\n'
              '• Upload content that is offensive, explicit, or violates others\' rights.',
            ),

            _sectionTitle('5. Content & Intellectual Property'),
            _paragraph(
              '• You retain ownership of content you create (reminders, photos, videos).\n'
              '• By using the App, you grant us a limited license to store and '
              'display your content to facilitate the service.\n'
              '• The Didya brand, design, and code are owned by Peganyx.',
            ),

            _sectionTitle('6. Premium Subscription'),
            _paragraph(
              '• Premium features are available through in-app purchases.\n'
              '• Subscriptions auto-renew unless cancelled at least 24 hours '
              'before the current period ends.\n'
              '• Refunds are handled through Google Play or Apple App Store policies.\n'
              '• We reserve the right to modify Premium pricing with notice.',
            ),

            _sectionTitle('7. Termination'),
            _paragraph(
              '• You may delete your account at any time through the App settings.\n'
              '• We may suspend or terminate accounts that violate these Terms.\n'
              '• Upon termination, your data will be deleted per our Privacy Policy.',
            ),

            _sectionTitle('8. Limitation of Liability'),
            _paragraph(
              'The App is provided "as is" without warranties of any kind. '
              'Peganyx shall not be liable for any indirect, incidental, or '
              'consequential damages arising from your use of the App.',
            ),

            _sectionTitle('9. Changes to Terms'),
            _paragraph(
              'We may update these Terms from time to time. Continued use of '
              'the App after changes constitutes acceptance of the new Terms.',
            ),

            _sectionTitle('10. Contact'),
            _paragraph(
              'For questions about these Terms, contact us at:\n'
              'support@peganyx.com',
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
