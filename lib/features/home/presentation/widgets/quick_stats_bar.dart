import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';

/// Quick Stats Bar — Compact 3-stat row (To Do, Done, Waiting).
class QuickStatsBar extends StatelessWidget {
  final int inbox;
  final int done;
  final int waiting;

  const QuickStatsBar({
    super.key,
    required this.inbox,
    required this.done,
    required this.waiting,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children:
            [
                  _statCard(
                    context,
                    SG.todoSection,
                    '$inbox',
                    AppColors.primary,
                    isPrimary: true,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.push('/task-cards');
                    },
                  ),
                  const SizedBox(width: 8),
                  _statCard(
                    context,
                    SG.done,
                    '$done',
                    const Color(0xFF2ECC71),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.push('/history');
                    },
                  ),
                  const SizedBox(width: 8),
                  _statCard(
                    context,
                    SG.waitingForFriend,
                    '$waiting',
                    const Color(0xFFFF9F43),
                  ),
                ]
                .asMap()
                .entries
                .map(
                  (e) => Expanded(
                    child: e.value
                        .animate()
                        .fadeIn(delay: (60 * e.key).ms, duration: 350.ms)
                        .slideY(begin: 0.08, end: 0, duration: 350.ms),
                  ),
                )
                .toList(),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String label,
    String value,
    Color color, {
    VoidCallback? onTap,
    bool isPrimary = false,
  }) {
    final card = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isPrimary ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: isPrimary ? 0.20 : 0.08),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.65),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }
    return card;
  }
}

