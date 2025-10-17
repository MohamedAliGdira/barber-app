import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../services/remotConfig.dart';
import '../../utils/ad_helper.dart';

class CollapsibleBannerAdWidget extends StatefulWidget {
  const CollapsibleBannerAdWidget({super.key});

  @override
  State<CollapsibleBannerAdWidget> createState() =>
      _CollapsibleBannerAdWidgetState();
}

class _CollapsibleBannerAdWidgetState extends State<CollapsibleBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  final remoteConfig = Get.find<RemoteConfigService>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadCollapsibleAd();
  }

  void _loadCollapsibleAd() async {
    if (!remoteConfig.adsEnabled.value) return;

    final String adUnitId = AdHelper.collapsAdUnitId; // Test Ad ID (iOS)

    // Ensure MediaQuery is accessed inside didChangeDependencies()
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      MediaQuery.of(context).size.width.truncate(),
    );

    if (size == null) return;

    final adRequest = const AdRequest(
      extras: {"collapsible": "bottom"}, // Enable collapsible behavior
    );

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      request: adRequest,
      size: size,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Ad failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    return _isAdLoaded && _bannerAd != null
        ? SizedBox(
          height: _bannerAd!.size.height.toDouble(),
          width: _bannerAd!.size.width.toDouble(),
          child: AdWidget(ad: _bannerAd!),
        )
        : const SizedBox.shrink();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
}
