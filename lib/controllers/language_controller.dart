import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  var selectedLanguage = Get.locale!.languageCode.obs;
  RxInt selectedIndex = 0.obs;
  String? code;
  String? countryName;

  int getselectContry = 0;
  // var languageCode =

  changeLanguage(String lang, int index) async {
    Locale locale = Locale(lang);
    Get.updateLocale(locale);
    selectedLanguage.value = lang;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("code", locale.languageCode);
    await prefs.setString("country", language[index]); // 👈 Save language name
    await prefs.setInt("selectedCountry", index);

    code = prefs.getString('code');
    countryName = prefs.getString('country');
    selectedIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    getselectedCountry();
  }

  Future<void> getselectedCountry() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    getselectContry = prefs.getInt('selectedCountry') ?? 0;
    countryName = prefs.getString('country') ?? language[getselectContry];
    selectedIndex.value = getselectContry;
  }

  RxList languageCode = ["en-US", "ar-AR", "fre-FRE", "sp-SP"].obs;

  RxList language = ["English", "arabic", "french", "spanish"].obs;
}
