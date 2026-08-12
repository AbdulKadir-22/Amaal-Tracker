import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';

/// Home screen app bar with hamburger menu, logo, Qibla and notification icons.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hamburger menu
          _IconCircleButton(
            icon: Icons.menu_rounded,
            onTap: () => Scaffold.of(context).openDrawer(),
          ),

          // Center logo + wordmark
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                IconAssets.appIconForeground,
                width: 34,
                height: 34,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.mosque_rounded,
                  color: AppColors.accentGold,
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
                      color: AppColors.textPrimary,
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
                    onTap: () {
                      // TODO: Phase 3 navigation — navigate to Qibla screen
                    },
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Qibla',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              // Notification bell with unread dot
              _NotificationButton(
                hasUnread: true,
                onTap: () {
                  // TODO: Phase 3 navigation — navigate to notifications
                },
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

  const _IconCircleButton({
    required this.icon,
    required this.onTap,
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
          color: Colors.white.withValues(alpha: 0.1),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 22),
      ),
    );
  }
}

/// Qibla compass icon button — round outlined style matching screenshot.
class _QiblaButton extends StatelessWidget {
  final VoidCallback onTap;
  const _QiblaButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: const Icon(
          Icons.explore_rounded,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
    );
  }
}

/// Notification bell with optional unread dot badge.
class _NotificationButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onTap;
  const _NotificationButton({required this.hasUnread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_outlined,
              color: AppColors.textPrimary,
              size: 20,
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
