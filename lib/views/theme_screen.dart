import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/Theme_controller.dart';

class ThemeScreen extends StatelessWidget {
  final controller = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Get.theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text("Theme".tr, style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: BackButton(color: Colors.white),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Themes'.tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Light mode card - DISABLED
                    Expanded(
                      child: Opacity(
                        opacity: 0.5,
                        child: _buildThemeCard(
                          label: "Light",
                          imagePath: "assets/light.png",
                          selected: false,
                          onTap: () {},
                        ),
                      ),
                    ),

                    SizedBox(width: 40),
                    // Dark mode card - ENABLED
                    _buildThemeCard(
                      label: "Dark".tr,
                      imagePath: "assets/dark.png",
                      selected:
                          controller.isDarkMode.value &&
                          !controller.isSystemMode.value,
                      onTap: () => controller.setTheme("dark"),
                    ),
                    SizedBox(width: 20),
                  ],
                ),

                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Theme'.tr,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Theme will follow device settings".tr,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    // Disabled switch
                    Switch(
                      value: controller.isSystemMode.value,
                      onChanged: null, // Disables the toggle
                      activeColor: Color(0xFFFE9E02),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeCard({
    required String imagePath,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 236,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border:
                  selected
                      ? Border.all(color: Color(0xFFFE9E02), width: 2)
                      : null,
            ),
            child: Image.asset(imagePath, fit: BoxFit.cover),
          ),
          SizedBox(height: 8),
          Icon(
            selected ? Icons.check_box : Icons.check_box_outline_blank,
            color: Color(0xFFFE9E02),
          ),
          SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
