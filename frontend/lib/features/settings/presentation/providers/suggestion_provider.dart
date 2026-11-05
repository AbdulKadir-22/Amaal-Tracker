import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/suggestion_service.dart';

class SuggestionScreenState {
  final SuggestionCategory category;
  final String description;
  final bool emailConsent;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  const SuggestionScreenState({
    this.category = SuggestionCategory.featureRequest,
    this.description = '',
    this.emailConsent = true,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get isValid => description.trim().isNotEmpty && description.length <= 1000;

  SuggestionScreenState copyWith({
    SuggestionCategory? category,
    String? description,
    bool? emailConsent,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return SuggestionScreenState(
      category: category ?? this.category,
      description: description ?? this.description,
      emailConsent: emailConsent ?? this.emailConsent,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class SuggestionNotifier extends StateNotifier<SuggestionScreenState> {
  final SuggestionService _service;

  SuggestionNotifier({
    SuggestionService? service,
  })  : _service = service ?? SuggestionService(),
        super(const SuggestionScreenState());

  void setCategory(SuggestionCategory category) {
    state = state.copyWith(category: category, clearError: true);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description, clearError: true);
  }

  void setConsent(bool consent) {
    state = state.copyWith(emailConsent: consent);
  }

  Future<bool> submit({
    String? userEmail,
    String? userName,
  }) async {
    if (state.isSubmitting) return false;

    final trimmedDesc = state.description.trim();
    if (trimmedDesc.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter your suggestion or bug report description.',
      );
      return false;
    }

    if (trimmedDesc.length > 1000) {
      state = state.copyWith(
        errorMessage: 'Description cannot exceed 1000 characters.',
      );
      return false;
    }

    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    );

    final result = await _service.submitSuggestion(
      category: state.category,
      description: trimmedDesc,
      emailConsent: state.emailConsent,
      userEmail: userEmail,
      userName: userName,
    );

    if (result.isSuccess) {
      state = state.copyWith(
        isSubmitting: false,
        description: '',
        successMessage: result.message,
        clearError: true,
      );
      return true;
    } else {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: result.message,
        clearSuccess: true,
      );
      return false;
    }
  }
}

final suggestionServiceProvider = Provider<SuggestionService>((ref) {
  return SuggestionService();
});

final suggestionStateProvider =
    StateNotifierProvider.autoDispose<SuggestionNotifier, SuggestionScreenState>((ref) {
  final service = ref.watch(suggestionServiceProvider);
  return SuggestionNotifier(service: service);
});
