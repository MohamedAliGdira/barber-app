
import 'package:barber/services/remotConfig.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/ad_helper.dart';

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;
  final remoteConfig = Get.find<RemoteConfigService>();

  void loadAd() {
    if (!remoteConfig.adsEnabled.value) return;

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId, // Test ID
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          print("Interstitial failed to load: $error");
        },
      ),
    );
  }

  void showAd({Function? onAdDismissed}) {
    if (_isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isAdLoaded = false;
          loadAd(); // Preload next ad
          if (onAdDismissed != null) onAdDismissed();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _isAdLoaded = false;
        },
      );
      _interstitialAd!.show();
    } else {
      // If not loaded, continue the flow
      if (onAdDismissed != null) onAdDismissed();
    }
  }
}
