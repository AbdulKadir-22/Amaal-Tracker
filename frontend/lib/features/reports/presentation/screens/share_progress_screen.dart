import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../../core/widgets/progress_section_header.dart';
import '../../../../core/widgets/progress_tab_bar.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../../domain/models/report_period.dart';
import '../../domain/services/share_card_exporter.dart';
import '../models/share_card_theme.dart';
import '../providers/share_progress_provider.dart';
import '../widgets/share/share_category_checkboxes.dart';
import '../widgets/share/share_theme_selector.dart';
import '../widgets/share/shareable_card_preview.dart';

class ShareProgressScreen extends ConsumerStatefulWidget {
  const ShareProgressScreen({super.key});

  @override
  ConsumerState<ShareProgressScreen> createState() => _ShareProgressScreenState();
}

class _ShareProgressScreenState extends ConsumerState<ShareProgressScreen> {
  final GlobalKey _cardBoundaryKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precache card background assets so export captures fully rendered assets
    for (final theme in ShareCardTheme.allThemes) {
      if (theme.backgroundImage != null) {
        precacheImage(AssetImage(theme.backgroundImage!), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final state = ref.watch(shareProgressProvider);
    final notifier = ref.read(shareProgressProvider.notifier);
    final theme = ShareCardTheme.fromId(state.themeId);

    // Dynamic background mode resolution
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: const ProgressSectionHeader(
          title: 'Share Progress',
          subtitle: 'Share your journey and inspire others towards goodness.',
        ),
        bodyContent: RefreshIndicator(
          color: AppColors.primaryLight,
          onRefresh: notifier.load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.floatingNavBarContentPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── 1. Progress Tab Bar (Shared) ──
                const ProgressTabBar(
                  selectedTab: ProgressTab.share,
                ),
                const SizedBox(height: AppSpacing.md),

                // In-flight progress bar when refreshing
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryLight,
                      ),
                      minHeight: 2,
                    ),
                  ),

                // Section: Your Shareable Card Header + Period Dropdown
                _buildCardHeader(state, notifier),
                const SizedBox(height: 14),

                // Card Preview
                if (state.isLoading && state.cardData == null)
                  const SizedBox(
                    height: 320,
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primaryLight),
                    ),
                  )
                else if (state.cardData != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ShareableCardPreview(
                      boundaryKey: _cardBoundaryKey,
                      cardData: state.cardData!,
                      options: state.options,
                      theme: theme,
                    ),
                  )
                else
                  const SizedBox(
                    height: 200,
                    child: Center(
                      child: Text('Unable to load card preview.'),
                    ),
                  ),

                if (!state.options.hasAnySelected) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFEEBA)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF856404), size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Please select at least one item to share.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF856404),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Choose What to Share
                ShareCategoryCheckboxes(
                  options: state.options,
                  onChanged: notifier.setOptions,
                ),

                const SizedBox(height: 24),

                // Select a Theme
                ShareThemeSelector(
                  selectedThemeId: state.themeId,
                  onThemeSelected: notifier.setTheme,
                ),

                const SizedBox(height: 28),

                // Bottom Action Buttons (Share Now & Download Card)
                _buildActionButtons(state, notifier),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(ShareProgressState state, ShareProgressNotifier notifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Your Shareable Card',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E3A2B),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFEBF2ED),
            borderRadius: BorderRadius.circular(20),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ReportPeriod>(
              value: state.period,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Color(0xFF1E3A2B),
              ),
              isDense: true,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A2B),
              ),
              items: const [
                DropdownMenuItem(
                  value: ReportPeriod.daily,
                  child: Text('Today'),
                ),
                DropdownMenuItem(
                  value: ReportPeriod.weekly,
                  child: Text('This Week'),
                ),
                DropdownMenuItem(
                  value: ReportPeriod.monthly,
                  child: Text('This Month'),
                ),
                DropdownMenuItem(
                  value: ReportPeriod.yearly,
                  child: Text('This Year'),
                ),
              ],
              onChanged: (period) {
                if (period != null) {
                  notifier.setPeriod(period);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ShareProgressState state, ShareProgressNotifier notifier) {
    final canExport = state.canExport;
    final currentLanguage = ref.watch(languageProvider);
    final s = LocalizedStrings.of(currentLanguage);

    return Row(
      children: [
        // Share Now (Primary Green)
        Expanded(
          child: ElevatedButton.icon(
            onPressed: canExport
                ? () async {
                    final status = await notifier.shareNow(
                      _cardBoundaryKey,
                      shareText: s.shareProgressMessage,
                      shareSubject: s.shareProgressSubject,
                    );
                    if (!mounted) return;
                    if (status == ShareExportStatus.failure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.shareProgressShareError)),
                      );
                    }
                  }
                : null,
            icon: state.isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 18),
            label: Text(
              'Share Now',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Download Card (Secondary Outline/Light)
        Expanded(
          child: OutlinedButton.icon(
            onPressed: canExport
                ? () async {
                    final status = await notifier.downloadCard(_cardBoundaryKey);
                    if (!mounted) return;
                    if (status == ShareExportStatus.success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.shareProgressDownloadSuccess),
                          backgroundColor: AppColors.primaryLight,
                        ),
                      );
                    } else if (status == ShareExportStatus.permissionDenied) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Photo permission denied. Please allow access in settings to save.',
                          ),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } else if (status == ShareExportStatus.unsupported) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Saving directly is not supported on this platform.'),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.shareProgressDownloadError),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  }
                : null,
            icon: state.isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1E3A2B),
                    ),
                  )
                : const Icon(Icons.file_download_outlined, size: 18),
            label: Text(
              'Download Card',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1E3A2B),
              backgroundColor: const Color(0xFFF3F6F4),
              side: const BorderSide(color: Color(0xFFD6E2DA)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
