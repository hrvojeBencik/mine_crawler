import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../leaderboard/domain/repositories/leaderboard_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final LeaderboardRepository _leaderboardRepository;
  final AnalyticsService _analyticsService;

  AuthBloc(
    this._authRepository,
    this._leaderboardRepository,
    this._analyticsService,
  ) : super(const AuthState()) {
    on<SignIn>(_onSignIn);
    on<UpdateUsername>(_onUpdateUsername);
  }

  Future<void> _onSignIn(SignIn event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _authRepository.signInAnonymously();
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
      _analyticsService.setUserId(user.uid);
      _analyticsService.logSignInCompleted(method: 'anonymous');
    } catch (e) {
      debugPrint('Anonymous sign-in failed: $e');
      final existing = _authRepository.getCurrentUser();
      if (existing != null) {
        emit(state.copyWith(status: AuthStatus.authenticated, user: existing));
        _analyticsService.setUserId(existing.uid);
      } else {
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'Sign-in failed. Leaderboards unavailable.',
        ));
      }
    }
  }

  Future<void> _onUpdateUsername(
    UpdateUsername event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.updateUsername(event.username);
    final currentUser = state.user;
    if (currentUser != null) {
      emit(state.copyWith(
        user: currentUser.copyWith(username: event.username),
      ));
      _analyticsService.logUsernameChanged();
      _leaderboardRepository
          .updateUsername(uid: currentUser.uid, newUsername: event.username)
          .catchError((_) {});
    }
  }
}
