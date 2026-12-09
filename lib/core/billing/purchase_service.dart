import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../common/app_state.dart';
import 'entitlement.dart';

class PurchaseService extends ChangeNotifier {
  static const productPro      = 'mergeforge_pro';
  static const productLifetime = 'mergeforge_pro_lifetime';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  Entitlement _entitlement = const EntitlementFree();
  List<ProductDetails> _products = [];
  bool _loading = false;
  String? _error;

  Entitlement get entitlement => _entitlement;
  List<ProductDetails> get products => _products;
  bool get isPro => _entitlement is EntitlementPro;
  bool get loading => _loading;
  String? get error => _error;

  ProductDetails? get proPlan =>
      _products.where((p) => p.id == productPro).firstOrNull;
  ProductDetails? get lifetimePlan =>
      _products.where((p) => p.id == productLifetime).firstOrNull;

  Future<void> init(AppState appState) async {
    if (!await _iap.isAvailable()) return;
    _sub = _iap.purchaseStream.listen((purchases) {
      _handlePurchases(purchases, appState);
    });
    await _loadProducts();
    await _restoreSilent(appState);
  }

  Future<void> _loadProducts() async {
    _loading = true; notifyListeners();
    try {
      final resp = await _iap.queryProductDetails({productPro, productLifetime});
      _products = resp.productDetails;
      _error = resp.error?.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> buyPro() async {
    if (proPlan == null) return;
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: proPlan!));
  }

  Future<void> buyLifetime() async {
    if (lifetimePlan == null) return;
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: lifetimePlan!));
  }

  Future<void> restore(AppState appState) async {
    await _iap.restorePurchases();
  }

  Future<void> _restoreSilent(AppState appState) async {
    try { await _iap.restorePurchases(); } catch (_) {}
  }

  void _handlePurchases(List<PurchaseDetails> purchases, AppState appState) {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        _entitlement = EntitlementPro(
          source: p.status == PurchaseStatus.restored ? 'restored' : 'purchase',
        );
        appState.grantPro();
        notifyListeners();
      }
      if (p.pendingCompletePurchase) _iap.completePurchase(p);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
