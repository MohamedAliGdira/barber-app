import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_open_ad_manager.dart';
import '../services/remotConfig.dart';
import '../utils/ad_helper.dart';

class OnboardingController extends GetxController {
  final RxInt currentPage = 0.obs;

  late PageController pageController;
  NativeAd? nativeAd;
  final RxBool nativeAdIsLoaded = false.obs;
  NativeAd? bannerAd;
  final RxBool isBannerAdLoaded = false.obs;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;
  NativeAd? fullNativeAd;
  final RxBool fullNativeAdIsLoaded = false.obs;
  final RxBool showSwipeAnimation = true.obs;
  final remoteConfig = Get.find<RemoteConfigService>();
  int totalPages = 0;

  void startSwipeAnimationCountdown() {
    // Reset the flag in case it's needed again
    showSwipeAnimation.value = true;

    Future.delayed(const Duration(seconds: 5), () {
      showSwipeAnimation.value = false;
      print("yooooooooooooooooooo3");
    });
  }

  @override
  void onInit() {
    super.onInit();
    totalPages = remoteConfig.adsEnabled.value ? 4 : 3;
    loadNativeAd();
    loadFullScreenNativeAd();
    loadBannerAd();
    loadInterstitialAd();
    pageController = PageController();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void loadInterstitialAd() {
    if (!remoteConfig.adsEnabled.value) return;

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId, // Test ad ID
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;
          debugPrint('✅ Interstitial Ad Loaded');
        },
        onAdFailedToLoad: (err) {
          debugPrint('❌ Failed to load an interstitial ad: ${err.message}');
          _isInterstitialAdReady = false;
        },
      ),
    );
  }

  void nextPage() {
    if (currentPage.value < totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      // Dispose old banner and load a new one
      bannerAd?.dispose();
      isBannerAdLoaded.value = false;
      loadBannerAd();
    } else {
      // 🚀 Show interstitial ad before navigating
      if (_isInterstitialAdReady && _interstitialAd != null) {
        _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) async {
            AppOpenAdManager.lastAdWasInterstitial = true;

            ad.dispose();
            final prefs = await SharedPreferences.getInstance();
            prefs.setBool('has_seen_onboarding', true);
            Get.offAllNamed('/login'); // ✅ Navigate after ad is dismissed
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            Get.offAllNamed('/login'); // ✅ Fallback navigation
          },
        );
        _interstitialAd!.show();
      } else {
        loadInterstitialAd();
        if (_isInterstitialAdReady && _interstitialAd != null) {
          _interstitialAd!
              .fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
            },
          );
          _interstitialAd!.show();
        }
        Get.offAllNamed('/login');
      }
    }
  }

  void skipToEnd() {
    Get.offAllNamed('/login');
  }

  void loadNativeAd() {
    if (!remoteConfig.adsEnabled.value) return;

    nativeAd = NativeAd(
      adUnitId: AdHelper.nativeAdUnitId,
      factoryId: "listTile",
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('$NativeAd loaded.');
          nativeAdIsLoaded.value = true;
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('$NativeAd failed to load: $error');
          ad.dispose();
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  void loadFullScreenNativeAd() {
    if (!remoteConfig.adsEnabled.value) return;

    fullNativeAd = NativeAd(
      adUnitId: AdHelper.fullNativeAdUnitId,
      factoryId: "fullscreen",
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('$NativeAd loaded.');
          fullNativeAdIsLoaded.value = true;
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('$NativeAd failed to load: $error');
          ad.dispose();
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  void loadBannerAd() {
    if (!remoteConfig.adsEnabled.value) return;

    bannerAd = NativeAd(
      adUnitId: AdHelper.nativeAdUnitId, // Test ID
      factoryId: 'bannerAd',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isBannerAdLoaded.value = true;
          debugPrint("✅ Banner Native Ad Loaded");
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint("❌ Banner Ad Failed: $error");
          ad.dispose();
        },
      ),
    )..load();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
    if (remoteConfig.adsEnabled.value) {
      if (index == 2 && fullNativeAdIsLoaded.value) {
        startSwipeAnimationCountdown();
      }
    }
  }
}
