import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/didya_bottom_nav.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../task/data/task_model.dart';

/// Buzz Screen — Bạn bị Buzz nè! 🔔
/// Immersive urgent notification with dramatic visual effects
class BuzzScreen extends StatefulWidget {
  final String senderName;
  final String taskContent;
  final TaskModel? task;

  BuzzScreen({super.key, String? senderName, String? taskContent, this.task})
    : senderName = senderName ?? SG.friendDefault,
      taskContent = taskContent ?? SG.reminderDefault;

  @override
  State<BuzzScreen> createState() => _BuzzScreenState();
}

class _BuzzScreenState extends State<BuzzScreen> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _shakeController;
  late final AnimationController _glowController;
  late final AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    // Pulse ring animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Bell shake
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();

    // Background glow
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // Floating particles
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Haptic on entry
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Stack(
        children: [
          // Animated gradient background
          _buildAnimatedBackground(),
          // Floating particles
          _buildFloatingParticles(),
          // Main content
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        // Pulsing bell icon with rings
                        _buildPulsingBell()
                            .animate()
                            .fadeIn(duration: 300.ms)
                            .scale(
                              begin: const Offset(0.5, 0.5),
                              end: const Offset(1, 1),
                              duration: 500.ms,
                              curve: Curves.elasticOut,
                            ),
                        const SizedBox(height: 24),
                        // Title
                        _buildTitle().animate().fadeIn(
                          delay: 200.ms,
                          duration: 400.ms,
                        ),
                        const SizedBox(height: 8),
                        // Sender info
                        _buildSenderInfo().animate().fadeIn(
                          delay: 350.ms,
                          duration: 400.ms,
                        ),
                        const SizedBox(height: 32),
                        // Task card
                        _buildTaskCard()
                            .animate()
                            .fadeIn(delay: 400.ms, duration: 500.ms)
                            .slideY(begin: 0.15, end: 0, duration: 500.ms),
                        const SizedBox(height: 24),
                        // Urgency countdown strip
                        _buildUrgencyStrip().animate().fadeIn(
                          delay: 550.ms,
                          duration: 400.ms,
                        ),
                        const SizedBox(height: 40),
                        // Action buttons
                        _buildActionButton(context)
                            .animate()
                            .fadeIn(delay: 650.ms, duration: 400.ms)
                            .slideY(begin: 0.2, end: 0, duration: 400.ms),
                        const SizedBox(height: 12),
                        _buildSnoozeOptions(
                          context,
                        ).animate().fadeIn(delay: 750.ms, duration: 400.ms),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                const DidyaBottomNav(currentTab: NavTab.notifications),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Animated radial gradient background that pulses with urgency
  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final glow = _glowController.value;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 1.2 + glow * 0.3,
              colors: [
                AppColors.urgent.withValues(alpha: 0.15 + glow * 0.1),
                AppColors.primary.withValues(alpha: 0.05),
                const Color(0xFF0D0D1A),
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        );
      },
    );
  }

  /// Floating emoji particles for visual excitement
  Widget _buildFloatingParticles() {
    final particles = ['⚡', '🔔', '❗', '💥', '🔥', '⏰'];
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        final size = MediaQuery.of(context).size;
        return Stack(
          children: List.generate(8, (i) {
            final t = (_particleController.value + i * 0.125) % 1.0;
            final x = (sin(i * 2.3 + t * pi * 2) * 0.4 + 0.5) * size.width;
            final y = (1.0 - t) * size.height;
            final opacity =
                t < 0.1
                    ? t / 0.1
                    : t > 0.8
                    ? (1.0 - t) / 0.2
                    : 0.4;
            return Positioned(
              left: x,
              top: y,
              child: Opacity(
                opacity: opacity.clamp(0.0, 0.5),
                child: Text(
                  particles[i % particles.length],
                  style: TextStyle(fontSize: 16 + (i % 3) * 6.0),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  /// Pulsing bell with expanding rings
  Widget _buildPulsingBell() {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulse rings
          ...List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final t = (_pulseController.value + i * 0.33) % 1.0;
                final scale = 1.0 + t * 0.8;
                final opacity = (1.0 - t) * 0.4;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.urgent.withValues(alpha: opacity),
                        width: 2.5 - t * 1.5,
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          // Inner glow circle
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.urgent.withValues(alpha: 0.3),
                  AppColors.urgent.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),
          // Shaking bell icon
          AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) {
              final angle = sin(_shakeController.value * pi * 4) * 0.15;
              return Transform.rotate(angle: angle, child: child);
            },
            child: ShaderMask(
              shaderCallback:
                  (bounds) => const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                  ).createShader(bounds),
              child: const Icon(
                Icons.notifications_active_rounded,
                size: 44,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback:
              (bounds) => const LinearGradient(
                colors: [
                  Color(0xFFFF6B6B),
                  Color(0xFFFF8E53),
                  Color(0xFFFF6B9D),
                ],
              ).createShader(bounds),
          child: Text(
            SG.youGotBuzzed,
            style: AppTypography.headlineLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              fontSize: 28,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSenderInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: AppColors.logoGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 16),
        ),
        SizedBox(width: 8),
        Text(
          SG.senderIsWaiting(widget.senderName),
          style: AppTypography.bodyLarge.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
        border: Border.all(
          color: AppColors.urgent.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.urgent.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top pattern bar
          Container(
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.urgent.withValues(alpha: 0.6),
                  Colors.transparent,
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              children: [
                // Task emoji + content
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.urgent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.urgent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Center(
                    child: Text('📝', style: TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.taskContent,
                  style: AppTypography.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // "Từ [sender]" chip
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        SG.fromSenderShort(widget.senderName),
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                // Urgency badge row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildInfoChip(
                      Icons.bolt_rounded,
                      'URGENT',
                      Color(0xFFFF4444),
                    ),
                    SizedBox(width: 10),
                    _buildInfoChip(
                      Icons.access_time_rounded,
                      SG.doItNow,
                      const Color(0xFFFF8E53),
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

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Urgency countdown strip with animated glowing bar
  Widget _buildUrgencyStrip() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final glow = _glowController.value;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.urgent.withValues(alpha: 0.08 + glow * 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.urgent.withValues(alpha: 0.2 + glow * 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.urgent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.timer_outlined,
                  color: AppColors.urgent,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SG.waitTime,
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white54,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      SG.senderWaitingResponse(widget.senderName),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.urgent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Animated dots
              Row(
                children: List.generate(3, (i) {
                  return Container(
                    margin: const EdgeInsets.only(left: 3),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.urgent.withValues(
                        alpha: (glow + i * 0.33) % 1.0 > 0.5 ? 0.8 : 0.2,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            context.push(
              '/camera-proof',
              extra: {
                'task': widget.task,
                'taskTitle': widget.taskContent,
                'senderName': widget.senderName,
              },
            );
          },
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFFF6B6B).withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_rounded, color: Colors.white, size: 24),
                SizedBox(width: 10),
                Text(
                  SG.takeProofNow,
                  style: AppTypography.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(begin: Offset(1, 1), end: Offset(1.02, 1.02), duration: 1500.ms);
  }

  Widget _buildSnoozeOptions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSnoozeChip(context, SG.snoozeChip5min(), 5),
        SizedBox(width: 10),
        _buildSnoozeChip(context, SG.snoozeChip15min(), 15),
        SizedBox(width: 10),
        _buildSnoozeChip(context, SG.snoozeChip1hour(), 60),
      ],
    );
  }

  Widget _buildSnoozeChip(BuildContext context, String label, int minutes) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        AppSnackbar.showInfo(context, SG.snoozeOk(label));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.snooze_rounded, size: 14, color: Colors.white54),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: Colors.white54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
