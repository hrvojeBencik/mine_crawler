import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/subscription_repository.dart';

@LazySingleton(as: SubscriptionRepository)
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  static const String _proUnlockedKey = 'iap_pro_unlocked';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  Completer<SubscriptionStatus>? _activePurchaseCompleter;
  bool _storeAvailable = false;
  bool _initialized = false;
  ProductDetails? _cachedProProduct;

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  bool get _isLocallyUnlocked =>
      _box.get(_proUnlockedKey, defaultValue: false) as bool;

  Future<void> _setLocallyUnlocked(bool value) async {
    await _box.put(_proUnlockedKey, value);
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    try {
      _storeAvailable = await _iap.isAvailable();
      if (_storeAvailable) {
        _purchaseSub = _iap.purchaseStream.listen(
          _onPurchaseUpdated,
          onError: (Object error) {
            debugPrint('IAP stream error: $error');
            if (_activePurchaseCompleter != null &&
                !_activePurchaseCompleter!.isCompleted) {
              _activePurchaseCompleter!.completeError(error);
            }
          },
        );
      }
    } catch (e) {
      debugPrint('IAP init failed: $e');
      _storeAvailable = false;
    }
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != AppConstants.iapProProductId) continue;

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _setLocallyUnlocked(true);
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          if (_activePurchaseCompleter != null &&
              !_activePurchaseCompleter!.isCompleted) {
            _activePurchaseCompleter!.complete(
              const SubscriptionStatus(tier: SubscriptionTier.premium),
            );
          }
        case PurchaseStatus.error:
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          if (_activePurchaseCompleter != null &&
              !_activePurchaseCompleter!.isCompleted) {
            _activePurchaseCompleter!.completeError(
              Exception(purchase.error?.message ?? 'Purchase failed'),
            );
          }
        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          if (_activePurchaseCompleter != null &&
              !_activePurchaseCompleter!.isCompleted) {
            _activePurchaseCompleter!.completeError(
              Exception('Purchase canceled'),
            );
          }
        case PurchaseStatus.pending:
          // Waiting for store confirmation (e.g. Ask to Buy / pending payment)
          break;
      }
    }
  }

  @override
  Future<SubscriptionStatus> getSubscriptionStatus() async {
    await _ensureInitialized();
    if (_isLocallyUnlocked) {
      return const SubscriptionStatus(tier: SubscriptionTier.premium);
    }
    return const SubscriptionStatus();
  }

  @override
  Future<List<SubscriptionOffering>> getOfferings() async {
    await _ensureInitialized();

    const fallback = [
      SubscriptionOffering(
        id: AppConstants.iapProProductId,
        title: 'Mine Crawler Pro',
        price: '\$3.99',
        period: 'Lifetime',
        isMostPopular: true,
      ),
    ];

    if (!_storeAvailable) return fallback;

    try {
      final response = await _iap.queryProductDetails({
        AppConstants.iapProProductId,
      });
      if (response.productDetails.isEmpty) return fallback;

      final product = response.productDetails.first;
      _cachedProProduct = product;
      return [
        SubscriptionOffering(
          id: product.id,
          title: product.title.isNotEmpty ? product.title : 'Mine Crawler Pro',
          price: product.price,
          period: 'Lifetime',
          isMostPopular: true,
        ),
      ];
    } catch (e) {
      debugPrint('IAP queryProductDetails failed: $e');
      return fallback;
    }
  }

  @override
  Future<SubscriptionStatus> purchaseSubscription(String offeringId) async {
    await _ensureInitialized();
    if (!_storeAvailable) {
      throw Exception('Store is not available right now. Please try again.');
    }

    ProductDetails? product = _cachedProProduct;
    if (product == null || product.id != offeringId) {
      final response = await _iap.queryProductDetails({offeringId});
      if (response.productDetails.isEmpty) {
        throw Exception('Product not found in store. Please try again later.');
      }
      product = response.productDetails.first;
      _cachedProProduct = product;
    }

    final completer = Completer<SubscriptionStatus>();
    _activePurchaseCompleter = completer;

    final purchaseParam = PurchaseParam(productDetails: product);
    final started = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    if (!started) {
      _activePurchaseCompleter = null;
      throw Exception('Could not start purchase flow.');
    }

    try {
      return await completer.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () => throw Exception('Purchase timed out.'),
      );
    } finally {
      if (_activePurchaseCompleter == completer) {
        _activePurchaseCompleter = null;
      }
    }
  }

  @override
  Future<SubscriptionStatus> restorePurchases() async {
    await _ensureInitialized();
    if (!_storeAvailable) {
      return getSubscriptionStatus();
    }

    final completer = Completer<SubscriptionStatus>();
    _activePurchaseCompleter = completer;

    try {
      await _iap.restorePurchases();
      // Give the store stream a brief window to deliver restored purchases;
      // if the user has nothing to restore, resolve with current status.
      return await completer.future.timeout(
        const Duration(seconds: 4),
        onTimeout: () => getSubscriptionStatus(),
      );
    } finally {
      if (_activePurchaseCompleter == completer) {
        _activePurchaseCompleter = null;
      }
    }
  }

  @override
  @disposeMethod
  void dispose() {
    _purchaseSub?.cancel();
  }
}
