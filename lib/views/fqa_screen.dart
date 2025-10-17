import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../controllers/fqa_controller.dart';

class FqaScreen extends StatelessWidget {
  final FAQController controller = Get.put(FAQController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: Text('FAQ'.tr, style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Transform.rotate(
            angle: 3.14159, // Rotate 180 degrees (PI radians)
            child: SvgPicture.asset(
              'assets/arrow-right-01.svg', // Path to your custom SVG arrow
              width: 24,
              height: 24,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Center(
            child: SvgPicture.asset('assets/fqa.svg', height: 100, width: 100),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Obx(() {
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.faqs.length,
                separatorBuilder: (_, __) => Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final item = controller.faqs[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        title: Text(
                          item.question,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        trailing: Icon(
                          item.isExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: Colors.white,
                        ),
                        onTap: () => controller.toggleExpansion(index),
                      ),
                      if (item.isExpanded)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4,
                          ),
                          child: Text(
                            item.answer,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                    ],
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
