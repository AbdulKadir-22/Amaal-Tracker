import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/di/providers.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../../../features/home/presentation/providers/home_state_provider.dart';
import '../../../../features/home/presentation/widgets/home_background.dart';
import '../utils/journal_theme.dart';

class ViewJournalScreen extends ConsumerWidget {
  final String journalId;
  const ViewJournalScreen({super.key, required this.journalId});

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ── Mode resolution ────────────────────────────────────────────────
    final homeState   = ref.watch(homeStateProvider);
    final isFemale    = homeState.gender == Gender.female;
    final isMenstrual = isFemale && homeState.isMenstrualModeActive;
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isMenstrual) {
      bgMode = HomeBackgroundMode.menstrual;
    }
    final theme = JournalTheme(bgMode);

    // ── Data ─────────────────────────────────────────────────────────
    final listState = ref.watch(journalListNotifierProvider);
    final journal   = listState.journals.firstWhere(
      (j) => j.id == journalId,
      orElse: () => throw Exception('Journal not found'),
    );

    final day     = journal.date.day.toString().padLeft(2, '0');
    final month   = _months[journal.date.month - 1];
    final year    = journal.date.year.toString();
    final timeStr = DateTimeFormatter.time(journal.date);

    return Scaffold(
      backgroundColor: theme.sheetBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryMedium,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Journal Entry',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              'Your thoughts and reflections',
              style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: Colors.white),
            onPressed: () => context.push(
              RouteNames.journalEditPath.replaceFirst(':id', journalId),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Date & time ──────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: theme.accent,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '$month $year',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.titleText,
                      ),
                    ),
                  ],
                ),
                Text(
                  timeStr,
                  style: TextStyle(fontSize: 12, color: theme.subtext),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Divider ──────────────────────────────────────────────────
            Divider(color: theme.cardBorder),
            const SizedBox(height: 12),

            // ── Title ────────────────────────────────────────────────────
            Text(
              journal.title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: theme.titleText,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 16),

            // ── Content ──────────────────────────────────────────────────
            Text(
              journal.content,
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: theme.subtext,
              ),
            ),

            // ── Key Reflections ───────────────────────────────────────────
            if (journal.keyReflections.isNotEmpty) ...[
              const SizedBox(height: 28),
              Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded, color: theme.accent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Key Reflections',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.titleText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...journal.keyReflections.map(
                (reflection) => Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: theme.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          reflection,
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.subtext,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),

            // ── Edit button at bottom ─────────────────────────────────────
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text(
                'Edit Journal',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              onPressed: () => context.push(
                RouteNames.journalEditPath.replaceFirst(':id', journalId),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
