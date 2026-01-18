import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable avatar widget for friends
/// Shows network image if avatarUrl is available, else shows initial letter
class FriendAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double radius;
  final bool showBorder;

  const FriendAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.radius = 20,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    Widget avatar;
    if (hasAvatar) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        backgroundImage: CachedNetworkImageProvider(avatarUrl!),
        onBackgroundImageError: (_, __) {},
        child: null,
      );
    } else {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Text(
          initial,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.85,
          ),
        ),
      );
    }

    if (!showBorder) return avatar;

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.logoGradient,
      ),
      child: avatar,
    );
  }
}
