import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../providers/quran_reader_provider.dart';
import '../widgets/ayah_action_menu.dart';
import '../widgets/ayah_list_view.dart';
import '../widgets/go_to_dialog.dart';
import '../widgets/quran_page_view.dart';
import '../widgets/quran_reader_app_bar.dart';
import '../widgets/quran_reader_controls.dart';
import '../widgets/quran_reader_selector_bar.dart';
import '../widgets/quran_selection_sheets.dart';
import '../widgets/reader_settings_sheet.dart';
import 'quran_reader_args.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  final QuranReaderArgs? args;

  const QuranReaderScreen({super.key, this.args});

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen>
    with WidgetsBindingObserver {
  final GlobalKey<QuranPageViewState> _pageViewKey = GlobalKey<QuranPageViewState>();
  final GlobalKey<AyahListViewState> _ayahListKey = GlobalKey<AyahListViewState>();
  List<SurahEntity> _allSurahs = [];
  late QuranReaderNotifier _readerNotifier;

  @override
  void initState() {
    super.initState();
    _readerNotifier = ref.read(quranReaderNotifierProvider.notifier);
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllSurahs();
      _initializeScope();
    });
  }

  Future<void> _loadAllSurahs() async {
    try {
      final repo = ref.read(quranRepositoryProvider);
      final surahs = await repo.getSurahs();
      if (mounted) setState(() => _allSurahs = surahs);
    } catch (_) {}
  }

  Future<void> _initializeScope() async {
    final notifier = _readerNotifier;
    final args = widget.args;

    if (args != null) {
      if (args.surahId != null) {
        await notifier.openSurah(args.surahId!, initialAyah: args.ayahNumber);
        return;
      } else if (args.page != null) {
        await notifier.openPage(args.page!);
        return;
      } else if (args.juz != null) {
        await notifier.openJuz(args.juz!);
        return;
      }
    }

    // Fallback: check saved reading progress
    try {
      final repo = ref.read(quranRepositoryProvider);
      final progress = await repo.getReadingProgress();
      if (progress != null) {
        await notifier.openSurah(
          progress.lastSurahId,
          initialAyah: progress.lastAyahNumber,
        );
        return;
      }
    } catch (_) {}

    // Default: Surah 1
    await notifier.openSurah(1);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _readerNotifier.endSession();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _readerNotifier.endSession();
    super.dispose();
  }

  void _onToggleBookmark() {
    final state = ref.read(quranReaderNotifierProvider);
    final targetAyah = state.currentAyah;
    if (targetAyah != null) {
      ref.read(quranReaderNotifierProvider.notifier).toggleBookmark(targetAyah);
    }
  }

  void _onCopyPosition() {
    final state = ref.read(quranReaderNotifierProvider);
    final surahName = state.currentSurah?.nameTransliteration ?? 'Surah ${state.currentSurahId}';
    final text = '$surahName • Page ${state.currentPage} • Juz ${state.currentJuz} • Ayah ${state.currentAyahNumber}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Position copied: $text'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onSharePosition() {
    final state = ref.read(quranReaderNotifierProvider);
    final surahName = state.currentSurah?.nameTransliteration ?? 'Surah ${state.currentSurahId}';
    final text = 'Reading $surahName (Page ${state.currentPage}, Juz ${state.currentJuz}) on Amaal Tracker';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _setAsLastRead(AyahEntity ayah) async {
    try {
      final repo = ref.read(quranRepositoryProvider);
      final progress = ReadingProgressEntity(
        lastSurahId: ayah.surahId,
        lastAyahNumber: ayah.ayahNumber,
        lastPage: ayah.page,
        lastJuz: ayah.juz,
        totalAyahsRead: 0,
        updatedAt: DateTime.now(),
      );
      await repo.saveReadingProgress(progress);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Set as last read'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to set last read: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quranReaderNotifierProvider);
    final notifier = ref.read(quranReaderNotifierProvider.notifier);

    final surahName = state.currentSurah?.nameTransliteration ??
        (state.ayahs.isNotEmpty ? 'Surah ${state.ayahs.first.surahId}' : 'Surah ${state.currentSectionId}');
    final subtitle = 'Surah $surahName • Page ${state.currentPage} • Juz ${state.currentJuz}';
    final isBookmarked = state.isAyahBookmarked(state.currentSurahId, state.currentAyahNumber);

    final isPreviousEnabled = state.viewMode == ReaderViewMode.mushafPage
        ? state.currentPage > 1
        : state.currentSectionId > 1;

    final isNextEnabled = state.viewMode == ReaderViewMode.mushafPage
        ? state.currentPage < 604
        : switch (state.mode) {
            QuranReaderMode.surah => state.currentSectionId < 114,
            QuranReaderMode.page => state.currentSectionId < 604,
            QuranReaderMode.juz => state.currentSectionId < 30,
          };

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          notifier.endSession();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F6EE), // Warm ivory surface
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  // 1. Top App Bar
                  QuranReaderAppBar(
                    title: state.viewMode == ReaderViewMode.mushafPage
                        ? 'Mushaf view'
                        : 'Reading Session',
                    subtitle: subtitle,
                    isBookmarked: isBookmarked,
                    onBack: () => context.pop(),
                    onToggleBookmark: _onToggleBookmark,
                    onSwitchViewMode: () {
                      final targetMode = state.viewMode == ReaderViewMode.mushafPage
                          ? ReaderViewMode.ayahList
                          : ReaderViewMode.mushafPage;
                      notifier.setViewMode(targetMode);
                    },
                    onCopyPosition: _onCopyPosition,
                    onShare: _onSharePosition,
                  ),

                  // 2. Navigation Selector Bar
                  QuranReaderSelectorBar(
                    surahName: surahName,
                    pageNumber: state.currentPage,
                    juzNumber: state.currentJuz,
                    onTapSurah: () {
                      QuranSelectionSheets.showSurahPicker(
                        context: context,
                        surahs: _allSurahs,
                        currentSurahId: state.currentSurahId,
                        onSelect: (surahId) {
                          notifier.openSurah(surahId);
                        },
                      );
                    },
                    onTapPage: () {
                      QuranSelectionSheets.showPagePicker(
                        context: context,
                        currentPage: state.currentPage,
                        onSelect: (page) {
                          if (state.viewMode == ReaderViewMode.mushafPage) {
                            _pageViewKey.currentState?.jumpToPage(page);
                            notifier.onPageChanged(page);
                          } else {
                            notifier.openPage(page);
                          }
                        },
                      );
                    },
                    onTapJuz: () {
                      QuranSelectionSheets.showJuzPicker(
                        context: context,
                        currentJuz: state.currentJuz,
                        onSelect: (juz) {
                          notifier.openJuz(juz);
                        },
                      );
                    },
                  ),

                  // 3. Main Reading Area
                  Expanded(
                    child: _buildReaderBody(state, notifier),
                  ),
                ],
              ),

              // 4. Floating Bottom Controls Bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: QuranReaderControls(
                    isPreviousEnabled: isPreviousEnabled,
                    isNextEnabled: isNextEnabled,
                    onPrevious: () {
                      if (state.viewMode == ReaderViewMode.mushafPage) {
                        _pageViewKey.currentState?.previousPage();
                      } else {
                        notifier.previousSection();
                      }
                    },
                    onNext: () {
                      if (state.viewMode == ReaderViewMode.mushafPage) {
                        _pageViewKey.currentState?.nextPage();
                      } else {
                        notifier.nextSection();
                      }
                    },
                    onGoTo: () {
                      GoToDialog.show(
                        context,
                        surahs: _allSurahs,
                        currentSurahId: state.currentSurahId,
                        currentPage: state.currentPage,
                        currentJuz: state.currentJuz,
                        onJumpToAyah: (surahId, ayahNumber) async {
                          if (state.viewMode == ReaderViewMode.mushafPage) {
                            final page = await ref.read(quranRepositoryProvider).getPageForAyah(surahId, ayahNumber) ?? 1;
                            _pageViewKey.currentState?.jumpToPage(page);
                            _pageViewKey.currentState?.setHighlightedAyah(ayahNumber);
                            notifier.onPageChanged(page);
                          } else {
                            if (state.mode == QuranReaderMode.surah && state.currentSectionId == surahId) {
                              _ayahListKey.currentState?.jumpToAyah(ayahNumber);
                              notifier.jumpTo(ayahNumber);
                            } else {
                              await notifier.openSurah(surahId, initialAyah: ayahNumber);
                            }
                          }
                        },
                        onJumpToPage: (page) {
                          if (state.viewMode == ReaderViewMode.mushafPage) {
                            _pageViewKey.currentState?.jumpToPage(page);
                            notifier.onPageChanged(page);
                          } else {
                            notifier.openPage(page);
                          }
                        },
                        onJumpToJuz: (juz) {
                          notifier.openJuz(juz);
                        },
                      );
                    },
                    onSettings: () {
                      ReaderSettingsSheet.show(
                        context,
                        settings: state.settings,
                        onViewModeChanged: (mode) => notifier.setViewMode(mode),
                        onFontSizeChanged: (size) => notifier.setFontSize(size),
                        onShowTranslationChanged: (show) => notifier.setShowTranslation(show),
                        onReset: () => notifier.resetSettings(),
                      );
                    },
                    onPlay: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Audio playback coming soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReaderBody(QuranReaderState state, QuranReaderNotifier notifier) {
    if (state.isLoading && state.ayahs.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryMedium),
      );
    }

    if (state.errorMessage != null && state.ayahs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              state.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.onSurfaceStrong),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _initializeScope(),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryMedium),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: state.viewMode == ReaderViewMode.mushafPage
          ? QuranPageView(
              key: _pageViewKey,
              initialPage: state.currentPage,
              fontSize: state.settings.arabicFontSize,
              pageLoader: (page) => ref.read(quranRepositoryProvider).getAyahsByPage(page),
              surahLoader: (surahId) => ref.read(quranRepositoryProvider).getSurahById(surahId),
              onPageChanged: (page, ayahs) {
                final first = ayahs.isNotEmpty ? ayahs.first : null;
                final last = ayahs.isNotEmpty ? ayahs.last : null;
                notifier.onPageChanged(page, firstAyah: first, lastAyah: last);
              },
              onAyahTap: (ayah) {
                AyahActionMenu.show(
                  context,
                  ayah: ayah,
                  surah: state.currentSurah,
                  isBookmarked: state.isAyahBookmarked(ayah.surahId, ayah.ayahNumber),
                  onToggleBookmark: () => notifier.toggleBookmark(ayah),
                  onSetAsLastRead: () => _setAsLastRead(ayah),
                );
              },
            )
          : AyahListView(
              key: _ayahListKey,
              ayahs: state.ayahs,
              currentSurah: state.currentSurah,
              initialAyahNumber: state.currentAyahNumber,
              fontSize: state.settings.arabicFontSize,
              showTranslation: state.settings.showTranslation,
              bookmarkedAyahs: state.bookmarkedAyahNumbers,
              onAyahVisible: (surahId, ayahNumber) => notifier.onAyahVisible(surahId, ayahNumber),
              onToggleBookmark: (ayah) => notifier.toggleBookmark(ayah),
              onSetAsLastRead: (ayah) => _setAsLastRead(ayah),
            ),
    );
  }
}
