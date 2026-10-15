import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/app_language.dart';
import '../../domain/models/ibadah_progress.dart';
import '../utils/report_formatters.dart';

/// Single interactive progress tile representing one [IbadahType].
///
/// Contains category icon badge, name, rounded linear progress bar, and "completed / target" count.
/// Displays a muted state when [IbadahProgress.hasTarget] is false (e.g. Duas without a daily goal).
class IbadahProgressTile extends StatelessWidget {
  final IbadahProgress progress;
  final VoidCallback onTap;

  const IbadahProgressTile({
    super.key,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);
    final (icon, name) = _getMeta(progress.type, strings);
    final valueText = ReportFormatters.formatIbadahProgressValue(progress, strings);

    final bool isMuted = !progress.hasTarget;
    final double ratio = progress.hasTarget ? progress.ratio : 0.0;

    final semanticsLabel = isMuted
        ? '$name, ${strings.noGoal}'
        : '$name, ${progress.completed} of ${progress.target}';

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  // 1. Icon Badge (Soft Green rounded box)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isMuted
                          ? const Color(0xFFF1F5F9)
                          : const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 20,
                        color: isMuted
                            ? const Color(0xFF94A3B8)
                            : AppColors.primaryLight,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 2. Category Name
                  SizedBox(
                    width: 60,
                    child: Text(
                      name,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isMuted
                            ? AppColors.onSurfaceMuted
                            : AppColors.onSurfaceStrong,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // 3. Linear Progress Bar
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        height: 7,
                        color: const Color(0xFFE2E8F0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: ratio.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isMuted
                                    ? Colors.transparent
                                    : AppColors.primaryMedium,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 4. Value Text (e.g. "4 / 5" or "No goal")
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 56),
                    child: Text(
                      valueText,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isMuted
                            ? AppColors.onSurfaceMuted
                            : AppColors.onSurfaceSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  (IconData, String) _getMeta(IbadahType type, LocalizedStrings strings) {
    switch (type) {
      case IbadahType.salah:
        return (Icons.mosque_rounded, strings.ibadahSalah);
      case IbadahType.quran:
        return (Icons.menu_book_rounded, strings.ibadahQuran);
      case IbadahType.dhikr:
        return (Icons.flare_rounded, strings.ibadahDhikr);
      case IbadahType.duas:
        return (Icons.front_hand_rounded, strings.ibadahDuas);
      case IbadahType.habits:
        return (Icons.spa_rounded, strings.ibadahHabits);
    }
  }
}
