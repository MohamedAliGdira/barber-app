import 'dart:io';

import 'package:barber/services/remotConfig.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/ad_helper.dart';

class AppOpenAdManager {
  static final AppOpenAdManager _instance = AppOpenAdManager._internal();
  factory AppOpenAdManager() => _instance;

  final remoteConfig = Get.find<RemoteConfigService>();

  AppOpenAdManager._internal();

  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  static bool lastAdWasInterstitial = true; // Make it STATIC
  DateTime? _appOpenLoadTime;

  final String adUnitId = AdHelper.openAppAdUnitId;

  final Duration maxCacheDuration = Duration(hours: 4);

  bool get isAdAvailable {
    return _appOpenAd != null &&
        _appOpenLoadTime != null &&
        DateTime.now().difference(_appOpenLoadTime!) < maxCacheDuration;
  }

  void loadAd() {
    if (!remoteConfig.adsEnabled.value) return;

    if (lastAdWasInterstitial) {
      print(
        "🚫 Skipping AppOpenAd load because Interstitial was recently shown.",
      );
      lastAdWasInterstitial = false; // Reset after skipping
      return;
    }

    AppOpenAd.load(
      adUnitId: adUnitId,
      request: AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          print('✅ AppOpenAd Loaded');
          _appOpenAd = ad;
          _appOpenLoadTime = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          print('❌ AppOpenAd Failed to Load: $error');
          _appOpenAd = null;
        },
      ),
    );
  }

  void showAdIfAvailable() {
    if (!isAdAvailable || _isShowingAd || lastAdWasInterstitial) {
      print(
        '🚫 Skipping Open App Ad (Interstitial was recently shown OR ad not ready)',
      );
      lastAdWasInterstitial = false; // Reset flag
      loadAd();
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
        print('🎥 Open App Ad Displayed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('🛑 Open App Ad Dismissed');
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ Open App Ad Failed to Show: $error');
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAd();
      },
    );

    _appOpenAd!.show();
  }
}
