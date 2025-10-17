import 'dart:async';
import 'dart:ui';
import 'package:barber/services/remotConfig.dart';
import 'package:barber/routes/app_pages.dart';
import 'package:barber/views/splash_screen.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'Language Json/TranslationKey/translationKey.dart';
import 'ThemeService/AppTheme.dart';
import 'constants/constant.dart';
import 'controllers/Theme_controller.dart';
import 'controllers/authController.dart';
import 'controllers/user_controller.dart';
import 'main_controller.dart';

Future<void> main() async {
  // Create a group to run all initializations and catch errors
  await runZonedGuarded(
        () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase
      await Firebase.initializeApp();
      // Initialize Analytics
      final analytics = FirebaseAnalytics.instance;
      Get.put(analytics); // Make analytics available via GetX
      // Initialize Crashlytics
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      // Pass all uncaught errors to Crashlytics
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

      MobileAds.instance.initialize();
      await FastCachedImageConfig.init();

      // Initialize RemoteConfigService
      final remoteConfigService = Get.put(RemoteConfigService());
      await remoteConfigService.initializeRemoteConfig();

      print("✅ Remote config initialized");

      Get.put(UserController());
      // Load local cached config first



      runApp(const MyApp());
    },
        (error, stack) {
      // Record any errors that occur during initialization
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    MainController mainController = Get.put(MainController());
    ThemeController themeController = Get.put(ThemeController());
    return GetMaterialApp(
      translationsKeys: AppTranslationKey.translationkeys,
      locale: Get.deviceLocale,
      debugShowCheckedModeBanner: false,
      darkTheme: AppTheme.dark,
      theme: AppTheme.light,
      themeMode:
      themeController.isSystemMode.value
          ? ThemeMode.system
          : (themeController.isDarkMode.value
          ? ThemeMode.dark
          : ThemeMode.light),
      getPages: AppPages.pages,
      home: SplashScreen(),
    );
  }
}

class TokenInterceptor extends GetMiddleware {
  final AuthController authController = Get.find<AuthController>();

  @override
  Future<GetNavConfig?> redirectDelegate(GetNavConfig route) async {
    // Check if token is expired and refresh it if needed
    if (authController.authToken.isNotEmpty) {
      // You might want to add JWT expiration check here
      // For now, we'll just ensure the token is valid
      final response = await http.get(
        Uri.parse('$baseUrl/user/me'),
        headers: {'Authorization': 'Bearer ${authController.authToken.value}'},
      );

      if (response.statusCode == 401) {
        // Token expired, try to refresh
        final newToken = await authController.refreshAuthToken();
        if (newToken == null) {
          // Refresh failed, logout user
          await authController.logout();
          return GetNavConfig.fromRoute('/login');
        }
      }
    }
    return await super.redirectDelegate(route);
  }
}
