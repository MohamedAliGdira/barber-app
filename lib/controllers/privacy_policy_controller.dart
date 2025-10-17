import 'package:get/get.dart';

import '../models/PolicyItem.dart';

class PrivacyPolicyController extends GetxController {
  var sections = <PolicyItem>[
    PolicyItem(
      title: "1. Introduction",
      content: "Intro content goes here...",
    ),
    PolicyItem(
      title: "2. Personal Data We Collect",
      content: "Data collection details go here...",
    ),
    PolicyItem(
      title: "3. Cookie Policy",
      content: '''
Welcome to FunHub! This Cookie Policy explains how we use cookies and similar tracking technologies when you visit or interact with our app and website...

[Continue full paragraph as in your screenshot]
''',
    ),
  ].obs;

  void toggle(int index) {
    sections[index].isExpanded = !sections[index].isExpanded;
    sections.refresh();
  }
}
