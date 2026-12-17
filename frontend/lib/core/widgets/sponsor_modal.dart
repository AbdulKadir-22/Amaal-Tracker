import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/di/providers.dart';
import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../storage/preference_service.dart';

class SponsorModal extends ConsumerWidget {
  const SponsorModal({super.key});

  static const String sponsorFormUrl =
      'https://amaal-tracker.neargrab.in/contributors#sponsor-form';

  /// Scheduled days since first launch: 1st, 7th, 14th, 20th, and every 7 days after.
  static bool isScheduledDay(int dayNumber) {
    if (dayNumber == 1 ||
        dayNumber == 7 ||
        dayNumber == 14 ||
        dayNumber == 20) {
      return true;
    }
    return dayNumber > 20 && (dayNumber - 20) % 7 == 0;
  }

  /// Checks whether the modal should be shown today and displays it if due.
  static Future<void> showIfScheduled(
    BuildContext context,
    PreferenceService prefs,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final storedFirstDate = prefs.getSponsorFirstLaunchDate();
    DateTime firstLaunchDay;
    if (storedFirstDate == null) {
      firstLaunchDay = today;
      await prefs.setSponsorFirstLaunchDate(today.toIso8601String());
    } else {
      final parsed = DateTime.tryParse(storedFirstDate);
      if (parsed == null) {
        firstLaunchDay = today;
        await prefs.setSponsorFirstLaunchDate(today.toIso8601String());
      } else {
        firstLaunchDay = DateTime(parsed.year, parsed.month, parsed.day);
      }
    }

    final dayNumber = today.difference(firstLaunchDay).inDays + 1;
    final lastShownDay = prefs.getSponsorLastShownDay();

    if (lastShownDay != dayNumber && isScheduledDay(dayNumber)) {
      await prefs.setSponsorLastShownDay(dayNumber);
      if (context.mounted) {
        await show(context);
      }
    }
  }

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const SponsorModal(),
    );
  }

  Future<void> _openSponsorForm(BuildContext context) async {
    final uri = Uri.parse(sponsorFormUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);
    final s = LocalizedStrings.of(currentLanguage);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryDark.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.accentGold.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88000000),
              blurRadius: 28,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon Emblem
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentGold.withValues(alpha: 0.16),
                      border: Border.all(
                        color: AppColors.accentGold,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentGold.withValues(alpha: 0.25),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      size: 36,
                      color: AppColors.accentGold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Title
                  Text(
                    s.sponsorModalTitle,
                    style: AppTypography.headlineMedium.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),

                  // Subtitle
                  Text(
                    s.sponsorModalSubtitle,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Primary CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.accentGold,
                            AppColors.goldDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentGold.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () => _openSponsorForm(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: AppColors.primaryDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(
                          s.sponsorModalButton,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Top-right close button
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textMuted,
                  size: 22,
                ),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                splashRadius: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
