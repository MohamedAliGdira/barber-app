import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/AppKey.dart';

class ReportBottomSheetController extends GetxController {
  var selectedReason = ''.obs; // Reactive variable to store selected reason

  void selectReason(String reason) {
    selectedReason.value = reason;
  }

  Future<void> sendReportEmail(BuildContext context, String imageUrl) async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();

    final String appName = packageInfo.appName;
    final String appVersion = packageInfo.version;

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email, // from appkey.dart
      queryParameters: {
        'subject': 'Content Report - ${DateTime.now()}',
        'body': '''I would like to report the following image:

$imageUrl

Reason: ${selectedReason.value}

App: $appName
Version: $appVersion
''',
      },
    );


    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch email client')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }
}

class ReportBottomSheet extends StatelessWidget {
  final String imageUrl;

  const ReportBottomSheet({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReportBottomSheetController()); // Initialize controller

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            "Let us know what's wrong with this image",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          _buildReportOption(context, 'NSFW (Nudity or sexual content)', controller),
          _buildReportOption(context, 'Violence or Gore', controller),
          _buildReportOption(context, 'Hate Speech or Harassment', controller),
          _buildReportOption(context, 'Spam or Irrelevant Content', controller),
          _buildReportOption(context, 'Copyright Violation', controller),
          const SizedBox(height: 20),
          Obx(() => GestureDetector(
            onTap: controller.selectedReason.value.isEmpty
                ? null
                : () => controller.sendReportEmail(context, imageUrl), // Disable if no reason selected
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [
                    controller.selectedReason.value.isEmpty
                        ? Colors.grey
                        : const Color(0xFFFE9E02),
                    controller.selectedReason.value.isEmpty
                        ? Colors.grey
                        : const Color(0xFFFF7803),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'report'.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildReportOption(BuildContext context, String text, ReportBottomSheetController controller) {
    return Obx(() {
      bool isSelected = controller.selectedReason.value == text;
      return GestureDetector(
        onTap: () {
          controller.selectReason(text); // Update selected reason
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: Color(0xFFFF7803),
              ),
              const SizedBox(width: 12),
              Text(
                text,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    });
  }
}