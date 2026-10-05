import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/notifications/notification_service.dart';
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
  final NotificationService _notificationService = NotificationService();

  ZikrReminderNotifier(this._repository) : super(const ZikrReminderState()) {
    loadReminders();
  }

  Future<void> loadReminders() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repository.getReminders();
      state = state.copyWith(reminders: items, isLoading: false);
      _syncAllNotifications(items);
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
    await _notificationService.cancelNotification(id.hashCode);
    await loadReminders();
  }

  Future<void> toggleReminder(String id, bool enabled) async {
    await _repository.toggleReminder(id, enabled);
    final reminder = state.reminders.firstWhere((r) => r.id == id);
    final updated = reminder.copyWith(enabled: enabled);

    if (enabled) {
      _scheduleNotificationForReminder(updated);
    } else {
      await _notificationService.cancelNotification(id.hashCode);
    }
    await loadReminders();
  }

  void _syncAllNotifications(List<ZikrReminderEntity> list) {
    for (final rem in list) {
      if (rem.enabled) {
        _scheduleNotificationForReminder(rem);
      } else {
        _notificationService.cancelNotification(rem.id.hashCode);
      }
    }
  }

  void _scheduleNotificationForReminder(ZikrReminderEntity rem) {
    try {
      final timeParts = _parseTimeOfDay(rem.time);
      if (timeParts != null) {
        _notificationService.scheduleReminderNotification(
          id: rem.id.hashCode,
          title: rem.title,
          body: rem.description ?? 'Time for your daily dhikr',
          hour: timeParts.hour,
          minute: timeParts.minute,
        );
      }
    } catch (e) {
      debugPrint('Error scheduling notification for reminder ${rem.id}: $e');
    }
  }

  TimeOfDay? _parseTimeOfDay(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      if (parts.length != 2) return null;
      final timeComponent = parts[0].split(':');
      var hour = int.parse(timeComponent[0]);
      final minute = int.parse(timeComponent[1]);
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour < 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }
}
