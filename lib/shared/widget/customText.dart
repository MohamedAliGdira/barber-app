import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomText extends StatelessWidget {
  final String text;
  final fontcolor;
  final fontsize;
  final fontweight;
  TextAlign? textAlign;
  final maxline;
  CustomText(
      {super.key,
      this.maxline,
      required this.text,
      this.fontcolor,
      this.textAlign,
      this.fontsize,
      this.fontweight});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        color: fontcolor,
        fontSize: fontsize,
        fontFamily: GoogleFonts.poppins.toString(),
        fontWeight: fontweight,
      ),
    );
  }
}
