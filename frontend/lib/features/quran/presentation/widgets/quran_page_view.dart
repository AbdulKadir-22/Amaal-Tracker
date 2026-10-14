import 'package:flutter/material.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import 'mushaf_page.dart';

typedef PageLoader = Future<List<AyahEntity>> Function(int pageNumber);
typedef SurahLoader = Future<SurahEntity?> Function(int surahId);

class QuranPageView extends StatefulWidget {
  final int initialPage;
  final double fontSize;
  final PageLoader pageLoader;
  final SurahLoader surahLoader;
  final void Function(int page, List<AyahEntity> ayahs) onPageChanged;
  final ValueChanged<AyahEntity> onAyahTap;

  const QuranPageView({
    super.key,
    required this.initialPage,
    required this.fontSize,
    required this.pageLoader,
    required this.surahLoader,
    required this.onPageChanged,
    required this.onAyahTap,
  });

  @override
  State<QuranPageView> createState() => QuranPageViewState();
}

class QuranPageViewState extends State<QuranPageView> {
  late PageController _pageController;
  final Map<int, List<AyahEntity>> _pageCache = {};
  final Map<int, SurahEntity?> _surahCache = {};
  final Set<int> _loadingPages = {};
  int _currentPage = 1;
  int? _highlightedAyah;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadPage(_currentPage);
    _prefetchAdjacent(_currentPage);
  }

  @override
  void didUpdateWidget(covariant QuranPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != oldWidget.initialPage &&
        widget.initialPage != _currentPage) {
      jumpToPage(widget.initialPage);
    }
  }

  void jumpToPage(int page) {
    final clamped = page.clamp(1, 604);
    _currentPage = clamped;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(clamped - 1);
      }
      _loadPage(clamped);
      _prefetchAdjacent(clamped);
    });
  }

  void nextPage() {
    if (_currentPage < 604) {
      jumpToPage(_currentPage + 1);
    }
  }

  void previousPage() {
    if (_currentPage > 1) {
      jumpToPage(_currentPage - 1);
    }
  }

  void setHighlightedAyah(int? ayahNumber) {
    setState(() => _highlightedAyah = ayahNumber);
  }

  Future<void> _loadPage(int page) async {
    if (_pageCache.containsKey(page) || _loadingPages.contains(page)) return;

    _loadingPages.add(page);
    try {
      final ayahs = await widget.pageLoader(page);
      _pageCache[page] = ayahs;
      if (ayahs.isNotEmpty) {
        final surahId = ayahs.first.surahId;
        if (!_surahCache.containsKey(surahId)) {
          final surah = await widget.surahLoader(surahId);
          _surahCache[surahId] = surah;
        }
      }
      if (mounted) {
        setState(() {});
        if (page == _currentPage) {
          widget.onPageChanged(page, ayahs);
        }
      }
    } catch (_) {
      // Handled in UI
    } finally {
      _loadingPages.remove(page);
    }
  }

  void _prefetchAdjacent(int page) {
    if (page > 1) _loadPage(page - 1);
    if (page < 604) _loadPage(page + 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      reverse: true, // Physical right-to-left Mushaf page turning
      itemCount: 604,
      onPageChanged: (pageIndex) {
        final pageNum = pageIndex + 1;
        _currentPage = pageNum;
        setState(() {
          _highlightedAyah = null; // Clear highlight on page turn
        });
        final cached = _pageCache[pageNum];
        if (cached != null) {
          widget.onPageChanged(pageNum, cached);
        } else {
          _loadPage(pageNum);
        }
        _prefetchAdjacent(pageNum);
      },
      itemBuilder: (context, pageIndex) {
        final pageNum = pageIndex + 1;
        final ayahs = _pageCache[pageNum];

        if (ayahs == null) {
          _loadPage(pageNum);
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final surahId = ayahs.isNotEmpty ? ayahs.first.surahId : 1;
        final surah = _surahCache[surahId];

        return MushafPage(
          pageNumber: pageNum,
          ayahs: ayahs,
          currentSurah: surah,
          fontSize: widget.fontSize,
          highlightedAyahNumber: _highlightedAyah,
          onAyahTap: (ayah) {
            setState(() {
              _highlightedAyah = ayah.ayahNumber;
            });
            widget.onAyahTap(ayah);
          },
          onTapBackground: () {
            if (_highlightedAyah != null) {
              setState(() => _highlightedAyah = null);
            }
          },
          onRetry: () => _loadPage(pageNum),
        );
      },
    );
  }
}
