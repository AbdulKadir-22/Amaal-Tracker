import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/surah_entity.dart';
import '../../../../app/di/providers.dart';
import '../providers/surah_list_provider.dart';
import '../widgets/juz_list_item.dart';
import '../widgets/quran_navigation_selector.dart';
import '../widgets/surah_list_item.dart';
import '../widgets/surah_search_bar.dart';
import 'quran_reader_args.dart';

/// Screen allowing users to browse, search, and toggle all 114 Surahs and 30 Juz.
///
/// Binds directly to [surahListNotifierProvider] and pushes [RouteNames.quranReader].
class SurahListScreen extends ConsumerStatefulWidget {
  final int? initialAyah;
  final SurahListViewMode? initialViewMode;

  const SurahListScreen({
    super.key,
    this.initialAyah,
    this.initialViewMode,
  });

  @override
  ConsumerState<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends ConsumerState<SurahListScreen> {
  bool _isSortAscending = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(surahListNotifierProvider.notifier);
      final currentState = ref.read(surahListNotifierProvider);
      if (currentState.allSurahs.isEmpty) {
        notifier.load();
      }
      if (widget.initialViewMode != null) {
        notifier.setViewMode(widget.initialViewMode!);
      }
    });
  }

  void _openSurah(SurahEntity surah) {
    FocusScope.of(context).unfocus();
    context.pushNamed(
      RouteNames.quranReader,
      extra: QuranReaderArgs(
        surahId: surah.id,
        ayahNumber: widget.initialAyah,
      ),
    );
  }

  void _openJuz(int juzId) {
    FocusScope.of(context).unfocus();
    context.pushNamed(
      RouteNames.quranReader,
      extra: QuranReaderArgs(
        juz: juzId,
      ),
    );
  }

  String _lookupSurahName(int surahId, List<SurahEntity> allSurahs) {
    for (final s in allSurahs) {
      if (s.id == surahId) return s.nameTransliteration;
    }
    return 'Surah $surahId';
  }

  String _localizeRevelation(String rawType, LocalizedStrings s) {
    final lower = rawType.toLowerCase();
    if (lower.contains('makk') || lower.contains('mecc')) {
      return s.quranMeccan;
    } else if (lower.contains('madin') || lower.contains('medin')) {
      return s.quranMedinan;
    }
    return rawType;
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final surahState = ref.watch(surahListNotifierProvider);
    final s = LocalizedStrings.of(ref.watch(languageProvider));

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final isSurahMode = surahState.viewMode == SurahListViewMode.surah;

    // Apply sorting
    final List<SurahEntity> displayedSurahs = List.from(surahState.filteredSurahs);
    if (!_isSortAscending) {
      displayedSurahs.sort((a, b) => b.id.compareTo(a.id));
    } else {
      displayedSurahs.sort((a, b) => a.id.compareTo(b.id));
    }

    final List<dynamic> displayedJuz = List.from(surahState.filteredJuzList);
    if (!_isSortAscending) {
      displayedJuz.sort((a, b) => b.id.compareTo(a.id));
    } else {
      displayedJuz.sort((a, b) => a.id.compareTo(b.id));
    }

    final int totalCount = isSurahMode ? displayedSurahs.length : displayedJuz.length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Back Button ──
              InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // ── Title & Subtitle ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.quranSurahListTitle,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.quranSurahListSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFFD1FAE5),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // ── Spiritual Accent: Crescent Moon ──
              Transform.rotate(
                angle: -0.3,
                child: const Icon(
                  Icons.nightlight_round,
                  color: Color(0xFFFDE047),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
        bodyContent: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // ── Top Controls: Selector & Search Bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    QuranNavigationSelector(
                      selectedMode: surahState.viewMode,
                      onModeChanged: (mode) {
                        ref
                            .read(surahListNotifierProvider.notifier)
                            .setViewMode(mode);
                      },
                      surahLabel: s.quranTabSurah,
                      juzLabel: s.quranTabJuz,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SurahSearchBar(
                        hintText: s.quranSearchSurahHint,
                        initialValue: surahState.query,
                        onChanged: (query) {
                          ref
                              .read(surahListNotifierProvider.notifier)
                              .search(query);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ── List Header & Sort Action ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSurahMode ? s.quranAllSurahs : s.quranAllJuz,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurfaceStrong,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isSurahMode
                                ? '$totalCount ${s.surahsTitle}'
                                : '$totalCount ${s.juzTitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isSortAscending = !_isSortAscending;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_vert_rounded,
                              size: 16,
                              color: Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isSortAscending
                                  ? s.quranSortNumberAsc
                                  : s.quranSortNumberDesc,
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ── Main Content Area ──
              Expanded(
                child: surahState.isLoading && surahState.allSurahs.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF16A34A),
                        ),
                      )
                    : surahState.errorMessage != null &&
                            surahState.allSurahs.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.error,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    surahState.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () {
                                      ref
                                          .read(
                                              surahListNotifierProvider.notifier)
                                          .load();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF16A34A),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(s.quranRetry),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : totalCount == 0
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.search_off_rounded,
                                        size: 44,
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        isSurahMode
                                            ? '${s.quranNoSurahsFound}${surahState.query.isNotEmpty ? ' "${surahState.query}"' : ''}'
                                            : '${s.quranNoJuzFound}${surahState.query.isNotEmpty ? ' "${surahState.query}"' : ''}',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.floatingNavBarContentPadding,
                                ),
                                itemExtent: 72.0,
                                itemCount: totalCount,
                                itemBuilder: (context, index) {
                                  if (isSurahMode) {
                                    final surah = displayedSurahs[index];
                                    return SurahListItem(
                                      surah: surah,
                                      onTap: () => _openSurah(surah),
                                      ayahCountLabel: s.quranAyahsUnit,
                                      revelationTypeLabel:
                                          _localizeRevelation(
                                              surah.revelationType, s),
                                    );
                                  } else {
                                    final juz = displayedJuz[index];
                                    return JuzListItem(
                                      juz: juz,
                                      startSurahName: _lookupSurahName(
                                        juz.startSurahId,
                                        surahState.allSurahs,
                                      ),
                                      onTap: () => _openJuz(juz.id),
                                      juzLabel: s.juzTitle,
                                      pageLabel: s.pagePrefix,
                                      startsAtLabel: s.quranStartsAt,
                                    );
                                  }
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
