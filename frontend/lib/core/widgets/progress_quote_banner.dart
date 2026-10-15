import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../constants/enums/app_language.dart';

/// Motivational quote banner placed at the bottom of the Progress & Reports screens.
///
/// Features a green sprout icon, vertical divider, italic quote, and faint mosque silhouette.
/// Chooses a quote deterministically based on date if none is explicitly provided,
/// avoiding flicker on screen rebuilds.
class ProgressQuoteBanner extends StatelessWidget {
  /// Optional explicit quote. If null, a quote is chosen deterministically by date.
  final String? quote;

  /// Optional tap callback.
  final VoidCallback? onTap;

  const ProgressQuoteBanner({
    super.key,
    this.quote,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // English default fallback if no localized context found
    final strings = LocalizedStrings.of(AppLanguage.english);

    final effectiveQuote = quote ?? _resolveDailyQuote(strings);

    return Semantics(
      container: true,
      label: 'Motivational reflection: $effectiveQuote',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: AppColors.habitBannerBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.habitBannerBorder,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // 1. Sprout Icon
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.habitBannerIconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.spa_rounded,
                      color: AppColors.habitBannerIcon,
                      size: 22,
                    ),
                  ),
                ),

                const SizedBox(width: AppSpacing.sm + 4),

                // 2. Vertical Divider
                Container(
                  width: 1.2,
                  height: 34,
                  color: AppColors.habitBannerBorder,
                ),

                const SizedBox(width: AppSpacing.sm + 4),

                // 3. Italic Quote Text
                Expanded(
                  child: Text(
                    '"$effectiveQuote"',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: AppColors.habitPrimaryDark,
                      height: 1.35,
                    ),
                  ),
                ),

                const SizedBox(width: AppSpacing.xs),

                // 4. Faint Mosque Silhouette / Decoration
                Opacity(
                  opacity: 0.16,
                  child: const Icon(
                    Icons.mosque_rounded,
                    color: AppColors.primaryLight,
                    size: 38,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _resolveDailyQuote(LocalizedStrings strings) {
    final quotes = [
      strings.reportQuote1,
      strings.reportQuote2,
      strings.reportQuote3,
    ];
    final now = DateTime.now();
    // Deterministic selection by day of year
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return quotes[dayOfYear % quotes.length];
  }
}
