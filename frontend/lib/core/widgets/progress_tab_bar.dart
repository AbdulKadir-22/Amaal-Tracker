import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/localization/app_strings_localized.dart';
import '../../app/router/route_names.dart';
import '../../app/theme/app_colors.dart';
import '../../constants/enums/app_language.dart';
import 'package:go_router/go_router.dart';

/// Available tabs in the Progress module section.
enum ProgressTab {
  overview,
  reports,
  prayer,
  quranDhikr,
  achievements,
  share,
}

/// Reusable horizontal tab bar for the Progress section.
///
/// Houses 6 tabs: Overview, Reports, Prayer, Quran & Dhikr, Achievements, Share.
/// Displays an icon above each label.
/// The selected tab is styled as a dark green pill with white icon/label.
/// Ensures touch targets >= 48dp, supports horizontal scrolling for narrow screens,
/// and automatically scrolls the selected tab into view.
class ProgressTabBar extends StatefulWidget {
  /// The currently active tab.
  final ProgressTab selectedTab;

  /// Optional custom callback when a tab is tapped.
  /// If null, [ProgressTabNavigation.handleTabSelection] is called.
  final ValueChanged<ProgressTab>? onTabSelected;

  const ProgressTabBar({
    super.key,
    required this.selectedTab,
    this.onTabSelected,
  });

  @override
  State<ProgressTabBar> createState() => _ProgressTabBarState();
}

class _ProgressTabBarState extends State<ProgressTabBar> {
  final ScrollController _scrollController = ScrollController();
  final Map<ProgressTab, GlobalKey> _itemKeys = {
    for (final tab in ProgressTab.values) tab: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToActiveTab();
    });
  }

  @override
  void didUpdateWidget(covariant ProgressTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTab != widget.selectedTab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToActiveTab();
      });
    }
  }

  void _scrollToActiveTab() {
    final key = _itemKeys[widget.selectedTab];
    final context = key?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        alignment: 0.5,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(
      // Falls back safely if not wrapped in Riverpod language provider
      AppLanguage.english,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: ProgressTab.values.map((tab) {
            return _buildTabItem(context, tab, strings);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    ProgressTab tab,
    LocalizedStrings strings,
  ) {
    final isSelected = tab == widget.selectedTab;
    final (icon, label) = _getTabMeta(tab, strings);

    return Padding(
      key: _itemKeys[tab],
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label tab',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (widget.onTabSelected != null) {
                widget.onTabSelected!(tab);
              } else {
                ProgressTabNavigation.handleTabSelection(
                  context,
                  tab,
                  widget.selectedTab,
                );
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              constraints: const BoxConstraints(
                minHeight: 52,
                minWidth: 68,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryDark
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryDark.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected
                        ? Colors.white
                        : AppColors.onSurfaceMuted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : AppColors.onSurfaceMuted,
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

  (IconData, String) _getTabMeta(ProgressTab tab, LocalizedStrings strings) {
    switch (tab) {
      case ProgressTab.overview:
        return (Icons.poll_rounded, strings.progressTabOverview);
      case ProgressTab.reports:
        return (Icons.calendar_month_rounded, strings.progressTabReports);
      case ProgressTab.prayer:
        return (Icons.mosque_rounded, strings.progressTabPrayer);
      case ProgressTab.quranDhikr:
        return (Icons.menu_book_rounded, strings.progressTabQuranDhikr);
      case ProgressTab.achievements:
        return (Icons.emoji_events_outlined, strings.progressTabAchievements);
      case ProgressTab.share:
        return (Icons.share_outlined, strings.progressTabShare);
    }
  }
}

/// Central routing handler for Progress tabs.
///
/// Ensures tab switching REPLACES the current route (via [context.go])
/// without stacking navigation history, while un-implemented tabs display
/// a friendly non-crashing snackbar.
class ProgressTabNavigation {
  /// Route paths for registered Progress screens.
  static const Map<ProgressTab, String> tabRoutes = {
    ProgressTab.overview: RouteNames.progressPath,
    ProgressTab.reports: RouteNames.reportsPath,
    ProgressTab.prayer: RouteNames.prayerPath,
    ProgressTab.quranDhikr: RouteNames.quranDhikrPath,
    ProgressTab.achievements: RouteNames.achievementsPath,
    ProgressTab.share: RouteNames.shareProgressPath,
  };

  /// Dispatches navigation or coming-soon feedback.
  static void handleTabSelection(
    BuildContext context,
    ProgressTab targetTab,
    ProgressTab currentTab,
  ) {
    if (targetTab == currentTab) return;

    final route = tabRoutes[targetTab];
    if (route != null) {
      context.go(route);
    } else {
      final label = _tabLabel(targetTab);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label tab coming soon'),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  static String _tabLabel(ProgressTab tab) {
    switch (tab) {
      case ProgressTab.overview:
        return 'Overview';
      case ProgressTab.reports:
        return 'Reports';
      case ProgressTab.prayer:
        return 'Prayer';
      case ProgressTab.quranDhikr:
        return 'Quran & Dhikr';
      case ProgressTab.achievements:
        return 'Achievements';
      case ProgressTab.share:
        return 'Share';
    }
  }
}
