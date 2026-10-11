import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/habit_entity.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/repositories/habit_repository.dart';
import 'habit_provider.dart';

class HabitFormState {
  final String? id;
  final String name;
  final String? description;
  final int iconCodePoint;
  final int colorValue;
  final String category;
  final HabitFrequency frequency;
  final int target;
  final DateTime? preferredTime;
  final bool reminderEnabled;
  final DateTime? reminderTime;
  final String? linkedGoalId;
  final bool isArchived;
  final DateTime? createdAt;
  final Map<String, String?> errors;
  final bool isEditing;
  final bool isSaving;
  final bool isDirty;

  const HabitFormState({
    this.id,
    this.name = '',
    this.description,
    this.iconCodePoint = 0xe3e6, // Icons.menu_book_rounded
    this.colorValue = 0xFF0E6343,
    this.category = 'Personal',
    this.frequency = HabitFrequency.daily,
    this.target = 1,
    this.preferredTime,
    this.reminderEnabled = false,
    this.reminderTime,
    this.linkedGoalId,
    this.isArchived = false,
    this.createdAt,
    this.errors = const {},
    this.isEditing = false,
    this.isSaving = false,
    this.isDirty = false,
  });

  HabitFormState copyWith({
    String? id,
    String? name,
    String? description,
    int? iconCodePoint,
    int? colorValue,
    String? category,
    HabitFrequency? frequency,
    int? target,
    DateTime? preferredTime,
    bool? reminderEnabled,
    DateTime? reminderTime,
    String? linkedGoalId,
    bool? isArchived,
    DateTime? createdAt,
    Map<String, String?>? errors,
    bool? isEditing,
    bool? isSaving,
    bool? isDirty,
    bool clearPreferredTime = false,
    bool clearReminderTime = false,
    bool clearLinkedGoal = false,
  }) {
    return HabitFormState(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      target: target ?? this.target,
      preferredTime: clearPreferredTime
          ? null
          : (preferredTime ?? this.preferredTime),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: clearReminderTime
          ? null
          : (reminderTime ?? this.reminderTime),
      linkedGoalId: clearLinkedGoal
          ? null
          : (linkedGoalId ?? this.linkedGoalId),
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      errors: errors ?? this.errors,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class HabitFormNotifier extends StateNotifier<HabitFormState> {
  final HabitRepository _repository;
  final Ref _ref;

  HabitFormNotifier(this._repository, this._ref)
    : super(const HabitFormState());

  void setName(String name) {
    final newErrors = Map<String, String?>.from(state.errors)..remove('name');
    state = state.copyWith(name: name, errors: newErrors, isDirty: true);
  }

  void setDescription(String? description) {
    state = state.copyWith(description: description, isDirty: true);
  }

  void setIcon(int codePoint) {
    state = state.copyWith(iconCodePoint: codePoint, isDirty: true);
  }

  void setColor(int colorValue) {
    state = state.copyWith(colorValue: colorValue, isDirty: true);
  }

  void setCategory(String category) {
    state = state.copyWith(category: category, isDirty: true);
  }

  void setFrequency(HabitFrequency frequency) {
    state = state.copyWith(frequency: frequency, isDirty: true);
  }

  void setTarget(int target) {
    final validTarget = target < 1 ? 1 : target;
    final newErrors = Map<String, String?>.from(state.errors)..remove('target');
    state = state.copyWith(
      target: validTarget,
      errors: newErrors,
      isDirty: true,
    );
  }

  void setPreferredTime(DateTime? time) {
    state = state.copyWith(
      preferredTime: time,
      clearPreferredTime: time == null,
      isDirty: true,
    );
  }

  void setReminderEnabled(bool enabled) {
    final newErrors = Map<String, String?>.from(state.errors);
    if (!enabled) {
      newErrors.remove('reminderTime');
    }
    // If enabled and no reminderTime set, default to preferredTime or 5:00 AM
    DateTime? reminder = state.reminderTime;
    if (enabled && reminder == null) {
      final now = DateTime.now();
      reminder =
          state.preferredTime ?? DateTime(now.year, now.month, now.day, 5, 0);
    }
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderTime: reminder,
      errors: newErrors,
      isDirty: true,
    );
  }

  void setReminderTime(DateTime? time) {
    final newErrors = Map<String, String?>.from(state.errors)
      ..remove('reminderTime');
    state = state.copyWith(
      reminderTime: time,
      clearReminderTime: time == null,
      errors: newErrors,
      isDirty: true,
    );
  }

  void setLinkedGoal(String? goalId) {
    state = state.copyWith(
      linkedGoalId: goalId,
      clearLinkedGoal: goalId == null,
      isDirty: true,
    );
  }

  Future<void> loadHabit(String id) async {
    final habit = await _repository.getHabitById(id);
    if (habit != null) {
      state = HabitFormState(
        id: habit.id,
        name: habit.name,
        description: habit.description,
        iconCodePoint: habit.iconCodePoint,
        colorValue: habit.colorValue,
        category: habit.category,
        frequency: habit.frequency,
        target: habit.target < 1 ? 1 : habit.target,
        preferredTime: habit.preferredTime,
        reminderEnabled: habit.reminderEnabled,
        reminderTime: habit.reminderTime,
        linkedGoalId: habit.linkedGoalId,
        isArchived: habit.isArchived,
        createdAt: habit.createdAt,
        isEditing: true,
        isDirty: false,
      );
    }
  }

  bool validate() {
    final errors = <String, String?>{};

    if (state.name.trim().isEmpty) {
      errors['name'] = 'Habit name is required';
    }

    if (state.target < 1) {
      errors['target'] = 'Target must be at least 1';
    }

    if (state.reminderEnabled && state.reminderTime == null) {
      errors['reminderTime'] =
          'Reminder time is required when reminders are enabled';
    }

    state = state.copyWith(errors: errors);
    return errors.isEmpty;
  }

  Future<String?> save() async {
    if (!validate()) return null;

    state = state.copyWith(isSaving: true);

    try {
      final now = DateTime.now();
      final id = state.id ?? const Uuid().v4();

      final habit = HabitEntity(
        id: id,
        name: state.name.trim(),
        description: state.description?.trim().isEmpty == true
            ? null
            : state.description?.trim(),
        iconCodePoint: state.iconCodePoint,
        colorValue: state.colorValue,
        category: state.category,
        frequency: state.frequency,
        target: state.target < 1 ? 1 : state.target,
        preferredTime: state.preferredTime,
        reminderEnabled: state.reminderEnabled,
        reminderTime: state.reminderEnabled ? state.reminderTime : null,
        linkedGoalId: state.linkedGoalId,
        isArchived: state.isArchived,
        createdAt: state.createdAt ?? now,
        updatedAt: now,
      );

      if (state.isEditing) {
        await _repository.updateHabit(habit);
      } else {
        await _repository.createHabit(habit);
      }

      // TODO: Phase 2 notification scheduling when reminderEnabled is true

      // Refresh list provider
      await _ref.read(habitsListProvider.notifier).loadHabits();

      state = state.copyWith(isSaving: false, isDirty: false);
      return id;
    } catch (e) {
      final newErrors = Map<String, String?>.from(state.errors)
        ..['save'] = e.toString();
      state = state.copyWith(isSaving: false, errors: newErrors);
      return null;
    }
  }

  void reset() {
    state = const HabitFormState();
  }
}

final habitFormProvider =
    StateNotifierProvider<HabitFormNotifier, HabitFormState>((ref) {
      final repo = ref.watch(habitRepositoryProvider);
      return HabitFormNotifier(repo, ref);
    });

final habitFormByIdProvider =
    StateNotifierProvider.family<HabitFormNotifier, HabitFormState, String>((
      ref,
      id,
    ) {
      final repo = ref.watch(habitRepositoryProvider);
      final notifier = HabitFormNotifier(repo, ref);
      notifier.loadHabit(id);
      return notifier;
    });
