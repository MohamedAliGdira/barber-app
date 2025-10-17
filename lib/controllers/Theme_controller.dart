import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import '../ThemeService/AppTheme.dart';

class ThemeController extends GetxController {
  var isDarkMode = true.obs;
  var isSystemMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    getThemeMode();
  }

  Future<void> getThemeMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool("isDarkMode") ?? true;
    isSystemMode.value = prefs.getBool("isSystemMode") ?? false;

    if (isSystemMode.value) {
      Get.changeThemeMode(ThemeMode.system);
    } else {
      Get.changeTheme(isDarkMode.value ? AppTheme.dark : AppTheme.light);
    }

    update();
  }

  Future<void> setTheme(String mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (mode == "dark") {
      isSystemMode.value = false;
      isDarkMode.value = true;
      await prefs.setBool("isDarkMode", true);
      await prefs.setBool("isSystemMode", false);
      Get.changeTheme(AppTheme.dark);
    } else if (mode == "light") {
      isSystemMode.value = false;
      isDarkMode.value = false;
      await prefs.setBool("isDarkMode", false);
      await prefs.setBool("isSystemMode", false);
      Get.changeTheme(AppTheme.light);
    } else if (mode == "system") {
      isSystemMode.value = true;
      await prefs.setBool("isSystemMode", true);
      Get.changeThemeMode(ThemeMode.system);
    }

    update();
  }
}
