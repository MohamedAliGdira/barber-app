import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottie/lottie.dart';
import '../controllers/onboarding_controller.dart';
import '../shared/widget/banner_ad.dart';

class OnboardingScreen extends StatelessWidget {
  OnboardingScreen({super.key});

  final OnboardingController controller = Get.put(OnboardingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF050015),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: PageView(
                    controller:
                        controller.pageController, // Connect the controller
                    onPageChanged: controller.onPageChanged,
                    children: [
                      _buildOnboardingPage(
                        imagePath: 'assets/onboarding1.png',
                        title: 'Look Sharp, Feel Confident'.tr,
                        description:
                            'Book your favorite barber and get the perfect cut whenever you want — effortlessly.'
                                .tr,
                        context: context,
                      ),
                      _buildOnboardingPage(
                        imagePath: 'assets/onboarding2.png',
                        title: 'Your Style, Your Way'.tr,
                        description:
                            'Explore trending styles or show your barber what you want — all inside the app.'
                                .tr,
                        context: context,
                      ),
                      if (controller.remoteConfig.adsEnabled.value)
                        Obx(
                          () =>
                              controller.fullNativeAdIsLoaded.value
                                  ? Stack(
                                    children: [
                                      buildNativeAdFullScreenSlide(context),
                                      Obx(
                                        () =>
                                            controller.showSwipeAnimation.value
                                                ? Container(
                                                  color: Colors.black
                                                      .withOpacity(0.3),
                                                )
                                                : const SizedBox.shrink(),
                                      ),
                                      Obx(
                                        () =>
                                            controller.showSwipeAnimation.value
                                                ? Center(
                                                  child: Lottie.asset(
                                                    "assets/swipe_animation.json",
                                                    width: 150,
                                                    height: 150,
                                                  ),
                                                )
                                                : const SizedBox.shrink(),
                                      ),
                                    ],
                                  )
                                  : const SizedBox.shrink(),
                        ),
                      _buildOnboardingPage(
                        imagePath: 'assets/onboarding3.png',
                        title: 'Fast Booking, No Waiting',
                        description:
                            'Schedule your appointment in seconds and skip the line — it’s that easy!',
                        context: context,
                      ),
                      _buildOnboardingPage(
                        imagePath: 'assets/onboarding4.png',
                        title: 'Exclusive Offers & Loyalty Rewards',
                        description:
                            'Get discounts, earn loyalty points, and enjoy special offers made just for you.',
                        context: context,
                      ),
                    ],
                  ),
                ),
                Obx(() {
                  return controller.currentPage.value == 2
                      ? const SizedBox.shrink()
                      : _buildPageIndicator(controller.currentPage.value);
                }),
                Obx(() {
                  print(controller.remoteConfig.adsEnabled.value ? 3 : 2);
                  print(
                    controller.currentPage.value ==
                        (controller.remoteConfig.adsEnabled.value ? 2 : 3),
                  );
                  return (controller.currentPage.value ==
                          (controller.remoteConfig.adsEnabled.value ? 2 : 3))
                      ? const SizedBox.shrink()
                      : _buildNavigationButtons();
                }),

                const SizedBox(height: 10),
              ],
            ),
            Obx(() {
              if (controller.isBannerAdLoaded.value &&
                  controller.currentPage.value != 2) {
                return Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: SizedBox(height: 80, child: NativeAdBannerWidget()),
                );
              } else {
                return const SizedBox.shrink();
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required String imagePath,
    required String title,
    required String description,
    required BuildContext context,
  }) {
    int index =
        imagePath.contains('1')
            ? 0
            : imagePath.contains('2')
            ? 1
            : 2;

    Widget imageWidget;

    if (index == 0) {
      // First image: Rounded corner with gradient overlay
      imageWidget = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.5,
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(1), Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (index == 1) {
      // Second image: Full width
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),

          child: Image.asset(
            imagePath,
            fit: BoxFit.fill,
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.5,
          ),
        ),
      );
    } else {
      // Third image: Full width and height
      imageWidget = Stack(
        children: [
          Image.asset(
            imagePath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.5,
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(1), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        imageWidget,
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'SF Pro',
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: 'SF Pro',
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator(int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        controller.remoteConfig.adsEnabled.value ? 4 : 3,
        (index) {
          return Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  currentIndex == index
                      ? const Color(0xFFE3860B)
                      : Colors.grey.withOpacity(0.4),
            ),
          );
        },
      ),
    );
  }

  Widget buildNativeAdSlide(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.5,
            color: Colors.black,
            child: AdWidget(ad: controller.nativeAd!),
          ),
        ],
      ),
    );
  }

  Widget buildNativeAdFullScreenSlide(BuildContext context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Container(
              color: Colors.black,
              width: double.infinity,
              child: AdWidget(ad: controller.fullNativeAd!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Obx(
        () => Column(
          children: [
            Row(
              children: [
                // Skip Button (only shown on first two pages)
                if (controller.currentPage.value < controller.totalPages - 1)
                  Expanded(
                    child: GestureDetector(
                      onTap: controller.skipToEnd,
                      child: Container(
                        height: 57,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color(0xFFF343A40),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Skip'.tr,
                            style: TextStyle(
                              color: Color(0xFFF343A40),
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (controller.currentPage.value < controller.totalPages - 1)
                  const SizedBox(width: 10),
                // Next/Get Started Button
                Expanded(
                  child: GestureDetector(
                    onTap: controller.nextPage,
                    child: Container(
                      height: 57,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3860B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Center(
                        child: Text(
                          controller.currentPage.value ==
                                  controller.totalPages - 1
                              ? 'Get Started'.tr
                              : 'Next'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
