import 'dart:async';

class PurchaseService {
  PurchaseService._();
  static final instance = PurchaseService._();

  static const productIdRemoveAds = 'remove_ads_490';

  final _premiumController = StreamController<bool>.broadcast();

  bool get isPremium => false;
  Stream<bool> get isPremiumStream => _premiumController.stream;

  Future<void> initialize() async {
    _premiumController.add(false);
  }

  Future<void> buyRemoveAds() async {
    throw Exception('Webでは購入できません');
  }

  Future<void> restorePurchases() async {}

  void dispose() {
    _premiumController.close();
  }
}
