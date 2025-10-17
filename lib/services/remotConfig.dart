import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RemoteConfigService extends GetxService {
  var  remoteConfig= FirebaseRemoteConfig.instance;

  // Observable variables
  var appName = 'Default App'.obs;
  var versionCode = 1.obs;

  var adsEnabled = false.obs;
  var introEnabled = false.obs;
  var adFullShow = 0.0.obs;
  var adNativeShow = 0.0.obs;
  var adInterstitialFreq = 3.obs;

  var getPremium = ''.obs;
  var getFree = ''.obs;
  var submitFeedbackApi = ''.obs;
  var dailyApiLimit = 0.obs;

  // Timer for periodic fetching
  Duration fetchInterval = const Duration(hours: 12);
  DateTime? lastFetchTime;

  @override
  void onInit() {
    super.onInit();

  }

  Future<void> initializeRemoteConfig() async {

    try {

      print("hooooooooooooafazazfazfa");
      // Set default val ues
      await remoteConfig.setDefaults({
        'app_name': 'Default App',
        'version_code': 1,
        'ads_enabled': false,
        'intro_enabled': false,
        'ad_full_show': 0.0,
        'ad_native_show': 0.0,
        'ad_interstitial_freq': 3,
        'get_premium': '',
        'get_free': '',
        'daily_limit': 0,
      });

      // Set cache expiration
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 50),

          minimumFetchInterval: const Duration(hours: 12),
        ),
      );



      // Then fetch and activate remote values
      await fetchAndActivate();
      // Load local cached values first
      await loadFromLocal();
    } catch (e) {
      print('Error initializing Remote Config: $e');
    }
  }

  Future<bool> fetchAndActivate() async {
    print("🚀 Entering fetchAndActivate()");

    try {


      final result = await remoteConfig.fetchAndActivate();
      print("✅ Remote Config fetch result: $result");

      lastFetchTime = DateTime.now();

      final packageInfo = await PackageInfo.fromPlatform();
      final int localVersionCode = int.tryParse(packageInfo.buildNumber) ?? 1;
      final int remoteVersion = remoteConfig.getInt('version_code');

      print("📦 Local version: $localVersionCode | Remote version: $remoteVersion");

      if (localVersionCode <= remoteVersion) {
        await updateValuesFromRemoteConfig();
        return true;
      } else {
        print("📦 Local version is newer — skipping update");
        return false;
      }
    } catch (e) {
      print('❌ Error fetching remote config: $e');
      return false;
    }
  }

  Future<void> updateValuesFromRemoteConfig() async {
    final prefs = await SharedPreferences.getInstance();

    appName.value = remoteConfig.getString('app_name');
    versionCode.value = remoteConfig.getInt('version_code');

    adsEnabled.value = remoteConfig.getBool('ads_enabled');
    introEnabled.value = remoteConfig.getBool('intro_enabled');
    adFullShow.value = remoteConfig.getDouble('ad_full_show');
    adNativeShow.value = remoteConfig.getDouble('ad_native_show');
    adInterstitialFreq.value = remoteConfig.getInt('ad_interstitial_freq');

    getPremium.value = remoteConfig.getString('get_premium');
    getFree.value = remoteConfig.getString('get_free');
    dailyApiLimit.value = remoteConfig.getInt('daily_limit');

    // Save to SharedPreferences
    await prefs.setString('app_name', appName.value);
    await prefs.setInt('version_code', versionCode.value);
    await prefs.setBool('ads_enabled', adsEnabled.value);
    await prefs.setBool('intro_enabled', introEnabled.value);
    await prefs.setDouble('ad_full_show', adFullShow.value);
    await prefs.setDouble('ad_native_show', adNativeShow.value);
    await prefs.setInt('ad_interstitial_freq', adInterstitialFreq.value);
    await prefs.setString('get_premium', getPremium.value);
    await prefs.setString('get_free', getFree.value);
    await prefs.setInt('daily_api_limit', dailyApiLimit.value);
  }

  // Load from SharedPreferences (on app start)
  Future<void> loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();

    appName.value = prefs.getString('app_name') ?? appName.value;
    versionCode.value = prefs.getInt('version_code') ?? versionCode.value;

    adsEnabled.value = prefs.getBool('ads_enabled') ?? adsEnabled.value;
    introEnabled.value = prefs.getBool('intro_enabled') ?? introEnabled.value;
    adFullShow.value = prefs.getDouble('ad_full_show') ?? adFullShow.value;
    adNativeShow.value =
        prefs.getDouble('ad_native_show') ?? adNativeShow.value;
    adInterstitialFreq.value =
        prefs.getInt('ad_interstitial_freq') ?? adInterstitialFreq.value;

    getPremium.value = prefs.getString('get_premium') ?? getPremium.value;
    getFree.value = prefs.getString('get_free') ?? getFree.value;
    dailyApiLimit.value =
        prefs.getInt('daily_api_limit') ?? dailyApiLimit.value;
  }
}
