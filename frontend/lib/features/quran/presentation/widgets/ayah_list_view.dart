import 'dart:async';
import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import 'ayah_action_menu.dart';
import 'ayah_card.dart';
import 'bismillah_card.dart';

class AyahListView extends StatefulWidget {
  final List<AyahEntity> ayahs;
  final SurahEntity? currentSurah;
  final int initialAyahNumber;
  final double fontSize;
  final bool showTranslation;
  final Set<int> bookmarkedAyahs;
  final void Function(int surahId, int ayahNumber) onAyahVisible;
  final void Function(AyahEntity ayah) onToggleBookmark;
  final void Function(AyahEntity ayah) onSetAsLastRead;
  final void Function(AyahEntity ayah)? onShare;

  const AyahListView({
    super.key,
    required this.ayahs,
    this.currentSurah,
    this.initialAyahNumber = 1,
    required this.fontSize,
    required this.showTranslation,
    required this.bookmarkedAyahs,
    required this.onAyahVisible,
    required this.onToggleBookmark,
    required this.onSetAsLastRead,
    this.onShare,
  });

  @override
  State<AyahListView> createState() => AyahListViewState();
}

class AyahListViewState extends State<AyahListView> {
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener = ItemPositionsListener.create();

  int? _highlightedAyah;
  Timer? _highlightTimer;
  Timer? _visibilityDebounceTimer;

  bool get _hasBismillahHeader {
    if (widget.currentSurah == null) return false;
    final surahId = widget.currentSurah!.id;
    return surahId != 1 && surahId != 9;
  }

  int get _initialScrollIndex {
    if (widget.initialAyahNumber <= 1 || widget.ayahs.isEmpty) return 0;
    int index = widget.ayahs.indexWhere((a) => a.ayahNumber == widget.initialAyahNumber);
    if (index == -1) return 0;
    return _hasBismillahHeader ? index + 1 : index;
  }

  @override
  void initState() {
    super.initState();
    _positionsListener.itemPositions.addListener(_onScrollPositionsChanged);

    if (widget.initialAyahNumber > 1) {
      _highlightedAyah = widget.initialAyahNumber;
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _highlightedAyah = null);
      });
    }
  }

  void jumpToAyah(int ayahNumber) {
    if (widget.ayahs.isEmpty) return;
    int index = widget.ayahs.indexWhere((a) => a.ayahNumber == ayahNumber);
    if (index == -1) return;
    if (_hasBismillahHeader) index += 1;

    if (_scrollController.isAttached) {
      _scrollController.jumpTo(index: index);
    }
    setState(() => _highlightedAyah = ayahNumber);
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlightedAyah = null);
    });
  }

  void _onScrollPositionsChanged() {
    final positions = _positionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    // Find the item closest to top
    final topItem = positions.reduce((min, p) => p.itemLeadingEdge < min.itemLeadingEdge ? min : p);
    int ayahIndex = topItem.index;
    if (_hasBismillahHeader) {
      ayahIndex -= 1;
    }
    if (ayahIndex >= 0 && ayahIndex < widget.ayahs.length) {
      final visibleAyah = widget.ayahs[ayahIndex];
      _visibilityDebounceTimer?.cancel();
      _visibilityDebounceTimer = Timer(const Duration(milliseconds: 250), () {
        widget.onAyahVisible(visibleAyah.surahId, visibleAyah.ayahNumber);
      });
    }
  }

  @override
  void dispose() {
    _positionsListener.itemPositions.removeListener(_onScrollPositionsChanged);
    _highlightTimer?.cancel();
    _visibilityDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasBismillah = _hasBismillahHeader;
    final totalItems = widget.ayahs.length + (hasBismillah ? 1 : 0);

    return ScrollablePositionedList.builder(
      initialScrollIndex: _initialScrollIndex,
      itemScrollController: _scrollController,
      itemPositionsListener: _positionsListener,
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index < 0 || index >= totalItems) {
          return const SizedBox.shrink();
        }
        if (hasBismillah && index == 0) {
          return const BismillahCard();
        }

        final ayahIndex = hasBismillah ? index - 1 : index;
        if (ayahIndex < 0 || ayahIndex >= widget.ayahs.length) {
          return const SizedBox.shrink();
        }
        final ayah = widget.ayahs[ayahIndex];
        final isHighlighted = _highlightedAyah == ayah.ayahNumber;
        final isBookmarked = widget.bookmarkedAyahs.contains(ayah.ayahNumber);

        return AyahCard(
          ayah: ayah,
          surah: widget.currentSurah,
          fontSize: widget.fontSize,
          showTranslation: widget.showTranslation,
          isHighlighted: isHighlighted,
          onTap: () {
            setState(() {
              _highlightedAyah = (_highlightedAyah == ayah.ayahNumber) ? null : ayah.ayahNumber;
            });
          },
          onActionMenu: () {
            AyahActionMenu.show(
              context,
              ayah: ayah,
              surah: widget.currentSurah,
              isBookmarked: isBookmarked,
              onToggleBookmark: () => widget.onToggleBookmark(ayah),
              onSetAsLastRead: () => widget.onSetAsLastRead(ayah),
              onShare: widget.onShare != null ? () => widget.onShare!(ayah) : null,
            );
          },
        );
      },
    );
  }
}
