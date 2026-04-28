import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseService {
  PurchaseService._();
  static final instance = PurchaseService._();

  static const productIdRemoveAds = 'remove_ads_490';

  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final _premiumController = StreamController<bool>.broadcast();

  bool _isPremium = false;
  bool get isPremium => _isPremium;
  Stream<bool> get isPremiumStream => _premiumController.stream;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool('is_premium') ?? false;
    _premiumController.add(_isPremium);
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (_) {},
    );
    await restorePurchases();
  }

  Future<void> buyRemoveAds() async {
    final available = await _iap.isAvailable();
    if (!available) throw Exception('ストアが利用できません');
    final response =
        await _iap.queryProductDetails({productIdRemoveAds});
    if (response.productDetails.isEmpty) {
      throw Exception('商品が見つかりません');
    }
    await _iap.buyNonConsumable(
      purchaseParam:
          PurchaseParam(productDetails: response.productDetails.first),
    );
  }

  Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (_) {}
  }

  Future<void> _handlePurchaseUpdates(
      List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID == productIdRemoveAds &&
          (purchase.status == PurchaseStatus.purchased ||
              purchase.status == PurchaseStatus.restored)) {
        await _setPremium(true);
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _setPremium(bool value) async {
    _isPremium = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', value);
    _premiumController.add(value);
  }

  void dispose() {
    _subscription?.cancel();
    _premiumController.close();
  }
}
