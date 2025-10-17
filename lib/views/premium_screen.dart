import 'package:barber/views/privacy_policy_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/premiumController.dart';


class PremiumScreen extends StatelessWidget {
  PremiumScreen({super.key});

  final PremiumScreenController controller = Get.put(PremiumScreenController());

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background image
          SizedBox(
            height: height * 0.6,
            width: width,
            child: Image.asset(
              "assets/premium.png",
              fit: BoxFit.cover,
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Close button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Title
                  Text(
                    "Get Premium Access".tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Powered by badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Color(0xFFFBD39F), width: 1),
                    ),
                    child: Text(
                      "Powered By ChatGPT API".tr,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Features list
                  featureRow("Get 6000 Coins".tr),
                  featureRow("Unlimited AI Creation".tr),
                  featureRow("Faster Image Processing".tr),
                  featureRow("No Ads, No Watermarks".tr),

                  const SizedBox(height: 30),

                  // Plans
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Column(
                      children: [
                        buildPlanTile(
                          title: "Weekly Access".tr,
                          price: controller.getPriceForPlan("weekly"),
                          pricingWeek: controller.getPriceForPlan("weekly"),
                          per: "Per Week".tr,
                          isSelected: controller.selectedPlan.value == "weekly",
                          onTap: () => controller.selectPlan("weekly"),
                        ),



                        const SizedBox(height: 10),

                        Stack(
                          children: [
                            buildPlanTile(
                              title: "Yearly Access".tr,
                              price: controller.getPriceForPlan("yearly"),
                              pricingWeek: controller.getPriceForPlan("yearly"),
                              per: "Per Year".tr,
                              isSelected: controller.selectedPlan.value == "yearly",
                              onTap: () => controller.selectPlan("yearly"),
                            ),
                            Positioned(
                              top: -8,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFA536), Color(0xFFFF7155)],
                                  ),
                                ),
                                child: const Text(
                                  "Save 78%",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  // Subscribe button
                  GestureDetector(
                    onTap: () => controller.buy(),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFE9E02), Color(0xFFFF7803)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'Subscribe Now'.tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "No Payment Now. Cancel Anytime".tr,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),

                  const SizedBox(height: 10),

                  // Terms and conditions
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        height: 2,
                      ),
                      children: [
                        TextSpan(
                          text: "By subscribing you agree to our ".tr,
                        ),
                        TextSpan(
                          text: "Terms of Service".tr,
                          style: const TextStyle(color: Colors.blue),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => Get.to(() => PrivacyPolicyPage()),
                        ),
                        TextSpan(text: " and ".tr),
                        TextSpan(
                          text: "Privacy Policy".tr,
                          style: const TextStyle(color: Colors.blue),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => Get.to(() => PrivacyPolicyPage()),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Restore purchases
                  TextButton(
                    onPressed: () => controller.restorePurchases(),
                    child: Text(
                      "Restore Purchase".tr,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget featureRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }

  Widget buildPlanTile({
    required String title,
    required String price,
    required bool isSelected,
    required VoidCallback onTap,
    required String pricingWeek,
    required String per,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.withOpacity(0.2) : Colors.black54,
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.white30,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? Colors.orange : Colors.white54,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        pricingWeek,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        per,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}