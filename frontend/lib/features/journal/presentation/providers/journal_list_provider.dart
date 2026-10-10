import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/journal_entity.dart';
import '../../domain/usecases/get_journals_usecase.dart';
import '../../domain/usecases/search_journals_usecase.dart';
import '../../domain/usecases/delete_journal_usecase.dart';

class JournalListState {
  final List<JournalEntity> journals;
  final List<JournalEntity> searchResults;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  const JournalListState({
    this.journals = const [],
    this.searchResults = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  JournalListState copyWith({
    List<JournalEntity>? journals,
    List<JournalEntity>? searchResults,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return JournalListState(
      journals: journals ?? this.journals,
      searchResults: searchResults ?? this.searchResults,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class JournalListNotifier extends StateNotifier<JournalListState> {
  final GetJournalsUseCase _getJournalsUseCase;
  final SearchJournalsUseCase _searchJournalsUseCase;
  final DeleteJournalUseCase _deleteJournalUseCase;

  JournalListNotifier(
    this._getJournalsUseCase,
    this._searchJournalsUseCase,
    this._deleteJournalUseCase,
  ) : super(const JournalListState()) {
    loadJournals();
  }

  Future<void> loadJournals() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final journals = await _getJournalsUseCase();
      journals.sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(
        journals: journals,
        isLoading: false,
      );
      if (state.searchQuery.isNotEmpty) {
        search(state.searchQuery);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> search(String query) async {
    state = state.copyWith(searchQuery: query);
    if (query.trim().isEmpty) {
      state = state.copyWith(searchResults: []);
      return;
    }
    
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await _searchJournalsUseCase(query);
      results.sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(
        searchResults: results,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteJournal(String id) async {
    try {
      await _deleteJournalUseCase(id);
      await loadJournals();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
