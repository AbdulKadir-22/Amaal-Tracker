import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import 'dua_provider.dart';

class CustomDuaFormState {
  final int? id;
  final String title;
  final String arabicText;
  final String translation;
  final int? categoryId;
  final List<String> tags;
  final String? reminderTime;
  final SaveTarget saveTarget;
  final bool isSaving;
  final String? validationError;

  const CustomDuaFormState({
    this.id,
    this.title = '',
    this.arabicText = '',
    this.translation = '',
    this.categoryId,
    this.tags = const [],
    this.reminderTime,
    this.saveTarget = SaveTarget.myDuas,
    this.isSaving = false,
    this.validationError,
  });

  CustomDuaFormState copyWith({
    int? id,
    String? title,
    String? arabicText,
    String? translation,
    int? categoryId,
    bool clearCategory = false,
    List<String>? tags,
    String? reminderTime,
    bool clearReminder = false,
    SaveTarget? saveTarget,
    bool? isSaving,
    String? validationError,
    bool clearValidationError = false,
  }) {
    return CustomDuaFormState(
      id: id ?? this.id,
      title: title ?? this.title,
      arabicText: arabicText ?? this.arabicText,
      translation: translation ?? this.translation,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      tags: tags ?? this.tags,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      saveTarget: saveTarget ?? this.saveTarget,
      isSaving: isSaving ?? this.isSaving,
      validationError: clearValidationError ? null : (validationError ?? this.validationError),
    );
  }
}

class CustomDuaFormNotifier extends StateNotifier<CustomDuaFormState> {
  final DuaRepository _repository;
  final Ref _ref;

  CustomDuaFormNotifier(this._repository, this._ref) : super(const CustomDuaFormState());

  void initForEdit(CustomDuaEntity dua) {
    state = CustomDuaFormState(
      id: dua.id,
      title: dua.title ?? '',
      arabicText: dua.arabicText,
      translation: dua.translation ?? '',
      categoryId: dua.categoryId,
      tags: List.from(dua.tags),
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
    );
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateArabicText(String arabicText) {
    state = state.copyWith(
      arabicText: arabicText,
      clearValidationError: true,
    );
  }

  void updateTranslation(String translation) {
    state = state.copyWith(translation: translation);
  }

  void updateCategory(int? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(categoryId: categoryId);
    }
  }

  void setTags(List<String> tags) {
    state = state.copyWith(tags: tags);
  }

  void addTag(String tag) {
    final clean = tag.trim();
    if (clean.isNotEmpty && !state.tags.contains(clean)) {
      state = state.copyWith(tags: [...state.tags, clean]);
    }
  }

  void removeTag(String tag) {
    state = state.copyWith(tags: state.tags.where((t) => t != tag).toList());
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

  bool validate() {
    if (state.arabicText.trim().isEmpty) {
      state = state.copyWith(
        validationError: 'Please enter your Dua in Arabic or text format.',
      );
      return false;
    }
    state = state.copyWith(clearValidationError: true);
    return true;
  }

  Future<bool> save() async {
    if (!validate()) return false;

    state = state.copyWith(isSaving: true);

    try {
      final entity = CustomDuaEntity(
        id: state.id ?? 0,
        title: state.title.trim().isEmpty ? null : state.title.trim(),
        arabicText: state.arabicText.trim(),
        translation: state.translation.trim().isEmpty ? null : state.translation.trim(),
        categoryId: state.categoryId,
        tags: state.tags,
        reminderTime: state.reminderTime,
        saveTarget: state.saveTarget,
        createdAt: DateTime.now(),
      );

      if (state.id != null && state.id! > 0) {
        await _repository.updateCustomDua(entity);
      } else {
        final createdId = await _repository.createCustomDua(entity);
        if (state.saveTarget == SaveTarget.bookmarks) {
          // Also add to bookmarks if save target is set to Bookmarks
          await _repository.toggleBookmark(createdId, isCustom: true);
        }
      }

      await _ref.read(duaNotifierProvider.notifier).loadMyDuas();
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        validationError: e.toString(),
      );
      return false;
    }
  }
}

final customDuaFormProvider =
    StateNotifierProvider.autoDispose<CustomDuaFormNotifier, CustomDuaFormState>((ref) {
  final repository = ref.watch(duaRepositoryProvider);
  return CustomDuaFormNotifier(repository, ref);
});
