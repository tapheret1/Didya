import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../features/auth/data/auth_repository.dart';

/// Product IDs — must match Google Play Console
const kPremiumMonthly = 'didya_premium_monthly';
const kPremiumYearly = 'didya_premium_yearly';

const Set<String> _kProductIds = {kPremiumMonthly, kPremiumYearly};

/// Billing service singleton
final billingServiceProvider = Provider<BillingService>((ref) {
  final service = BillingService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});

/// Product details loaded from Google Play
final productsProvider = StateProvider<List<ProductDetails>>((ref) => []);

/// Purchase status for UI
enum BillingStatus { idle, purchasing, success, error }

final billingStatusProvider = StateProvider<BillingStatus>(
  (ref) => BillingStatus.idle,
);

class BillingService {
  final Ref _ref;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final InAppPurchase _iap = InAppPurchase.instance;

  BillingService(this._ref) {
    _init();
  }

  Future<void> _init() async {
    final available = await _iap.isAvailable();
    if (!available) {
      if (kDebugMode) debugPrint('[Billing] In-app purchases not available');
      return;
    }

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) {
        if (kDebugMode) debugPrint('[Billing] Purchase stream error: $error');
      },
    );

    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    final response = await _iap.queryProductDetails(_kProductIds);

    if (response.notFoundIDs.isNotEmpty) {
      if (kDebugMode) {
        debugPrint('[Billing] Products not found: ${response.notFoundIDs}');
      }
    }

    if (response.productDetails.isNotEmpty) {
      _ref.read(productsProvider.notifier).state = response.productDetails;
      if (kDebugMode) {
        debugPrint(
          '[Billing] Loaded ${response.productDetails.length} products: '
          '${response.productDetails.map((p) => '${p.id}: ${p.price}').join(', ')}',
        );
      }
    }
  }

  /// Buy a product
  Future<void> buyProduct(ProductDetails product) async {
    _ref.read(billingStatusProvider.notifier).state = BillingStatus.purchasing;

    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  /// Restore previous purchases
  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  /// Handle purchase updates
  void _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndActivateServerSide(purchase);
          _ref.read(billingStatusProvider.notifier).state =
              BillingStatus.success;
          break;

        case PurchaseStatus.error:
          if (kDebugMode) {
            debugPrint('[Billing] Purchase error: ${purchase.error}');
          }
          _ref.read(billingStatusProvider.notifier).state = BillingStatus.error;
          break;

        case PurchaseStatus.canceled:
          _ref.read(billingStatusProvider.notifier).state = BillingStatus.idle;
          break;

        case PurchaseStatus.pending:
          _ref.read(billingStatusProvider.notifier).state =
              BillingStatus.purchasing;
          break;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  /// F-01 FIX: Verify purchase and activate premium via Cloud Function.
  /// Instead of writing isPremium directly to Firestore (now blocked by rules),
  /// we call the `activatePremium` callable Cloud Function which validates
  /// and activates premium server-side.
  Future<void> _verifyAndActivateServerSide(PurchaseDetails purchase) async {
    try {
      final uid = _ref.read(currentUserIdProvider);
      if (uid == null) return;

      final callable = FirebaseFunctions.instance.httpsCallable(
        'activatePremium',
      );

      // H-05 FIX: Use serverVerificationData (the real Google Play token),
      // not purchaseID (which is just the order ID).
      final result = await callable.call({
        'purchaseToken': purchase.verificationData.serverVerificationData,
        'productId': purchase.productID,
      });

      if (kDebugMode) {
        debugPrint(
          '[Billing] Premium activated server-side for user $uid: ${result.data}',
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[Billing] Failed to activate premium: $e');
      // Set error status so UI can show retry
      _ref.read(billingStatusProvider.notifier).state = BillingStatus.error;
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

/// Convenience: get a specific product by ID
ProductDetails? getProduct(WidgetRef ref, String productId) {
  final products = ref.watch(productsProvider);
  try {
    return products.firstWhere((p) => p.id == productId);
  } catch (_) {
    return null;
  }
}
