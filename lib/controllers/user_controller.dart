
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../constants/AppKey.dart';
import '../services/remotConfig.dart';

class UserController extends GetxController {
  final RxBool isPremium = false.obs;
  final remoteConfig = Get.find<RemoteConfigService>();

  @override
  void onInit() {
    super.onInit();
    loadPremiumStatus();
  }

  Future<int> getRemainingTries() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey = 'usage_day_${DateFormat('yyyy-MM-dd').format(now)}';

    final used = prefs.getInt(todayKey) ?? 0;
    return remoteConfig.dailyApiLimit.value - used;
  }

  Future<void> loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    print(prefs.getBool("isPremium"));
    isPremium.value = prefs.getBool('isPremium') ?? false;
  }

  Future<void> setPremiumStatus(bool status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPremium', status);
    isPremium.value = status;
  }

  Future<void> togglePremiumStatus() async {
    await setPremiumStatus(!isPremium.value);
  }

  /// Determines if the user should see the "limit reached" dialog
  Future<bool> shouldShowLimitDialog() async {
    if (!isPremium.value) return false; // Only premium users see the popup

    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey = 'usage_day_${DateFormat('yyyy-MM-dd').format(now)}';
    final weekKey = 'usage_week_${_getWeekKey(now)}';

    final dailyUsage = prefs.getInt(todayKey) ?? 0;
    final weeklyUsage = prefs.getInt(weekKey) ?? 0;
    print(dailyUsage);
    return dailyUsage >= remoteConfig.dailyApiLimit.value || weeklyUsage >= 100;
  }

  /// Check if user can use generator
  Future<bool> canUseGenerator() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey = 'usage_day_${DateFormat('yyyy-MM-dd').format(now)}';
    final weekKey = 'usage_week_${_getWeekKey(now)}';

    if (isPremium.value) {
      int dailyUsage = prefs.getInt(todayKey) ?? 0;
      int weeklyUsage = prefs.getInt(weekKey) ?? 0;

      return dailyUsage < remoteConfig.dailyApiLimit.value && weeklyUsage < 100;
    } else {
      return !(prefs.getBool('free_used') ?? false);
    }
  }

  /// Call this after successful generation
  Future<void> incrementUsage() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey = 'usage_day_${DateFormat('yyyy-MM-dd').format(now)}';
    final weekKey = 'usage_week_${_getWeekKey(now)}';

    if (isPremium.value) {
      int dailyUsage = (prefs.getInt(todayKey) ?? 0) + 1;
      int weeklyUsage = (prefs.getInt(weekKey) ?? 0) + 1;
      print(limitPrem - remoteConfig.dailyApiLimit.value);
      await prefs.setInt(todayKey, dailyUsage);
      await prefs.setInt(weekKey, weeklyUsage);
    } else {
      await prefs.setBool('free_used', true);
    }
  }

  /// Helper to get week key in format: yyyy-WW
  String _getWeekKey(DateTime date) {
    final weekOfYear = DateFormat('w').format(date); // Don't parse to int
    final year = date.year;
    return '$year-$weekOfYear';
  }
}
