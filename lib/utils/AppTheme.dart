import 'package:flutter/material.dart';


class AppTheme {

  static final dark = ThemeData.dark().copyWith(
    scaffoldBackgroundColor:  Colors.black,
    primaryColor: Colors.white,
    focusColor:const Color(0xffbbec03),
    cardColor:  Color(0xff2a2a2a),
    hintColor: Colors.black,
  );

  static final light = ThemeData.light().copyWith(
    scaffoldBackgroundColor: Colors.white,
    primaryColor: Colors.black,
    focusColor:const Color(0xffbbec03),
    cardColor: Color(0xffeae8e8),
    hintColor: Colors.white,
  );
}
