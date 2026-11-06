import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../providers/home_state_provider.dart';
import '../../../salah/data/models/prayer_entry.dart';
import '../../../salah/presentation/salah_labels.dart';
import 'salah_card.dart';

/// The five daily prayers as an evenly spread row of [SalahCard]s.
///
/// Shared by Home's "Today's Salah" section and by the Menstrual Mode screens,
/// which render the same row in a locked state.
class SalahCardsRow extends ConsumerWidget {
  final List<PrayerEntry> prayers;
  final LocalizedStrings strings;
  final bool isLocked;
  final bool hasLocation;
  final void Function(PrayerEntry entry)? onRadioTap;

  const SalahCardsRow({
    super.key,
    required this.prayers,
    required this.strings,
    this.isLocked = false,
    this.hasLocation = true,
    this.onRadioTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final userGender = homeState.gender;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: prayers
          .map(
            (prayer) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.0),
                child: SalahCard(
                  prayerType: prayer.prayerType,
                  name: prayerDisplayName(
                    prayer.prayerType,
                    strings,
                    prayer.date,
                    userGender,
                  ),
                  time: hasLocation
                      ? DateTimeFormatter.time(prayer.scheduledTime)
                      : strings.homeSalahTimeUnknown,
                  icon: iconForPrayer(prayer.prayerType),
                  isCompleted: prayer.isPerformed,
                  isLocked: isLocked,
                  onRadioTap: onRadioTap != null
                      ? () => onRadioTap!(prayer)
                      : null,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
