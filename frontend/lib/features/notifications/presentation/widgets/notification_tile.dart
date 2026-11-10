import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_subtype.dart';

class NotificationTile extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDismissed,
  });

  ({Color background, Color iconColor, IconData icon}) _getSubtypeStyling() {
    switch (notification.subtype) {
      case NotificationSubtype.salah:
        return (
          background: const Color(0xFFD1FAE5),
          iconColor: const Color(0xFF047857),
          icon: Icons.mosque_outlined,
        );
      case NotificationSubtype.quran:
        return (
          background: const Color(0xFFDCFCE7),
          iconColor: const Color(0xFF15803D),
          icon: Icons.menu_book_rounded,
        );
      case NotificationSubtype.zikr:
        return (
          background: const Color(0xFFFEF3C7),
          iconColor: const Color(0xFFB45309),
          icon: Icons.fingerprint_rounded,
        );
      case NotificationSubtype.announcement:
        return (
          background: const Color(0xFFFEE2E2),
          iconColor: const Color(0xFFDC2626),
          icon: Icons.campaign_rounded,
        );
      case NotificationSubtype.report:
        return (
          background: const Color(0xFFE0F2FE),
          iconColor: const Color(0xFF0369A1),
          icon: Icons.star_outline_rounded,
        );
      case NotificationSubtype.update:
        return (
          background: const Color(0xFFEDE9FE),
          iconColor: const Color(0xFF6D28D9),
          icon: Icons.settings_rounded,
        );
      case NotificationSubtype.system:
        return (
          background: const Color(0xFFF1F5F9),
          iconColor: const Color(0xFF475569),
          icon: Icons.notifications_none_rounded,
        );
    }
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60 && !difference.isNegative) {
      return 'Just now';
    } else if (difference.inMinutes < 60 && !difference.isNegative) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24 && !difference.isNegative && difference.inDays == 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1 || (difference.inHours >= 24 && difference.inDays <= 1)) {
      return 'Yesterday';
    } else if (difference.inDays < 7 && !difference.isNegative) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final styling = _getSubtypeStyling();
    final isUnread = !notification.isRead;

    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
      ),
      onDismissed: (_) => onDismissed(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isUnread ? const Color(0xFFF4FBF7) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread
                  ? const Color(0xFFB9E6CD)
                  : const Color(0xFFF1F5F9),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading Avatar: Official Amaal Tracker Logo + Category Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: isUnread
                            ? const Color(0xFFB9E6CD)
                            : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      IconAssets.appIconForeground,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        styling.icon,
                        color: styling.iconColor,
                        size: 24,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    right: -3,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: styling.background,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          styling.icon,
                          size: 10,
                          color: styling.iconColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Title, Body, Time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isUnread ? FontWeight.w800 : FontWeight.w700,
                        color: AppColors.onSurfaceStrong,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatTimestamp(notification.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Unread Dot + Trailing Chevron
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUnread
                          ? const Color(0xFF1E3A2F)
                          : Colors.transparent,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFCBD5E1),
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
