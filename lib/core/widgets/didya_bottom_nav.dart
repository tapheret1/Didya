import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

/// Bottom Navigation Bar — Pill-style with gradient active indicator
enum NavTab { home, notifications, profile }

class DidyaBottomNav extends StatelessWidget {
  final NavTab currentTab;

  const DidyaBottomNav({super.key, required this.currentTab});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background.withValues(alpha: 0.0),
            AppColors.background.withValues(alpha: 0.9),
            AppColors.background,
          ],
          stops: const [0.0, 0.3, 1.0],
        ),
      ),
      child: SafeArea(
        child: Container(
          height: 68,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
              color: AppColors.surfaceBorder.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                isActive: currentTab == NavTab.home,
                onTap: () => _navigate(context, '/home'),
              ),

              _buildNavItem(
                context: context,
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications_rounded,
                isActive: currentTab == NavTab.notifications,
                onTap: () => _navigate(context, '/notifications'),
                showBadge: true,
              ),
              _buildProfileAvatar(
                context: context,
                isActive: currentTab == NavTab.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required bool isActive,
    required VoidCallback onTap,
    bool showBadge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 52,
        height: 52,
        decoration:
            isActive
                ? BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.2),
                      AppColors.gradientCoral.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                )
                : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                size: isActive ? 28 : 24,
              ),
            ),
            // Active dot indicator
            if (isActive)
              Positioned(
                bottom: 4,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            // Notification badge
            if (showBadge && !isActive)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar({
    required BuildContext context,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () => _navigate(context, '/profile'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isActive ? AppColors.logoGradient : null,
        ),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.background : AppColors.surfaceLight,
            border:
                isActive
                    ? Border.all(color: AppColors.background, width: 2)
                    : null,
          ),
          child: Icon(
            Icons.person_rounded,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            size: 18,
          ),
        ),
      ),
    );
  }

  void _navigate(BuildContext context, String route) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    if (currentRoute != route) {
      context.go(route);
    }
  }
}
