import 'package:get/get.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/AppKey.dart';


class SettingController extends GetxController {
  RxBool light = false.obs;
  RxString getcountryName = "".obs;

  @override
  void onInit() {
    super.onInit();
    getCountry();
  }

  Future<void> getCountry() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    getcountryName.value = prefs.getString('country') ?? 'English';

    print(getcountryName);
  }

  // for use Privacy policy and Terms of service option

  Future<void> launchURL(String url) async {
    Uri value = Uri.parse(url);
    if (await launchUrl(value)) {
      throw Exception('Could not launch $url');
    }
  }

  // for use rate the app option

  Future<void> RatetheApp() async {
    final InAppReview inAppReview = InAppReview.instance;

    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    }
  }

  // for use Share the app
  void shareAppLink() {
    Share.share(shareApp);
  }

}
