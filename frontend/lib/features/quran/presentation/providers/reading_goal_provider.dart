import 'package:flutter_riverpod/flutter_riverpod.dart';

// TODO(Phase 7): Reading goals feature implementation

class ReadingGoalState {
  final List<dynamic> goals;
  final bool isLoading;
  final String? errorMessage;

  const ReadingGoalState({
    this.goals = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ReadingGoalState copyWith({
    List<dynamic>? goals,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ReadingGoalState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ReadingGoalNotifier extends StateNotifier<ReadingGoalState> {
  ReadingGoalNotifier() : super(const ReadingGoalState()) {
    load();
  }

  Future<void> load() async {
    // TODO(Phase 7): Load reading goals from repository
    state = state.copyWith(
      goals: const [],
      isLoading: false,
    );
  }
}
