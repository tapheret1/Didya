import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';

/// Send Success Screen - Gửi thành công!
/// Reference: design_by_googlestich/gửi_thành_công!
class SendSuccessScreen extends StatelessWidget {
  final String recipientName;

  SendSuccessScreen({super.key, String? recipientName})
    : recipientName = recipientName ?? SG.friendDefault;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0A05),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              _buildExplosionIllustration(),
              const SizedBox(height: 40),
              _buildTitle(),
              const SizedBox(height: 12),
              _buildSubtitle(),
              const Spacer(),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExplosionIllustration() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: RadialGradient(
          colors: [Colors.orange.shade900, Colors.red.shade900, Colors.black],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow effect
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.4),
                  blurRadius: 80,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
          // Explosion icon
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: Colors.orange,
                    size: 100,
                  ),
                  Positioned(
                    top: 20,
                    child: Icon(Icons.whatshot, color: Colors.yellow, size: 60),
                  ),
                ],
              ),
            ],
          ),
          // Paper planes decoration
          Positioned(
            bottom: 80,
            right: 60,
            child: Transform.rotate(
              angle: -0.3,
              child: Icon(
                Icons.send,
                color: Colors.white.withValues(alpha: 0.8),
                size: 32,
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 30,
            child: Icon(Icons.campaign, color: Colors.red, size: 28),
          ),
          Positioned(
            top: 60,
            right: 40,
            child: Icon(Icons.star, color: Colors.grey, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      SG.sendSuccess,
      style: TextStyle(
        color: Colors.white,
        fontSize: 28,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 16),
        children: [
          TextSpan(text: SG.willShowOnWidget),
          TextSpan(
            text: recipientName,
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: SG.willAppearSoon),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.go('/select-recipient'),
            icon: Icon(Icons.add),
            label: Text(
              SG.sendAnother,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
        SizedBox(height: 16),
        TextButton(
          onPressed: () => context.go('/home'),
          child: Text(
            SG.goHome,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
