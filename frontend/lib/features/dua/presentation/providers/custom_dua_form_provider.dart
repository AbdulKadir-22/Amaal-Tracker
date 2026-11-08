import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import 'dua_provider.dart';

class CustomDuaFormState {
  final String? id;
  final String title;
  final String arabicText;
  final String transliteration;
  final String translation;
  final String reference;
  final String? categoryId;
  final List<String> tags;
  final String? reminderTime;
  final SaveTarget saveTarget;
  final int? targetCount;
  final bool isSaving;
  final String? errorMessage;
  final String? validationError;

  const CustomDuaFormState({
    this.id,
    this.title = '',
    this.arabicText = '',
    this.transliteration = '',
    this.translation = '',
    this.reference = '',
    this.categoryId,
    this.tags = const [],
    this.reminderTime,
    this.saveTarget = SaveTarget.myDuas,
    this.targetCount,
    this.isSaving = false,
    this.errorMessage,
    this.validationError,
  });

  bool get isValid => title.trim().isNotEmpty && (arabicText.trim().isNotEmpty || translation.trim().isNotEmpty);

  CustomDuaFormState copyWith({
    String? id,
    String? title,
    String? arabicText,
    String? transliteration,
    String? translation,
    String? reference,
    String? categoryId,
    bool clearCategory = false,
    List<String>? tags,
    String? reminderTime,
    bool clearReminder = false,
    SaveTarget? saveTarget,
    int? targetCount,
    bool clearTargetCount = false,
    bool? isSaving,
    String? errorMessage,
    String? validationError,
    bool clearValidationError = false,
  }) {
    return CustomDuaFormState(
      id: id ?? this.id,
      title: title ?? this.title,
      arabicText: arabicText ?? this.arabicText,
      transliteration: transliteration ?? this.transliteration,
      translation: translation ?? this.translation,
      reference: reference ?? this.reference,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      tags: tags ?? this.tags,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      saveTarget: saveTarget ?? this.saveTarget,
      targetCount: clearTargetCount ? null : (targetCount ?? this.targetCount),
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      validationError: clearValidationError ? null : (validationError ?? this.validationError),
    );
  }
}

class CustomDuaFormNotifier extends StateNotifier<CustomDuaFormState> {
  final DuaRepository _repository;
  final Ref _ref;

  CustomDuaFormNotifier({
    required DuaRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(const CustomDuaFormState());

  void initForEdit(CustomDuaEntity dua) {
    state = CustomDuaFormState(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText ?? '',
      transliteration: dua.transliteration ?? '',
      translation: dua.translation ?? '',
      reference: dua.reference ?? '',
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
      targetCount: dua.targetCount,
    );
  }

  void updateTitle(String title) {
    state = state.copyWith(
      title: title,
      clearValidationError: true,
    );
  }

  void updateArabicText(String text) {
    state = state.copyWith(
      arabicText: text,
      clearValidationError: true,
    );
  }

  void updateTransliteration(String transliteration) {
    state = state.copyWith(transliteration: transliteration);
  }

  void updateTranslation(String translation) {
    state = state.copyWith(translation: translation);
  }

  void updateReference(String reference) {
    state = state.copyWith(reference: reference);
  }

  void updateCategory(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(categoryId: categoryId);
    }
  }

  void addTag(String tag) {
    final clean = tag.trim();
    if (clean.isNotEmpty && !state.tags.contains(clean)) {
      state = state.copyWith(tags: [...state.tags, clean]);
    }
  }

  void removeTag(String tag) {
    state = state.copyWith(
      tags: state.tags.where((t) => t != tag).toList(),
    );
  }

  void updateReminderTime(String? time) {
    if (time == null) {
      state = state.copyWith(clearReminder: true);
    } else {
      state = state.copyWith(reminderTime: time);
    }
  }

  void updateSaveTarget(SaveTarget target) {
    state = state.copyWith(saveTarget: target);
  }

  void updateTargetCount(int? count) {
    if (count == null) {
      state = state.copyWith(clearTargetCount: true);
    } else {
      state = state.copyWith(targetCount: count);
    }
  }

  void reset() {
    state = const CustomDuaFormState();
  }

  Future<bool> save() async {
    if (state.title.trim().isEmpty) {
      state = state.copyWith(validationError: 'Please enter a dua title');
      return false;
    }

    if (state.arabicText.trim().isEmpty && state.translation.trim().isEmpty) {
      state = state.copyWith(
        validationError: 'Please enter either the dua text or its translation',
      );
      return false;
    }

    state = state.copyWith(isSaving: true, errorMessage: null);

    try {
      final isEdit = state.id != null && state.id!.isNotEmpty;

      final entity = CustomDuaEntity(
        id: isEdit ? state.id! : '',
        title: state.title.trim(),
        arabicText: state.arabicText.trim().isEmpty ? null : state.arabicText.trim(),
        transliteration:
            state.transliteration.trim().isEmpty ? null : state.transliteration.trim(),
        translation: state.translation.trim().isEmpty ? null : state.translation.trim(),
        reference: state.reference.trim().isEmpty ? null : state.reference.trim(),
        categoryId: state.categoryId ?? 'cat_1',
        tags: state.tags,
        reminderTime: state.reminderTime,
        saveTarget: state.saveTarget,
        targetCount: state.targetCount,
        createdAt: DateTime.now(),
      );

      if (isEdit) {
        await _repository.updateCustomDua(entity);
      } else {
        await _repository.createCustomDua(entity);
      }

      // Refresh global state
      await _ref.read(duaNotifierProvider.notifier).loadMyDuas();
      await _ref.read(duaNotifierProvider.notifier).loadData();

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final customDuaFormProvider =
    StateNotifierProvider.autoDispose<CustomDuaFormNotifier, CustomDuaFormState>((ref) {
  final repository = ref.watch(duaRepositoryProvider);
  return CustomDuaFormNotifier(repository: repository, ref: ref);
});
