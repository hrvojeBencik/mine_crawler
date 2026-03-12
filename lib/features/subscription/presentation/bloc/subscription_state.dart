import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/subscription_repository.dart';

part 'subscription_state.freezed.dart';

@freezed
sealed class SubscriptionState with _$SubscriptionState {
  const factory SubscriptionState.initial() = SubscriptionInitial;
  const factory SubscriptionState.loading() = SubscriptionLoading;
  const factory SubscriptionState.loaded({
    required SubscriptionStatus status,
    required List<SubscriptionOffering> offerings,
  }) = SubscriptionLoaded;
  const factory SubscriptionState.purchasing() = SubscriptionPurchasing;
  const factory SubscriptionState.error(String message) = SubscriptionError;
}
