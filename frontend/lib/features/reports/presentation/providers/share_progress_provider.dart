import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../../habits/presentation/providers/habit_dashboard_provider.dart';
import '../../domain/models/report_period.dart';
import '../../domain/models/share_card_data.dart';
import '../../domain/models/share_options.dart';
import '../../domain/services/share_card_exporter.dart';
import '../models/share_card_theme.dart';

class ShareProgressState {
  final ReportPeriod period;
  final ShareOptions options;
  final ShareThemeId themeId;
  final ShareCardData? cardData;
  final bool isLoading;
  final bool isExporting;
  final String? errorMessage;
  final ShareExportStatus? lastExportStatus;

  const ShareProgressState({
    this.period = ReportPeriod.weekly,
    this.options = const ShareOptions(),
    this.themeId = ShareThemeId.defaultTheme,
    this.cardData,
    this.isLoading = true,
    this.isExporting = false,
    this.errorMessage,
    this.lastExportStatus,
  });

  bool get canExport =>
      !isExporting && !isLoading && cardData != null && options.hasAnySelected;

  ShareProgressState copyWith({
    ReportPeriod? period,
    ShareOptions? options,
    ShareThemeId? themeId,
    ShareCardData? cardData,
    bool? isLoading,
    bool? isExporting,
    String? errorMessage,
    ShareExportStatus? lastExportStatus,
  }) {
    return ShareProgressState(
      period: period ?? this.period,
      options: options ?? this.options,
      themeId: themeId ?? this.themeId,
      cardData: cardData ?? this.cardData,
      isLoading: isLoading ?? this.isLoading,
      isExporting: isExporting ?? this.isExporting,
      errorMessage: errorMessage,
      lastExportStatus: lastExportStatus ?? this.lastExportStatus,
    );
  }
}

class ShareProgressNotifier extends StateNotifier<ShareProgressState> {
  final Ref _ref;
  int _requestToken = 0;
  Timer? _coalesceTimer;

  ShareProgressNotifier(this._ref) : super(const ShareProgressState()) {
    _initSignals();
    load();
  }

  void _initSignals() {
    _ref.listen(salahStateNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(zikrStateNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(quranHomeNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(habitDashboardProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(dayRolloverProvider, (previous, next) => _coalescedRefresh());
  }

  void _coalescedRefresh() {
    _coalesceTimer?.cancel();
    _coalesceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        load();
      }
    });
  }

  Future<void> load() async {
    final token = ++_requestToken;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final getShareCardData = _ref.read(getShareCardDataUseCaseProvider);
      final clock = _ref.read(reportsClockProvider);

      final data = await getShareCardData(
        options: state.options.copyWith(period: state.period),
        referenceDate: clock(),
      );

      if (token == _requestToken && mounted) {
        state = state.copyWith(
          cardData: data,
          isLoading: false,
          errorMessage: null,
        );
      }
    } catch (e) {
      if (token == _requestToken && mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        );
      }
    }
  }

  void setPeriod(ReportPeriod period) {
    if (state.period == period) return;
    state = state.copyWith(period: period);
    load();
  }

  void setOptions(ShareOptions options) {
    state = state.copyWith(options: options);
  }

  void setTheme(ShareThemeId themeId) {
    state = state.copyWith(themeId: themeId);
  }

  Future<ShareExportStatus> shareNow(
    GlobalKey boundaryKey, {
    String? shareText,
    String? shareSubject,
  }) async {
    if (!state.canExport) return ShareExportStatus.failure;

    state = state.copyWith(isExporting: true);
    try {
      final exporter = _ref.read(shareCardExporterProvider);
      final bytes = await exporter.captureBoundary(boundaryKey);

      if (bytes == null) {
        state = state.copyWith(
          isExporting: false,
          lastExportStatus: ShareExportStatus.failure,
        );
        return ShareExportStatus.failure;
      }

      final status = await exporter.shareImage(
        bytes,
        text: shareText ?? 'Tracking my ibadah journey with Amaal Tracker! 🌙✨',
        subject: shareSubject,
      );

      state = state.copyWith(
        isExporting: false,
        lastExportStatus: status,
      );
      return status;
    } catch (e) {
      state = state.copyWith(
        isExporting: false,
        lastExportStatus: ShareExportStatus.failure,
      );
      return ShareExportStatus.failure;
    }
  }

  Future<ShareExportStatus> downloadCard(GlobalKey boundaryKey) async {
    if (!state.canExport) return ShareExportStatus.failure;

    state = state.copyWith(isExporting: true);
    try {
      final exporter = _ref.read(shareCardExporterProvider);
      final bytes = await exporter.captureBoundary(boundaryKey);

      if (bytes == null) {
        state = state.copyWith(
          isExporting: false,
          lastExportStatus: ShareExportStatus.failure,
        );
        return ShareExportStatus.failure;
      }

      final status = await exporter.saveImageToGallery(bytes);

      state = state.copyWith(
        isExporting: false,
        lastExportStatus: status,
      );
      return status;
    } catch (e) {
      state = state.copyWith(
        isExporting: false,
        lastExportStatus: ShareExportStatus.failure,
      );
      return ShareExportStatus.failure;
    }
  }

  @override
  void dispose() {
    _coalesceTimer?.cancel();
    super.dispose();
  }
}

final shareProgressProvider =
    StateNotifierProvider<ShareProgressNotifier, ShareProgressState>((ref) {
  return ShareProgressNotifier(ref);
});
