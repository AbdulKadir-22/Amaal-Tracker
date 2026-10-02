import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/zikr_reminder_entity.dart';
import '../widgets/add_zikr_sheet.dart';

class ZikrRemindersScreen extends ConsumerWidget {
  const ZikrRemindersScreen({super.key});

  IconData _getIconForReminder(String? iconName) {
    switch (iconName) {
      case 'sun_horizon':
        return Icons.wb_twilight_rounded;
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'pray':
        return Icons.pan_tool_alt_rounded;
      case 'moon':
        return Icons.nights_stay_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'shield':
        return Icons.shield_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  void _openAddReminderSheet(BuildContext context, {ZikrReminderEntity? existing}) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddZikrSheet(
        isReminderMode: true,
        existingReminder: existing,
      ),
    );
  }

  void _openQuickOptionSheet(
    BuildContext context, {
    required String title,
    required String description,
    required String defaultTime,
  }) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddZikrSheet(
        isReminderMode: true,
        initialTitle: title,
        initialDescription: description,
        initialTime: defaultTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminderState = ref.watch(zikrReminderStateNotifierProvider);

    return Scaffold(
      body: HomeBackground(
        mode: HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: SafeArea(
          child: Column(
            children: [
              // ── Header Bar ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _IconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => context.pop(),
                    ),
                    Column(
                      children: const [
                        Text(
                          'Dhikr Reminders',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Set reminders to help you remember your daily dhikr. 💚',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.nights_stay_rounded, color: AppColors.accentGold, size: 18),
                        const SizedBox(width: 8),
                        _IconCircleButton(
                          icon: Icons.explore_outlined,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // ── Info Banner ──
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCream,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.goldBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.emeraldDeep,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Stay consistent with dhikr.',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceStrong,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'We\'ll remind you at the best times.',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text('🏮', style: TextStyle(fontSize: 24)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ── Your Reminders Section Header ──
                      const Text(
                        'Your Reminders',
                        style: TextStyle(
                          color: AppColors.onSurfaceStrong,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Reminders List Container ──
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.surfaceBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: reminderState.reminders.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1, color: AppColors.surfaceDivider),
                          itemBuilder: (context, index) {
                            final item = reminderState.reminders[index];
                            return _ReminderTile(
                              reminder: item,
                              icon: _getIconForReminder(item.iconName),
                              onToggle: (val) {
                                ref
                                    .read(zikrReminderStateNotifierProvider.notifier)
                                    .toggleReminder(item.id, val);
                              },
                              onTap: () => _openAddReminderSheet(context, existing: item),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Add New Reminder Button ──
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddReminderSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: const Text(
                            'Add New Reminder',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryMedium,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Best times for Dhikr Section ──
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.goldBorder.withValues(alpha: 0.6),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.access_time_rounded,
                                    size: 18, color: AppColors.emeraldDeep),
                                SizedBox(width: 8),
                                Text(
                                  'Best times for Dhikr',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceStrong,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _QuickOptionTile(
                                  icon: Icons.wb_twilight_rounded,
                                  title: 'Morning',
                                  subtext: 'After Fajr',
                                  onTap: () => _openQuickOptionSheet(
                                    context,
                                    title: 'Morning Dhikr',
                                    description: 'Start your day with remembrance',
                                    defaultTime: '07:00 AM',
                                  ),
                                ),
                                _QuickOptionTile(
                                  icon: Icons.wb_sunny_outlined,
                                  title: 'Evening',
                                  subtext: 'After Asr/Maghrib',
                                  onTap: () => _openQuickOptionSheet(
                                    context,
                                    title: 'Evening Dhikr',
                                    description: 'End your day with gratitude',
                                    defaultTime: '06:30 PM',
                                  ),
                                ),
                                _QuickOptionTile(
                                  icon: Icons.nights_stay_rounded,
                                  title: 'Night',
                                  subtext: 'Before Sleep',
                                  onTap: () => _openQuickOptionSheet(
                                    context,
                                    title: 'Before Sleep Dhikr',
                                    description: 'Dhikr before going to sleep',
                                    defaultTime: '10:30 PM',
                                  ),
                                ),
                                _QuickOptionTile(
                                  icon: Icons.pan_tool_alt_rounded,
                                  title: 'Throughout\nthe day',
                                  subtext: 'Anytime',
                                  onTap: () => _openQuickOptionSheet(
                                    context,
                                    title: 'Daily Adhkar',
                                    description: 'General daily adhkar reminder',
                                    defaultTime: '08:00 AM',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        child: Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final ZikrReminderEntity reminder;
  final IconData icon;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  const _ReminderTile({
    required this.reminder,
    required this.icon,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            // Icon Badge
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.emeraldDeep,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Title, Description, Repeat Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: const TextStyle(
                      color: AppColors.onSurfaceStrong,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (reminder.description != null && reminder.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      reminder.description!,
                      style: const TextStyle(
                        color: AppColors.onSurfaceMuted,
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.sync_rounded, size: 12, color: AppColors.emeraldDeep),
                      const SizedBox(width: 4),
                      Text(
                        reminder.repeatLabel,
                        style: const TextStyle(
                          color: AppColors.emeraldDeep,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Time & Toggle Switch
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  reminder.time,
                  style: const TextStyle(
                    color: AppColors.onSurfaceStrong,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),

            Switch(
              value: reminder.enabled,
              onChanged: onToggle,
              activeThumbColor: AppColors.primaryMedium,
              activeTrackColor: AppColors.primaryMedium.withValues(alpha: 0.3),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.onSurfaceMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtext;
  final VoidCallback onTap;

  const _QuickOptionTile({
    required this.icon,
    required this.title,
    required this.subtext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: AppColors.emeraldDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.onSurfaceStrong,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtext,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.onSurfaceMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
