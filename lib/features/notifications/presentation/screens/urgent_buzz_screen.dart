import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';


/// Urgent Buzz Notification Screen - Thông báo Buzz khẩn cấp
/// Reference: design_by_googlestich/thông_báo_buzz_khẩn_cấp
/// This screen simulates the push notification landing experience
class UrgentBuzzScreen extends StatelessWidget {
  final String senderName;
  final String message;
  final String taskTitle;

  const UrgentBuzzScreen({
    super.key,
    this.senderName = 'Sarah',
    this.message = 'Uống nước lẹ đi không là tui tới công chuyện luôn á!',
    this.taskTitle = 'Uống nước đi!',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1A2A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Dark gradient background simulating lock screen
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D2137), Color(0xFF0A1520)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Lock icon
                Icon(
                  Icons.lock_outline,
                  color: Colors.white.withValues(alpha: 0.6),
                  size: 24,
                ),
                const SizedBox(height: 8),
                // Date
                Text(
                  _getDateString(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 4),
                // Time
                Text(
                  _getTimeString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 76,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -2,
                  ),
                ),
                const SizedBox(height: 32),
                // Notification card
                _buildNotificationCard(context),
                const Spacer(),
                // Bottom actions (simulated lock screen)
                _buildBottomBar(context),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDateString() {
    final now = DateTime.now();
    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  String _getTimeString() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildNotificationCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App header
            Row(
              children: [
                // App icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      const Center(
                        child: Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('❤', style: TextStyle(fontSize: 6)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'DIDYA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'Now',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            // Title
            Row(
              children: [
                Text(
                  SG.buzzUrgentTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 6),
                Text('⚡', style: TextStyle(fontSize: 16)),
              ],
            ),
            SizedBox(height: 6),
            // Message
            Text(
              SG.buzzUrgentMsg(senderName, message),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            // Action buttons
            Row(
              children: [
                // Buzz Back button
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.go('/task-cards'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C8FF),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Buzz Back',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Acknowledge button
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Dismiss icon
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(
              Icons.delete_outline,
              color: Colors.white.withValues(alpha: 0.5),
              size: 28,
            ),
          ),
          // Slide to reply text
          Column(
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Slide to reply',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          // Camera icon
          GestureDetector(
            onTap: () => context.push('/camera-proof'),
            child: Icon(
              Icons.camera_alt_outlined,
              color: Colors.white.withValues(alpha: 0.5),
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
