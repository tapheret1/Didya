import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../core/l10n/app_strings.dart';

/// Empty Task Screen - Hết Task Rồi Nè!
/// Reference: design_by_googlestich/hết_task_rồi_nè!
class EmptyTaskScreen extends StatelessWidget {
  const EmptyTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildIllustration(),
                    const SizedBox(height: 32),
                    _buildTitle(),
                    const SizedBox(height: 16),
                    _buildSubtitle(),
                    const SizedBox(height: 32),
                    _buildActionButton(context),
                  ],
                ),
              ),
            ),
            const DidyaBottomNav(currentTab: NavTab.home),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.menu, color: Colors.grey.shade700),
            onPressed: () => context.push('/settings'),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Didya',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          TapScale(
            onTap: () => context.push('/profile'),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFE8DCD0),
              child: Icon(Icons.person, color: Colors.grey.shade500, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Decorations
        Positioned(
          top: -20,
          left: 40,
          child: Icon(Icons.star, color: Colors.amber.shade300, size: 24),
        ),
        Positioned(
          top: 60,
          right: 10,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.celebration_rounded,
              color: Colors.pink.shade300,
              size: 24,
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 20,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.amber.shade200,
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Main noodle illustration
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE5D0),
            shape: BoxShape.circle,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.ramen_dining_rounded,
                size: 80,
                color: Color(0xFF8D6E63),
              ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD93D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Good Noodle!',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Text(
      SG.allDone,
      style: TextStyle(
        color: Colors.black87,
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      SG.allClearGreat,
      style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => context.push('/select-recipient'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFFFD93D),
          foregroundColor: Colors.black87,
          padding: EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send, size: 20),
            SizedBox(width: 8),
            Text(
              SG.remindSomeone,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
