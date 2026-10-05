import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/dua_entity.dart';
import '../providers/dua_provider.dart';
import '../widgets/custom_dua_item.dart';
import '../widgets/dua_header.dart';
import '../widgets/dua_tab_bar.dart';
import '../widgets/my_dua_list.dart';

class MyDuasScreen extends ConsumerStatefulWidget {
  const MyDuasScreen({super.key});

  @override
  ConsumerState<MyDuasScreen> createState() => _MyDuasScreenState();
}

class _MyDuasScreenState extends ConsumerState<MyDuasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(duaNotifierProvider.notifier).loadMyDuas();
    });
  }

  void _navigateToDetail(DuaEntity dua, List<DuaEntity> siblingList) {
    context.pushNamed(
      RouteNames.duaDetail,
      extra: {'duaId': dua.id, 'siblingList': siblingList},
    );
  }

  void _navigateToAddCustomDua() {
    context.pushNamed(RouteNames.addCustomDua);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(duaNotifierProvider);
    final notifier = ref.read(duaNotifierProvider.notifier);
    final homeState = ref.watch(homeStateProvider);

    // Mode-aware background
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female && homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final Color sheetColor = switch (bgMode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => RamadanColors.background,
    };

    // Map category ID to name
    final categoryNames = <int, String>{
      for (final cat in state.categories) cat.id: cat.name,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ── Mode-aware Header ──
          DuaHeader(
            mode: bgMode,
            title: 'My Duas',
            subtitle: 'Your saved, favourite and custom duas.',
            leading: InkWell(
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                ),
                child: const Icon(Icons.menu_rounded, color: Colors.white, size: 20),
              ),
            ),
            actions: [
              // Qibla shortcut
              InkWell(
                onTap: () => context.pushNamed(RouteNames.qibla),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: const Icon(Icons.explore_outlined, color: Colors.white, size: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Qibla',
                      style: GoogleFonts.inter(
                        fontSize: 9.5,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Notifications
              InkWell(
                onTap: () => context.pushNamed(RouteNames.notifications),
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accentGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Content Sheet ──
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tab Bar
                    DuaTabBar(
                      activeTab: state.activeTab,
                      onTabChanged: (tab) => notifier.setActiveTab(tab),
                    ),

                    const SizedBox(height: 18),

                    // Section header
                    _buildSectionHeader(context, state.activeTab),

                    const SizedBox(height: 12),

                    // Active Tab Content
                    if (state.activeTab == MyDuaTab.bookmarks)
                      MyDuaList(
                        duas: state.bookmarkedDuas,
                        categoryNames: categoryNames,
                        onDuaTap: (dua) => _navigateToDetail(dua, state.bookmarkedDuas),
                        emptyMessage: 'No bookmarked duas yet. Save duas from list or detail screen.',
                        headerActionCard: _buildCreateCustomDuaCard(),
                      )
                    else if (state.activeTab == MyDuaTab.favorites)
                      MyDuaList(
                        duas: state.favoriteDuas,
                        categoryNames: categoryNames,
                        onDuaTap: (dua) => _navigateToDetail(dua, state.favoriteDuas),
                        emptyMessage: 'No favourite duas yet. Heart duas to add them here.',
                        headerActionCard: _buildCreateCustomDuaCard(),
                      )
                    else
                      _buildCustomDuasTabContent(context, state, notifier),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Sticky Create Dua FAB (outside scroll, above nav bar) ──
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FloatingActionButton(
          onPressed: _navigateToAddCustomDua,
          backgroundColor: AppColors.primaryLight,
          elevation: 4,
          child: const Icon(Icons.edit_outlined, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, MyDuaTab tab) {
    final String title = switch (tab) {
      MyDuaTab.bookmarks => 'Bookmarked Duas',
      MyDuaTab.favorites => 'Favourite Duas',
      MyDuaTab.custom => 'My Custom Duas',
    };

    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const Spacer(),

        if (tab == MyDuaTab.custom) ...[
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sort custom duas')),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sort',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.swap_vert_rounded, size: 16, color: AppColors.primaryLight),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],

        InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edit list mode')),
            );
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Edit',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primaryLight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomDuasTabContent(
    BuildContext context,
    DuaState state,
    DuaNotifier notifier,
  ) {
    if (state.customDuas.isEmpty) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RamadanColors.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF7F1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.primaryLight,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No custom duas created yet.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Create your personal duas and access them anytime.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.onSurfaceMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildCreateCustomDuaCard(),
        ],
      );
    }

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.customDuas.length,
          itemBuilder: (context, index) {
            final customDua = state.customDuas[index];
            return CustomDuaItem(
              dua: customDua,
              onTap: () {
                final asDua = customDua.toDuaEntity();
                final siblings = state.customDuas.map((c) => c.toDuaEntity()).toList();
                _navigateToDetail(asDua, siblings);
              },
              onEdit: () => context.pushNamed(RouteNames.addCustomDua, extra: customDua),
              onDelete: () async {
                await notifier.deleteCustomDua(customDua.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Custom dua deleted.')),
                  );
                }
              },
            );
          },
        ),
        const SizedBox(height: 4),
        _buildCreateCustomDuaCard(),
      ],
    );
  }

  Widget _buildCreateCustomDuaCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RamadanColors.border),
      ),
      child: InkWell(
        onTap: _navigateToAddCustomDua,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF7F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.edit_square, color: AppColors.primaryLight, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Your Own Dua',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Write your personal dua in any language.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
