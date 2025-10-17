import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/AppKey.dart';

class PrivacyPolicyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: Text('Privacy Policy'.tr, style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Transform.rotate(
            angle: 3.14159,
            child: SvgPicture.asset(
              'assets/arrow-right-01.svg',
              width: 24,
              height: 24,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PrivacyWebView(url: privacyLink), // ✅ renamed widget
    );
  }
}

class PrivacyWebView extends StatefulWidget {
  final String url;
  const PrivacyWebView({required this.url});

  @override
  State<PrivacyWebView> createState() => _PrivacyWebViewState();
}

class _PrivacyWebViewState extends State<PrivacyWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(
      controller: _controller,
    ); // this is from webview_flutter
  }
}
