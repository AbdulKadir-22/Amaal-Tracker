import 'package:flutter/material.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../../salah/data/models/prayer_entry.dart';
import '../../../salah/presentation/salah_labels.dart';
import 'salah_card.dart';

/// The five daily prayers as an evenly spread row of [SalahCard]s.
///
/// Shared by Home's "Today's Salah" section and by the Menstrual Mode screens,
/// which render the same row in a locked state.
class SalahCardsRow extends StatelessWidget {
  final List<PrayerEntry> prayers;
  final LocalizedStrings strings;
  final bool isLocked;

  const SalahCardsRow({
    super.key,
    required this.prayers,
    required this.strings,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: prayers
          .map(
            (prayer) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.0),
                child: SalahCard(
                  prayerType: prayer.prayerType,
                  name: prayerDisplayName(prayer.prayerType, strings),
                  time: DateTimeFormatter.time(prayer.scheduledTime),
                  icon: iconForPrayer(prayer.prayerType),
                  isCompleted: prayer.isPerformed,
                  isLocked: isLocked,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
