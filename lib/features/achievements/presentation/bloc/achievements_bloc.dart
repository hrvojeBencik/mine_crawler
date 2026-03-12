import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/achievements_repository.dart';
import 'achievements_event.dart';
import 'achievements_state.dart';

@injectable
class AchievementsBloc extends Bloc<AchievementsEvent, AchievementsState> {
  final AchievementsRepository _repository;

  AchievementsBloc(this._repository)
    : super(const AchievementsState.initial()) {
    on<LoadAchievements>(_onLoad);
    on<TrackAchievementProgress>(_onTrackProgress);
  }

  Future<void> _onLoad(
    LoadAchievements event,
    Emitter<AchievementsState> emit,
  ) async {
    emit(const AchievementsState.loading());
    try {
      final achievements = await _repository.getAchievements();
      emit(AchievementsState.loaded(achievements));
    } catch (e) {
      emit(AchievementsState.error(e.toString()));
    }
  }

  Future<void> _onTrackProgress(
    TrackAchievementProgress event,
    Emitter<AchievementsState> emit,
  ) async {
    await _repository.updateAchievementProgress(
      event.achievementId,
      event.progress,
    );
    add(const LoadAchievements());
  }
}
