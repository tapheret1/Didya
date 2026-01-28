import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../friend/data/friend_model.dart';
import '../../../../core/l10n/app_strings.dart';

/// Friends Rail - Horizontal scroll of friend avatars
/// Stitch: 68px avatars, gradient border for active, 12px names
class FriendsRail extends StatelessWidget {
  final List<FriendModel> friends;
  final VoidCallback? onAddFriend;
  final void Function(FriendModel friend)? onFriendTap;

  const FriendsRail({
    super.key,
    required this.friends,
    this.onAddFriend,
    this.onFriendTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                SG.bestFriends,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Semantics(
                button: true,
                label: SG.viewAllLabel,
                child: TapScale(
                  onTap: () {
                    context.push('/connect-friend');
                  },
                  child: Text(
                    SG.viewAllLabel,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Friends list
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            itemCount: friends.length + 1, // +1 for add button
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _AddFriendButton(onTap: onAddFriend);
              }
              final friend = friends[index - 1];
              return _FriendAvatar(
                friend: friend,
                onTap: () => onFriendTap?.call(friend),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AddFriendButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _AddFriendButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: SG.addFriendShort,
      child: TapScale(
        onTap: onTap,
        child: SizedBox(
          width: 68,
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 2,
                    // Dashed effect would need CustomPainter
                  ),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Icon(
                  Icons.add,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
              SizedBox(height: 8),
              Text(
                SG.addFriendShort,
                style: AppTypography.labelSmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.5),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  final FriendModel friend;
  final VoidCallback? onTap;

  const _FriendAvatar({required this.friend, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: friend.friendName,
      child: TapScale(
        onTap: onTap,
        child: SizedBox(
          width: 68,
          child: Column(
            children: [
              // Avatar with gradient border (always active — in friend list)
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, Colors.transparent],
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child:
                      friend.friendAvatar != null
                          ? Image.network(
                            friend.friendAvatar!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildFallback(),
                          )
                          : _buildFallback(),
                ),
              ),
              const SizedBox(height: 8),
              // Name
              Text(
                _shortenName(friend.friendName),
                style: AppTypography.labelSmall.copyWith(color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Text(
          friend.friendName.isNotEmpty
              ? friend.friendName[0].toUpperCase()
              : '?',
          style: AppTypography.titleMedium,
        ),
      ),
    );
  }

  String _shortenName(String name) {
    final parts = name.split(' ');
    return parts.isNotEmpty ? parts.last : name;
  }
}
