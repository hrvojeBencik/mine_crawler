import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_event.freezed.dart';

@freezed
sealed class SubscriptionEvent with _$SubscriptionEvent {
  const factory SubscriptionEvent.load() = LoadSubscription;
  const factory SubscriptionEvent.purchase(String offeringId) =
      PurchaseSubscription;
  const factory SubscriptionEvent.restore() = RestorePurchases;
  const factory SubscriptionEvent.devOverride(bool isPremium) =
      DevOverrideSubscription;
}
