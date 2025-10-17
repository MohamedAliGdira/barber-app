import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/remotConfig.dart';

class SplashController extends GetxController
    with SingleGetTickerProviderMixin {
  late List<AnimationController> animationControllers;
  final List<Offset> starPositions = [];
  final List<Animation<double>> floatAnimations = [];

  final remoteConfig = Get.find<RemoteConfigService>(); // <-- Find your config

  @override
  void onInit() {
    super.onInit();

    final random = Random();

    // Initialize star positions
    starPositions.add(Offset(-0.8, -0.5 + random.nextDouble()));
    starPositions.add(Offset(0.8, -0.7 + random.nextDouble() * 1.4));
    starPositions.add(Offset(0.8, -0.7 + random.nextDouble() * 1.4));

    // Create animation controllers
    animationControllers = List.generate(3, (index) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 1500 + random.nextInt(1000)),
      )..repeat(reverse: true);
    });

    // Create float animations
    for (int i = 0; i < 3; i++) {
      floatAnimations.add(
        Tween<double>(begin: -0.05, end: 0.05).animate(
          CurvedAnimation(
            parent: animationControllers[i],
            curve: Curves.easeInOut,
          ),
        ),
      );
    }

    Future.delayed(const Duration(seconds: 3), () async {
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

      if (remoteConfig.introEnabled.value) {
        // Always show onboarding if intro is enabled remotely
        Get.offAllNamed('/onboarding');
      } else if (!hasSeenOnboarding) {
        // Show onboarding only on first launch
        Get.offAllNamed('/onboarding');
      } else {
        // Otherwise go to home
        Get.offAllNamed('/login');
      }
    });
  }

  @override
  void onClose() {
    for (var controller in animationControllers) {
      controller.dispose();
    }
    super.onClose();
  }
}
