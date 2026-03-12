import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/subscription_repository.dart';

@LazySingleton(as: SubscriptionRepository)
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      final apiKey = Platform.isIOS
          ? AppConstants.revenueCatApiKeyIos
          : AppConstants.revenueCatApiKeyAndroid;

      if (apiKey.startsWith('YOUR_')) {
        debugPrint('RevenueCat not configured — running in mock mode');
        return;
      }

      await Purchases.configure(PurchasesConfiguration(apiKey));
      _initialized = true;
    } catch (e) {
      debugPrint('RevenueCat init failed: $e');
    }
  }

  @override
  Future<SubscriptionStatus> getSubscriptionStatus() async {
    await _ensureInitialized();
    if (!_initialized) return const SubscriptionStatus();

    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final entitlement =
          customerInfo.entitlements.all[AppConstants.revenueCatEntitlementId];

      if (entitlement != null && entitlement.isActive) {
        return SubscriptionStatus(
          tier: SubscriptionTier.premium,
          expiresAt: entitlement.expirationDate != null
              ? DateTime.parse(entitlement.expirationDate!)
              : null,
        );
      }
      return const SubscriptionStatus();
    } catch (_) {
      return const SubscriptionStatus();
    }
  }

  @override
  Future<List<SubscriptionOffering>> getOfferings() async {
    await _ensureInitialized();
    if (!_initialized) {
      return [
        const SubscriptionOffering(
          id: 'mine_crawler_pro',
          title: 'Mine Crawler Pro',
          price: '\$3.99',
          period: 'Lifetime',
          isMostPopular: true,
        ),
      ];
    }

    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current == null) return [];

      return current.availablePackages.map((pkg) {
        return SubscriptionOffering(
          id: pkg.identifier,
          title: pkg.storeProduct.title,
          price: pkg.storeProduct.priceString,
          period: _packageTypeToPeriod(pkg.packageType),
          isMostPopular: pkg.packageType == PackageType.lifetime,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<SubscriptionStatus> purchaseSubscription(String offeringId) async {
    await _ensureInitialized();
    if (!_initialized) {
      return const SubscriptionStatus(tier: SubscriptionTier.premium);
    }

    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current == null) throw Exception('No offerings available');

      final pkg = current.availablePackages.firstWhere(
        (p) => p.identifier == offeringId,
      );

      await Purchases.purchase(PurchaseParams.package(pkg));
      return getSubscriptionStatus();
    } catch (e) {
      throw Exception('Purchase failed: $e');
    }
  }

  @override
  Future<SubscriptionStatus> restorePurchases() async {
    await _ensureInitialized();
    if (!_initialized) return const SubscriptionStatus();

    try {
      await Purchases.restorePurchases();
      return getSubscriptionStatus();
    } catch (e) {
      throw Exception('Restore failed: $e');
    }
  }

  String _packageTypeToPeriod(PackageType type) {
    return switch (type) {
      PackageType.monthly => 'Monthly',
      PackageType.annual => 'Yearly',
      PackageType.lifetime => 'Lifetime',
      PackageType.weekly => 'Weekly',
      _ => '',
    };
  }
}
