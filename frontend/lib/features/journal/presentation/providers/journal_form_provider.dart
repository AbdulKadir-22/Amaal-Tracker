import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/journal_entity.dart';
import '../../domain/usecases/create_journal_usecase.dart';
import '../../domain/usecases/update_journal_usecase.dart';

class JournalFormState {
  final String title;
  final String content;
  final DateTime date;
  final List<String> keyReflections;
  final bool isLoading;
  final String? error;
  final bool isSaved;

  const JournalFormState({
    this.title = '',
    this.content = '',
    required this.date,
    this.keyReflections = const [],
    this.isLoading = false,
    this.error,
    this.isSaved = false,
  });

  JournalFormState copyWith({
    String? title,
    String? content,
    DateTime? date,
    List<String>? keyReflections,
    bool? isLoading,
    String? error,
    bool? isSaved,
  }) {
    return JournalFormState(
      title: title ?? this.title,
      content: content ?? this.content,
      date: date ?? this.date,
      keyReflections: keyReflections ?? this.keyReflections,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSaved: isSaved ?? this.isSaved,
    );
  }
  
  bool get isValid => title.trim().isNotEmpty && content.trim().isNotEmpty;
}

class JournalFormNotifier extends StateNotifier<JournalFormState> {
  final CreateJournalUseCase _createJournalUseCase;
  final UpdateJournalUseCase _updateJournalUseCase;

  JournalFormNotifier(
    this._createJournalUseCase,
    this._updateJournalUseCase, {
    JournalEntity? initialJournal,
  }) : super(JournalFormState(
          title: initialJournal?.title ?? '',
          content: initialJournal?.content ?? '',
          date: initialJournal?.date ?? DateTime.now(),
          keyReflections: initialJournal?.keyReflections ?? [],
        ));

  void reset({DateTime? date}) {
    state = JournalFormState(
      title: '',
      content: '',
      date: date ?? DateTime.now(),
      keyReflections: [],
      isLoading: false,
      error: null,
      isSaved: false,
    );
  }

  void setTitle(String title) {
    state = state.copyWith(title: title);
  }

  void setContent(String content) {
    state = state.copyWith(content: content);
  }

  void setDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void addReflection(String reflection) {
    if (reflection.trim().isEmpty) return;
    final currentReflections = List<String>.from(state.keyReflections);
    currentReflections.add(reflection.trim());
    state = state.copyWith(keyReflections: currentReflections);
  }

  void removeReflection(int index) {
    final currentReflections = List<String>.from(state.keyReflections);
    if (index >= 0 && index < currentReflections.length) {
      currentReflections.removeAt(index);
      state = state.copyWith(keyReflections: currentReflections);
    }
  }

  Future<void> save(String id) async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Title and content cannot be empty');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final now = DateTime.now();
      final journal = JournalEntity(
        id: id,
        date: state.date,
        title: state.title.trim(),
        content: state.content.trim(),
        keyReflections: state.keyReflections,
        createdAt: now, 
        updatedAt: now,
      );

      await _createJournalUseCase(journal);
      state = state.copyWith(isLoading: false, isSaved: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateJournal(JournalEntity existingJournal) async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Title and content cannot be empty');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final journal = existingJournal.copyWith(
        date: state.date,
        title: state.title.trim(),
        content: state.content.trim(),
        keyReflections: state.keyReflections,
        updatedAt: DateTime.now(),
      );

      await _updateJournalUseCase(journal);
      state = state.copyWith(isLoading: false, isSaved: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
