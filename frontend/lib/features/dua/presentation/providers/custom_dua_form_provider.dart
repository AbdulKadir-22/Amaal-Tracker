import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import 'dua_provider.dart';

class CustomDuaFormState {
  final int? id;
  final String title;
  final String arabicText;
  final String transliteration;
  final String translation;
  final String reference;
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
    this.transliteration = '',
    this.translation = '',
    this.reference = '',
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
    String? transliteration,
    String? translation,
    String? reference,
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
      transliteration: transliteration ?? this.transliteration,
      translation: translation ?? this.translation,
      reference: reference ?? this.reference,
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
      title: dua.title,
      arabicText: dua.arabicText ?? '',
      transliteration: dua.transliteration ?? '',
      translation: dua.translation ?? '',
      reference: dua.reference ?? '',
      categoryId: dua.categoryId,
      tags: List.from(dua.tags),
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
    );
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title, clearValidationError: true);
  }

  void updateArabicText(String arabicText) {
    state = state.copyWith(
      arabicText: arabicText,
      clearValidationError: true,
    );
  }

  void updateTranslation(String translation) {
    state = state.copyWith(translation: translation, clearValidationError: true);
  }

  void updateTransliteration(String transliteration) {
    state = state.copyWith(transliteration: transliteration, clearValidationError: true);
  }

  void updateReference(String reference) {
    state = state.copyWith(reference: reference);
  }

  void updateCategory(int? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true, clearValidationError: true);
    } else {
      state = state.copyWith(categoryId: categoryId, clearValidationError: true);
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
    if (state.title.trim().isEmpty) {
      state = state.copyWith(validationError: 'Name / Title is required.');
      return false;
    }
    if (state.categoryId == null) {
      state = state.copyWith(validationError: 'Category is required.');
      return false;
    }
    
    final hasArabic = state.arabicText.trim().isNotEmpty;
    final hasTransliteration = state.transliteration.trim().isNotEmpty;
    final hasTranslation = state.translation.trim().isNotEmpty;
    
    if (!hasArabic && !hasTransliteration && !hasTranslation) {
      state = state.copyWith(
        validationError: 'Please provide at least one: Arabic, Transliteration, or Translation.',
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
        title: state.title.trim(),
        arabicText: state.arabicText.trim().isEmpty ? null : state.arabicText.trim(),
        transliteration: state.transliteration.trim().isEmpty ? null : state.transliteration.trim(),
        translation: state.translation.trim().isEmpty ? null : state.translation.trim(),
        reference: state.reference.trim().isEmpty ? null : state.reference.trim(),
        categoryId: state.categoryId!,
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
