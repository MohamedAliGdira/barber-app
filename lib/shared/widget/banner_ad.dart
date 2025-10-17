import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../services/remotConfig.dart';
import '../../utils/ad_helper.dart';

class NativeAdBannerWidget extends StatefulWidget {
  const NativeAdBannerWidget({Key? key}) : super(key: key);

  @override
  _NativeAdBannerWidgetState createState() => _NativeAdBannerWidgetState();
}

class _NativeAdBannerWidgetState extends State<NativeAdBannerWidget> {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  final remoteConfig = Get.find<RemoteConfigService>();

  @override
  void initState() {
    super.initState();
    _loadNativeAd();
  }

  void _loadNativeAd() {
    if (!remoteConfig.adsEnabled.value) return;

    _nativeAd = NativeAd(
      adUnitId: AdHelper.nativeAdUnitId, // Replace with your real ad unit ID
      factoryId: 'bannerAd', // Must match the native ad factory
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          print("❌ Native Ad Failed: ${error.message}");
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdLoaded) return SizedBox.shrink(); // Hide ad if not loaded

    return Container(
      margin: EdgeInsets.symmetric(vertical: 0),
      height: 80, // Adjust the height based on your UI
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
