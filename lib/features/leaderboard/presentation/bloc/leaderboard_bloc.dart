import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/leaderboard_repository.dart';
import 'leaderboard_event.dart';
import 'leaderboard_state.dart';

@injectable
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository _repository;

  LeaderboardBloc(this._repository) : super(const LeaderboardState()) {
    on<LoadTopScores>(_onLoadTopScores);
    on<LoadUserScores>(_onLoadUserScores);
  }

  Future<void> _onLoadTopScores(
    LoadTopScores event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(state.copyWith(
      status: LeaderboardStatus.loading,
      selectedMode: event.mode,
      selectedClassicSize: event.classicSize,
    ));
    try {
      final scores = await _repository.getTopScores(
        mode: event.mode,
        classicSize: event.classicSize,
      );
      emit(state.copyWith(
        status: LeaderboardStatus.loaded,
        topScores: scores,
      ));
    } catch (e) {
      debugPrint('Failed to load leaderboard: $e');
      emit(state.copyWith(
        status: LeaderboardStatus.error,
        errorMessage: 'Could not load leaderboard.',
      ));
    }
  }

  Future<void> _onLoadUserScores(
    LoadUserScores event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      final scores = await _repository.getUserBestScores(uid: event.uid);
      emit(state.copyWith(userScores: scores));
    } catch (e) {
      debugPrint('Failed to load user scores: $e');
    }
  }
}
