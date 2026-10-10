import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/di/providers.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../features/home/presentation/providers/home_state_provider.dart';
import '../../../../features/home/presentation/widgets/home_app_bar.dart';
import '../../../../features/home/presentation/widgets/home_background.dart';
import '../../../../features/home/presentation/widgets/home_sidebar.dart';
import '../utils/journal_theme.dart';
import '../widgets/journal_card.dart';

class JournalListScreen extends ConsumerStatefulWidget {
  const JournalListScreen({super.key});

  @override
  ConsumerState<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends ConsumerState<JournalListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ── Resolve active app mode (mirrors home_screen.dart logic) ──────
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

    // ── Journal list state ─────────────────────────────────────────────
    final listState   = ref.watch(journalListNotifierProvider);
    final notifier    = ref.read(journalListNotifierProvider.notifier);
    final isSearching = listState.searchQuery.isNotEmpty;
    final displayList = isSearching ? listState.searchResults : listState.journals;

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Exact same AppBar as home_screen: drawer + logo + Qibla + bell
              const HomeAppBar(isDark: true),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'My Journal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Write, reflect and keep track\nof your spiritual journey.',
                  style: TextStyle(
                    color: Color(0xFFD1FAE5),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        bodyContent: Container(
          color: theme.sheetBackground,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Search Row ────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.cardBorder),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: notifier.search,
                          style: TextStyle(color: theme.titleText, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search journal entries...',
                            hintStyle: TextStyle(
                              color: theme.subtext.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.search_rounded, color: theme.subtext, size: 20),
                            suffixIcon: isSearching
                                ? IconButton(
                                    icon: Icon(Icons.close_rounded, color: theme.subtext, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      notifier.search('');
                                    },
                                  )
                                : Icon(Icons.tune_rounded, color: theme.subtext, size: 20),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    if (isSearching) ...[
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          notifier.search('');
                        },
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: theme.accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),

                // ── Count + Sort header ───────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${displayList.length} ${isSearching ? "Results" : "Entries"}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.titleText,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Newest First',
                          style: TextStyle(fontSize: 12, color: theme.subtext),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: theme.subtext),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── List / Loading / Empty ────────────────────────────────
                if (listState.isLoading)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40.0),
                      child: CircularProgressIndicator(color: theme.accent),
                    ),
                  )
                else if (displayList.isEmpty && !isSearching)
                  Expanded(child: _EmptyState(theme: theme))
                else
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.floatingNavBarContentPadding,
                      ),
                      itemCount: displayList.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final journal = displayList[index];
                        return JournalCard(
                          journal: journal,
                          theme: theme,
                          onTap: () => context.push(
                            RouteNames.journalViewPath.replaceFirst(':id', journal.id),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: (displayList.isNotEmpty || isSearching)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: FloatingActionButton.extended(
                backgroundColor: theme.accent,
                icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                label: const Text(
                  'New Journal',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                onPressed: () => context.push(RouteNames.journalNewPath),
              ),
            )
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Empty State widget
// ---------------------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  final JournalTheme theme;
  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 72,
            color: theme.accent.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 20),
          Text(
            'No Journal Entries Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.titleText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start writing your thoughts,\nreflections and experiences\nto keep track of your spiritual\njourney and personal growth.',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.subtext, height: 1.5, fontSize: 14),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text(
              'Write Your First Journal',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: () => context.push(RouteNames.journalNewPath),
          ),
        ],
      ),
    );
  }
}
