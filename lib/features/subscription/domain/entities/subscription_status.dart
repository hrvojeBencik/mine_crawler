import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_status.freezed.dart';

enum SubscriptionTier { free, premium }

@freezed
abstract class SubscriptionStatus with _$SubscriptionStatus {
  const SubscriptionStatus._();

  const factory SubscriptionStatus({
    @Default(SubscriptionTier.free) SubscriptionTier tier,
    DateTime? expiresAt,
    @Default(false) bool isTrialing,
  }) = _SubscriptionStatus;

  bool get isPremium => tier == SubscriptionTier.premium;
  bool get isFree => tier == SubscriptionTier.free;

  bool get isActive {
    if (tier == SubscriptionTier.free) return false;
    if (expiresAt == null) return true;
    return DateTime.now().isBefore(expiresAt!);
  }
}
