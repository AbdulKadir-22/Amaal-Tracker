import 'package:flutter/material.dart';

import '../../../app/localization/app_strings_localized.dart';
import '../../../constants/enums/gender.dart';
import '../data/models/prayer_type.dart';

/// Localized display name for [type].
///
/// Pass the active [LocalizedStrings] whenever they are available (Home and any
/// localized screen). The Salah history/overview screens do not resolve
/// localization yet, so they call this without [strings] and receive the
/// English name — still from this single implementation, never a local switch.
String prayerDisplayName(PrayerType type, [LocalizedStrings? strings, DateTime? date, Gender? gender]) {
  final targetDate = date ?? DateTime.now();
  final isFriday = targetDate.weekday == DateTime.friday;
  final isMale = gender != Gender.female;

  if (type == PrayerType.dhuhr && isFriday && isMale) {
    return strings != null ? 'Jumu\'ah' : 'Jumah';
  }

  if (strings != null) {
    switch (type) {
      case PrayerType.fajr:
        return strings.prayerFajr;
      case PrayerType.dhuhr:
        return strings.prayerDhuhr;
      case PrayerType.asr:
        return strings.prayerAsr;
      case PrayerType.maghrib:
        return strings.prayerMaghrib;
      case PrayerType.isha:
        return strings.prayerIsha;
    }
  }

  switch (type) {
    case PrayerType.fajr:
      return 'Fajr';
    case PrayerType.dhuhr:
      return 'Dhuhr';
    case PrayerType.asr:
      return 'Asr';
    case PrayerType.maghrib:
      return 'Maghrib';
    case PrayerType.isha:
      return 'Isha';
  }
}

/// Time-of-day icon shown next to a prayer.
IconData iconForPrayer(PrayerType type) {
  switch (type) {
    case PrayerType.fajr:
      return Icons.wb_twilight_rounded;
    case PrayerType.dhuhr:
      return Icons.wb_sunny_rounded;
    case PrayerType.asr:
      return Icons.wb_sunny_outlined;
    case PrayerType.maghrib:
      return Icons.wb_twilight_outlined;
    case PrayerType.isha:
      return Icons.nightlight_round;
  }
}
