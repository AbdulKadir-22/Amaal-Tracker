import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/zikr_reminder_entity.dart';
import '../../domain/repositories/zikr_repository.dart';

class ZikrReminderState {
  final List<ZikrReminderEntity> reminders;
  final bool isLoading;

  const ZikrReminderState({
    this.reminders = const [],
    this.isLoading = false,
  });

  ZikrReminderState copyWith({
    List<ZikrReminderEntity>? reminders,
    bool? isLoading,
  }) {
    return ZikrReminderState(
      reminders: reminders ?? this.reminders,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ZikrReminderNotifier extends StateNotifier<ZikrReminderState> {
  final ZikrRepository _repository;

  ZikrReminderNotifier(this._repository) : super(const ZikrReminderState()) {
    loadReminders();
  }

  Future<void> loadReminders() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repository.getReminders();
      state = state.copyWith(reminders: items, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }
}
