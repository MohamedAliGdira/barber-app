import 'package:get/get.dart';

import '../models/FAQItem.dart';

class FAQController extends GetxController {
  var faqs = <FAQItem>[
    FAQItem(
      question: "What is the AI Video Generator app?",
      answer:
      "AI Video Generator allows users to create high-quality videos using AI by providing either a text prompt or an image. The app uses advanced AI technology to generate videos quickly and efficiently.",
    ),
    FAQItem(question: "How do I create a video?", answer: "Step-by-step instructions..."),
    FAQItem(question: "How does the coin-based system work?", answer: "Explanation of coin usage..."),
    FAQItem(question: "What subscription plans are available?", answer: "List of plans and pricing..."),
    FAQItem(question: "Where can I find my created videos?", answer: "You can find them in the 'My Videos' tab."),
    FAQItem(question: "Can I use any image for video generation?", answer: "Only supported image formats are allowed."),
    FAQItem(question: "What video formats and resolutions are supported?", answer: "MP4, 1080p, 720p etc."),
    FAQItem(question: "How do I purchase coins?", answer: "Go to the Store tab and follow the instructions."),
  ].obs;

  void toggleExpansion(int index) {
    faqs[index].isExpanded = !faqs[index].isExpanded;
    faqs.refresh();
  }
}
