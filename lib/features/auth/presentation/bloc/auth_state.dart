import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/app_user.dart';

part 'auth_state.freezed.dart';

enum AuthStatus { initial, loading, authenticated, error }

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthStatus.initial) AuthStatus status,
    AppUser? user,
    String? errorMessage,
  }) = _AuthState;
}
