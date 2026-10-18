import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../../../core/widgets/progress_section_header.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../utils/report_detail_formatters.dart';

/// Header widget for the Report Detail screen.
///
/// Wraps the shared [ProgressSectionHeader] with back button navigation,
/// localized category title (e.g. "Salah Report"), date range subtitle,
/// and a category icon badge.
class ReportDetailHeader extends StatelessWidget {
  final IbadahType type;
  final String dateRange;
  final VoidCallback? onBackTap;

  const ReportDetailHeader({
    super.key,
    required this.type,
    required this.dateRange,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);
    final title = ReportDetailFormatters.resolveCategoryTitle(type, strings);
    final subtitle = '${strings.reportsTitle} • $dateRange';

    return ProgressSectionHeader(
      title: title,
      subtitle: subtitle,
      showBackButton: true,
      onBackTap: onBackTap ?? () => context.pop(),
      trailing: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
        ),
        child: Center(
          child: Icon(
            _resolveCategoryIcon(type),
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }

  IconData _resolveCategoryIcon(IbadahType type) {
    switch (type) {
      case IbadahType.salah:
        return Icons.mosque_rounded;
      case IbadahType.quran:
        return Icons.menu_book_rounded;
      case IbadahType.dhikr:
        return Icons.flare_rounded;
      case IbadahType.duas:
        return Icons.front_hand_rounded;
      case IbadahType.habits:
        return Icons.spa_rounded;
    }
  }
}
