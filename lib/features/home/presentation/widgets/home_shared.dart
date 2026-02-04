import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';

/// Per-name gradient palettes for avatars used across home screen widgets.
const avatarGradients = [
  [Color(0xFFFF6B9D), Color(0xFFC44569)],
  [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
  [Color(0xFF00B894), Color(0xFF55EFC4)],
  [Color(0xFFFF7675), Color(0xFFD63031)],
  [Color(0xFF0984E3), Color(0xFF74B9FF)],
  [Color(0xFFFD79A8), Color(0xFFE84393)],
  [Color(0xFFE17055), Color(0xFFFAB1A0)],
  [Color(0xFF00CEC9), Color(0xFF81ECEC)],
];

List<Color> gradientForName(String name) {
  return avatarGradients[name.hashCode.abs() % avatarGradients.length];
}

/// Circular avatar with network image or gradient fallback.
class HomeAvatar extends StatelessWidget {
  final String name;
  final double size;
  final String? avatarUrl;
  final bool glow;

  const HomeAvatar({
    super.key,
    required this.name,
    required this.size,
    this.avatarUrl,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final grad = gradientForName(name);
    final letter = name.isNotEmpty ? name[0].toUpperCase() : '?';

    Widget inner;
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      inner = ClipOval(
        child: Image.network(
          avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder:
              (_, __, ___) =>
                  _GradientCircle(grad: grad, letter: letter, size: size),
        ),
      );
    } else {
      inner = _GradientCircle(grad: grad, letter: letter, size: size);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          if (glow)
            BoxShadow(
              color: grad[0].withValues(alpha: 0.35),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          BoxShadow(
            color: grad[0].withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: inner,
    );
  }
}

class _GradientCircle extends StatelessWidget {
  final List<Color> grad;
  final String letter;
  final double size;

  const _GradientCircle({
    required this.grad,
    required this.letter,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [grad[0], grad[1].withValues(alpha: 0.85)],
        ),
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontSize: size * 0.40,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}

/// Section title with colored dot, label, count pill, and optional trailing widget.
class HomeSectionTitle extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Widget? trailing;

  const HomeSectionTitle({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          if (trailing != null) ...[const Spacer(), trailing!],
        ],
      ),
    );
  }
}

/// Buzzed badge label.
class BuzzedBadge extends StatelessWidget {
  const BuzzedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.urgent.withValues(alpha: 0.18),
            AppColors.urgent.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.urgent,
              boxShadow: [
                BoxShadow(
                  color: AppColors.urgent.withValues(alpha: 0.6),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'Buzz!',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.urgent,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small buzz dot indicator.
class BuzzedDot extends StatelessWidget {
  const BuzzedDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.urgent,
        boxShadow: [
          BoxShadow(color: AppColors.urgent.withValues(alpha: 0.5), blurRadius: 4),
        ],
      ),
    );
  }
}

/// Chevron arrow button.
class ArrowButton extends StatelessWidget {
  final bool small;
  const ArrowButton({super.key, this.small = false});

  @override
  Widget build(BuildContext context) {
    final s = small ? 28.0 : 32.0;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(s * 0.35),
      ),
      child: Icon(
        Icons.chevron_right_rounded,
        color: Colors.white.withValues(alpha: 0.3),
        size: small ? 16 : 18,
      ),
    );
  }
}

/// Deadline countdwown pill.
class DeadlinePill extends StatelessWidget {
  final DateTime deadline;
  const DeadlinePill({super.key, required this.deadline});

  @override
  Widget build(BuildContext context) {
    final remaining = deadline.difference(DateTime.now());
    String timeText;
    Color timeColor;

    if (remaining.isNegative) {
      timeText = SG.overdueLabel;
      timeColor = AppColors.urgent;
    } else if (remaining.inHours < 1) {
      timeText = SG.remainingMinutes(remaining.inMinutes);
      timeColor = AppColors.urgent;
    } else if (remaining.inHours < 24) {
      timeText = SG.remainingHours(remaining.inHours);
      timeColor = const Color(0xFFFF9F43);
    } else {
      timeText = SG.remainingDays(remaining.inDays);
      timeColor = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: timeColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 13, color: timeColor),
          const SizedBox(width: 6),
          Text(
            timeText,
            style: AppTypography.labelSmall.copyWith(
              color: timeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Time formatting helpers used by home screen cards.
String timeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return SG.justNow;
  if (diff.inMinutes < 60) return SG.minutesAgoFull(diff.inMinutes);
  if (diff.inHours < 24) return SG.hoursAgo(diff.inHours);
  if (diff.inDays < 7) return SG.daysAgo(diff.inDays);
  return '${dateTime.day}/${dateTime.month}';
}

String shortDeadline(DateTime deadline) {
  final remaining = deadline.difference(DateTime.now());
  if (remaining.isNegative) return SG.expired;
  if (remaining.inHours < 1) return '${remaining.inMinutes}p';
  if (remaining.inHours < 24) return '${remaining.inHours}h';
  return '${remaining.inDays}d';
}
