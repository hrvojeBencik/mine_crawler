import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.server([
    @Default('An unexpected server error occurred.') String message,
  ]) = ServerFailure;

  const factory Failure.cache([
    @Default('Failed to access local cache.') String message,
  ]) = CacheFailure;

  const factory Failure.network([
    @Default('No internet connection.') String message,
  ]) = NetworkFailure;

  const factory Failure.subscription([
    @Default('Subscription operation failed.') String message,
  ]) = SubscriptionFailure;

  const factory Failure.game([
    @Default('An error occurred during the game.') String message,
  ]) = GameFailure;
}
