import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/review_controller.dart';

void showReviewBottomSheet() {
  final controller = Get.put(ReviewController());

  Get.bottomSheet(
    Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 20, child: Divider(height: 5, color: Colors.white)),
          SizedBox(height: 10),
          Image.asset("assets/logo.png", width: 100, height: 100),
          SizedBox(height: 20),

          const Text(
            'Enjoying Ai Video App ?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Enjoying Ai Video App ?',
            style: TextStyle(
              color: Color(0xFFCED4DA),
              fontSize: 18,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),
          RatingBar.builder(
            initialRating: controller.rating.value.toDouble(), // <-- here
            minRating: 1,
            direction: Axis.horizontal,
            allowHalfRating: false,
            itemCount: 5,
            unratedColor: Colors.white,
            itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
            itemBuilder: (context, index) {
              return Obx(() {
                return Icon(
                  index < controller.rating.value
                      ? FontAwesomeIcons.solidStar
                      : FontAwesomeIcons.star,
                  color: Colors.yellow,
                );
              });
            },
            onRatingUpdate: controller.setRating,
          ),

          const SizedBox(height: 20),
          Obx(() {
            return controller.showFeedbackField.value
                ? Column(
                  children: [
                    TextField(
                      controller: controller.feedbackController, // add this
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Tell us what went wrong...',
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white12,
                        border: OutlineInputBorder(borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Feedback is shared anonymously',
                      style: TextStyle(
                        color: Color(0xFFCED4DA),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                )
                : const SizedBox.shrink();
          }),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50.0),
            child: GestureDetector(
              onTap: () async {
                final inAppReview = InAppReview.instance;

                if (controller.rating.value == 5) {
                  // 5 stars → request in-app review and open store listing
                  if (await inAppReview.isAvailable()) {
                    await inAppReview.requestReview();
                    await inAppReview.openStoreListing(
                      appStoreId: 'com.barber.barber',
                      microsoftStoreId: '00000000',
                    );
                  }
                } else {
                  // < 5 stars → send feedback via email
                  final String subject = Uri.encodeComponent(
                    "User Feedback - Rating: ${controller.rating.value}",
                  );
                  final String body = Uri.encodeComponent(
                    controller.feedbackController.text.trim(),
                  );
                  final Uri emailLaunchUri = Uri(
                    scheme: 'mailto',
                    path: 'support@bundlehub.io',
                    query: 'subject=$subject&body=$body',
                  );

                  if (await canLaunchUrl(emailLaunchUri)) {
                    await launchUrl(emailLaunchUri);
                  } else {
                    Get.snackbar("Error", "Could not open email app");
                  }
                }

                Get.back();
                Get.snackbar("Thanks!", "Your feedback was submitted");
              },
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Color(0xFFE3860B),
                ),
                child: Center(
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 10,
                    ),
                    child: Text(
                      'Submit',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}
