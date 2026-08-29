import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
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
      extra: {
        'duaId': dua.id,
        'siblingList': siblingList,
      },
    );
  }

  void _navigateToAddCustomDua() {
    context.pushNamed(RouteNames.addCustomDua);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(duaNotifierProvider);
    final notifier = ref.read(duaNotifierProvider.notifier);

    // Map category ID to name for category lookup
    final categoryNames = <int, String>{
      for (final cat in state.categories) cat.id: cat.name,
    };

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              DuaHeader(
                title: 'My Duas',
                subtitle: 'Your saved, favorite and custom duas.',
                leading: InkWell(
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Menu tapped')),
                      );
                    }
                  },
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
                      Icons.menu_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                actions: [
                  // Qibla Action Icon
                  InkWell(
                    onTap: () {
                      context.pushNamed(RouteNames.qibla);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Icon(
                            Icons.explore_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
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

                  // Notifications Bell Action Icon
                  InkWell(
                    onTap: () {
                      context.pushNamed(RouteNames.notifications);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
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
                              color: Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Expanded Content Area
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFDF7),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tab Bar
                        DuaTabBar(
                          activeTab: state.activeTab,
                          onTabChanged: (tab) => notifier.setActiveTab(tab),
                        ),

                        const SizedBox(height: 18),

                        // Section Title & Header Actions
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
                            emptyMessage: 'No favorite duas yet. Heart duas to add them here.',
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

          // Floating Action Button for Create Custom Dua
          Positioned(
            bottom: 24,
            right: 20,
            child: FloatingActionButton(
              onPressed: _navigateToAddCustomDua,
              backgroundColor: const Color(0xFF287948),
              elevation: 4,
              child: const Icon(
                Icons.edit_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, MyDuaTab tab) {
    String title;
    switch (tab) {
      case MyDuaTab.bookmarks:
        title = 'Bookmarked Duas';
        break;
      case MyDuaTab.favorites:
        title = 'Favorite Duas';
        break;
      case MyDuaTab.custom:
        title = 'My Custom Duas';
        break;
    }

    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF17352B),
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
                    color: const Color(0xFF287948),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.swap_vert_rounded,
                  size: 16,
                  color: Color(0xFF287948),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],

        // Edit Action Top-Right
        InkWell(
          onTap: () {
            // Edit mode toggle or bulk-edit TODO stub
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
                  color: const Color(0xFF287948),
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.edit_note_rounded,
                size: 18,
                color: Color(0xFF287948),
              ),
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
              border: Border.all(color: const Color(0xFFEFF3EF)),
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
                    color: Color(0xFF287948),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No custom duas created yet.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF17352B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Create your personal duas and access them anytime.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: const Color(0xFF6B7C73),
                  ),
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
                context.pushNamed(
                  RouteNames.addCustomDua,
                  extra: customDua,
                );
              },
              onEdit: () {
                context.pushNamed(
                  RouteNames.addCustomDua,
                  extra: customDua,
                );
              },
              onDelete: () async {
                await notifier.deleteCustomDua(customDua.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Custom dua deleted successfully.')),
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
        border: Border.all(color: const Color(0xFFE2EEE6)),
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
                child: const Icon(
                  Icons.edit_square,
                  color: Color(0xFF287948),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Your Own Dua',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF17352B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Add your personal duas and keep them with you always.',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        color: const Color(0xFF6B7C73),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB0BEB7),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
