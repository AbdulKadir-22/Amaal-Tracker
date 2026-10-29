import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/notifications/notification_scheduler.dart';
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
  final NotificationScheduler _scheduler;

  ZikrReminderNotifier(this._repository, this._scheduler)
      : super(const ZikrReminderState()) {
    loadReminders();
  }

  Future<void> loadReminders() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repository.getReminders();
      state = state.copyWith(reminders: items, isLoading: false);
      _scheduler.rescheduleZikr();
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addReminder(ZikrReminderEntity reminder) async {
    await _repository.addReminder(reminder);
    await loadReminders();
  }

  Future<void> updateReminder(ZikrReminderEntity reminder) async {
    await _repository.updateReminder(reminder);
    await loadReminders();
  }

  Future<void> deleteReminder(String id) async {
    await _repository.deleteReminder(id);
    await loadReminders();
  }

  Future<void> toggleReminder(String id, bool enabled) async {
    await _repository.toggleReminder(id, enabled);
    await loadReminders();
  }
}
