import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomButtom extends StatelessWidget {
  var ontap;
  var btntext;
  var btncolor;
  var backgroundcolor;
  Icon? sufixicon;
  Icon? prefixicon;
  CustomButtom(
      {super.key,
      required this.backgroundcolor,
      required this.btncolor,
      required this.btntext,
      required this.ontap,
      this.sufixicon,
      this.prefixicon});

  @override
  Widget build(BuildContext context) {
    var Height = MediaQuery.of(context).size.height;
    return InkWell(
      onTap: ontap,
      child: Container(
        height: Height * 0.07,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: backgroundcolor,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                child: prefixicon,
              ),
              Center(
                  child: Text(
                btntext,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: btncolor,
                ),
              )),
              Container(
                child: sufixicon,
              )
            ],
          ),
        ),
      ),
    );
  }
}
