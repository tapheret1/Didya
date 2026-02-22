import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';

/// Unlock Gift Screen - Mở khóa quà tặng!
/// Reference: design_by_googlestich/mở_khóa_quà_tặng!
class UnlockGiftScreen extends StatelessWidget {
  final String skinName;
  final int streakDays;

  const UnlockGiftScreen({
    super.key,
    this.skinName = 'Neon Y2K',
    this.streakDays = 7,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: Stack(
        children: [
          // Decorative elements
          ..._buildDecorations(),
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                _buildTitle(),
                const SizedBox(height: 32),
                _buildWidgetPreview(),
                const SizedBox(height: 24),
                _buildDescription(),
                const Spacer(flex: 1),
                _buildActions(context),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDecorations() {
    return [
      // Star
      Positioned(
        left: 60,
        top: 280,
        child: Icon(Icons.star, color: Colors.amber, size: 24),
      ),
      // Party popper
      Positioned(
        right: 60,
        top: 290,
        child: Icon(Icons.celebration, color: Colors.cyan, size: 28),
      ),
      // Heart
      Positioned(
        right: 20,
        top: 400,
        child: Icon(Icons.favorite, color: Colors.pink.shade300, size: 20),
      ),
      // Triangle
      Positioned(
        left: 30,
        bottom: 280,
        child: Transform.rotate(
          angle: 0.3,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.pink.shade200, width: 2),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          SG.unlock,
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          SG.giftTitle,
          style: TextStyle(
            color: Colors.cyan,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildWidgetPreview() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1E35),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.cyan.withValues(alpha: 0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withValues(alpha: 0.2),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Widget content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.calendar_today,
                        color: Colors.white54,
                        size: 16,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Y2K',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  '09:41',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.cyan,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$streakDays Day Streak',
                      style: const TextStyle(
                        color: Colors.cyan,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(color: Colors.white70, fontSize: 16),
          children: [
            TextSpan(text: SG.youUnlockedSkin),
            TextSpan(
              text: skinName,
              style: TextStyle(
                color: Colors.cyan,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(text: SG.superCoolWidget),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/home'),
              icon: Icon(Icons.check_circle),
              label: Text(
                SG.useNow,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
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
            onPressed: () => context.pop(),
            child: Text(
              SG.later,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
        ],
      ),
    );
  }
}
