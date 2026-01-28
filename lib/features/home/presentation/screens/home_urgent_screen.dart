import '../../../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';

/// Home Urgent Mode Screen - Chế độ khẩn cấp
/// Premium dark UI with urgency gradients and animations
class HomeUrgentScreen extends StatelessWidget {
  const HomeUrgentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Stack(
        children: [
          // Subtle urgent radial glow
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.5),
                radius: 1.0,
                colors: [
                  AppColors.urgent.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUrgentCard()
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.1, end: 0, duration: 400.ms),
                        const SizedBox(height: 16),
                        _buildActionButtons(
                          context,
                        ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
                        const SizedBox(height: 24),
                        _buildFriendsSection().animate().fadeIn(
                          delay: 250.ms,
                          duration: 400.ms,
                        ),
                        const SizedBox(height: 24),
                        _buildPriorityStack(
                          context,
                        ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                const DidyaBottomNav(currentTab: NavTab.home),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          TapScale(
            onTap: () => context.push('/settings'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('⚙️', style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.urgent, const Color(0xFFFF6B6B)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.urgent.withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 14, color: Colors.white),
                SizedBox(width: 4),
                Text(
                  SG.urgentLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          TapScale(
            onTap: () => context.push('/notifications'),
            child: Stack(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.urgent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0D0D1A),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D1117), Color(0xFF1A0A10)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.urgent.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.urgent.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: AppColors.urgent,
              ),
              SizedBox(width: 6),
              Text(
                SG.urgentRemindMode,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.urgent,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          ShaderMask(
            shaderCallback:
                (bounds) => LinearGradient(
                  colors: [AppColors.urgent, const Color(0xFFFF6B6B)],
                ).createShader(bounds),
            child: Text(
              '00:45:12',
              style: AppTypography.headlineLarge.copyWith(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            '• ${SG.hurryUp} •',
            style: AppTypography.bodyMedium.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 20),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.urgent.withValues(alpha: 0.15),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.urgent, const Color(0xFFFF6B6B)],
                      ),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.urgent.withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TapScale(
            haptic: false,
            onTap: () {
              HapticFeedback.mediumImpact();
              context.push('/buzz');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.campaign_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Buzz',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TapScale(
            haptic: false,
            onTap: () {
              HapticFeedback.heavyImpact();
              context.push('/camera-proof');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.urgent, const Color(0xFFFF6B6B)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.urgent.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('📸', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Text(
                    SG.takeProofNowExcl,
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFriendsSection() {
    final friends = [
      {'name': 'An Nhiên', 'emoji': '👩', 'online': true},
      {'name': 'Minh Tú', 'emoji': '🧑', 'online': true},
      {'name': 'Thảo My', 'emoji': '👧', 'online': false},
      {'name': 'Hoàng', 'emoji': '🧔', 'online': false},
    ];
    final gradients = [
      [AppColors.gradientPink, AppColors.gradientCoral],
      [const Color(0xFF5C6BC0), const Color(0xFF42A5F5)],
      [const Color(0xFFAB47BC), const Color(0xFFCE93D8)],
      [const Color(0xFF26A69A), const Color(0xFF4DB6AC)],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              SG.friendsWaiting,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.urgent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '🟢 4 Online',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.urgent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            ...List.generate(friends.length, (i) {
              final friend = friends[i];
              final grad = gradients[i];
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: grad),
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFF1A1A2E),
                            child: Text(
                              friend['emoji'] as String,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        ),
                        if (friend['online'] == true)
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF0D0D1A),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      friend['name'] as String,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            }),
            // Add friend button
            Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: const Center(
                    child: Text('➕', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  SG.inviteLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriorityStack(BuildContext context) {
    final tasks = [
      {
        'emoji': '📝',
        'title': SG.demoTask1,
        'sub': SG.demoTask1Sub,
        'badge': SG.nearDeadlineBadge,
        'color': AppColors.urgent,
        'isUrgent': true,
      },
      {
        'emoji': '📞',
        'title': SG.demoTask2,
        'sub': SG.demoTask2Sub,
        'badge': SG.importantBadge,
        'color': AppColors.textSecondary,
        'isUrgent': false,
      },
      {
        'emoji': '⚡',
        'title': SG.demoTask3,
        'sub': SG.demoTask3Sub,
        'badge': null,
        'color': Color(0xFFFF8E53),
        'isUrgent': false,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          SG.todoLabel,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(tasks.length, (i) {
          final task = tasks[i];
          final isUrgent = task['isUrgent'] as bool;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:
                  isUrgent
                      ? AppColors.urgent.withValues(alpha: 0.08)
                      : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isUrgent
                        ? AppColors.urgent.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.04),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (task['color'] as Color).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      task['emoji'] as String,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task['title'] as String,
                        style: AppTypography.bodyLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task['sub'] as String,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (task['badge'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: (task['color'] as Color).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      task['badge'] as String,
                      style: AppTypography.labelSmall.copyWith(
                        color: task['color'] as Color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
