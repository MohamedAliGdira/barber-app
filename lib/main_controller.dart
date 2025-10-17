import 'dart:ui';


import 'package:barber/services/app_open_ad_manager.dart';
import 'package:barber/utils/app_lifecycle_reactor.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/user_controller.dart';

class MainController extends GetxController {
  late AppOpenAdManager _appOpenAdManager;
  late AppLifecycleReactor _appLifecycleReactor;
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  void onInit() {
    super.onInit();
    _initializeAds();
    _setUserAsFreeIfFirstLaunch();
    getCod();
    _trackAppOpen();
  }

  void _trackAppOpen() {
    analytics.logEvent(
      name: 'app_open',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  void _initializeAds() {
    MobileAds.instance.initialize();
    _appOpenAdManager = AppOpenAdManager();
    _appLifecycleReactor = AppLifecycleReactor(
      appOpenAdManager: _appOpenAdManager,
    );
    _appLifecycleReactor.startListening();
  }

  Future<void> _setUserAsFreeIfFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('first_launch_done') ?? false;

    if (!isFirstLaunch) {
      // Mark as done so it doesn’t repeat
      await prefs.setBool('first_launch_done', true);

      // Set user as free (not premium)
      final userController = Get.put(UserController()); // Ensure it's available
      await userController.setPremiumStatus(false);

      // Optional: clear any previous free usage flag if needed
      await prefs.setBool('free_used', false);
    }
  }

  getCod() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String getCode = prefs.getString('code') ?? 'en-US';
    Locale locale = Locale(getCode);
    Get.updateLocale(locale);
  }

  @override
  void onClose() {
    _appLifecycleReactor.stopListening();
    super.onClose();
  }
}
