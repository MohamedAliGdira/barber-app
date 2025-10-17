import 'package:flutter/material.dart';



class AppTheme {
  static final dark = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.black,
    primaryColor: Colors.white,
    focusColor: const Color(0xFFE3860B),
    cardColor: const Color(0xff2a2a2a),
    hintColor: Colors.black,
    extensions: [
    ],
  );

  static final light = ThemeData.light().copyWith(
    scaffoldBackgroundColor: Colors.white,
    primaryColor: Colors.black,
    focusColor: const Color(0xFFE3860B),
    cardColor: const Color(0xffeae8e8),
    hintColor: Colors.white,
    extensions: [
    ],
  );
}
