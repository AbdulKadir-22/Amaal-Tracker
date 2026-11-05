import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../../notifications/presentation/providers/notification_list_provider.dart';

/// Home screen app bar with hamburger menu, logo, Qibla and notification icons.
class HomeAppBar extends ConsumerWidget {
  final bool isDark;
  const HomeAppBar({super.key, this.isDark = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadCountProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hamburger menu
          _IconCircleButton(
            icon: Icons.menu_rounded,
            onTap: () => Scaffold.of(context).openDrawer(),
            isDark: isDark,
          ),

          // Center logo + wordmark
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                IconAssets.appIconForeground,
                width: 34,
                height: 34,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.mosque_rounded,
                  color: isDark
                      ? AppColors.accentGold
                      : AppColors.primaryMedium,
                  size: 34,
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'amaal',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimary
                          : AppColors.onSurface,
                      height: 1.0,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'TRACKER',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentGold,
                      letterSpacing: 5.0,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Right icons: Qibla + Notification bell
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Qibla compass with label
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QiblaButton(
                    onTap: () => context.push(RouteNames.qiblaPath),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Qibla',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.onSurfaceMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              // Notification bell with unread dot
              _NotificationButton(
                hasUnread: unreadCount > 0,
                onTap: () => context.push(RouteNames.notificationsPath),
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Circular icon button with semi-transparent background.
class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _IconCircleButton({
    required this.icon,
    required this.onTap,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.06),
        ),
        child: Icon(
          icon,
          color: isDark ? AppColors.textPrimary : AppColors.onSurface,
          size: 18,
        ),
      ),
    );
  }
}

/// Qibla compass icon button — round outlined style matching screenshot.
class _QiblaButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDark;
  const _QiblaButton({required this.onTap, this.isDark = true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.06),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.explore_rounded,
          color: isDark ? AppColors.textPrimary : AppColors.onSurface,
          size: 17,
        ),
      ),
    );
  }
}

/// Notification bell with optional unread dot badge.
class _NotificationButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onTap;
  final bool isDark;
  const _NotificationButton({
    required this.hasUnread,
    required this.onTap,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.06),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_outlined,
              color: isDark ? AppColors.textPrimary : AppColors.onSurface,
              size: 17,
            ),
            if (hasUnread)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE53935),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
