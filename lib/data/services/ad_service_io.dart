import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/constants/ad_ids.dart';

class AdService {
  AdService._();
  static final instance = AdService._();

  InterstitialAd? _interstitialAd;
  bool _interstitialReady = false;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      await preloadInterstitial();
    } catch (_) {}
  }

  BannerAd createBannerAd({required BannerAdListener listener}) {
    return BannerAd(
      adUnitId:
          Platform.isIOS ? AdIds.iosBanner : AdIds.androidBanner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: listener,
    );
  }

  Future<void> preloadInterstitial() async {
    final adUnitId = Platform.isIOS
        ? AdIds.iosInterstitial
        : AdIds.androidInterstitial;
    try {
      await InterstitialAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _interstitialReady = true;
          },
          onAdFailedToLoad: (_) => _interstitialReady = false,
        ),
      );
    } catch (_) {}
  }

  Future<void> showInterstitialIfReady() async {
    if (!_interstitialReady || _interstitialAd == null) return;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _interstitialReady = false;
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitialAd = null;
        _interstitialReady = false;
      },
    );
    try {
      await _interstitialAd!.show();
      _interstitialReady = false;
    } catch (_) {}
  }
}
