
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/language_controller.dart';
import '../controllers/settingController.dart';

class LanguageScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageController = Get.put(LanguageController());
    final settingController = Get.put(SettingController());

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Transform.rotate(
            angle: 3.14159,
            child: SvgPicture.asset(
              'assets/arrow-right-01.svg',
              width: 24,
              height: 24,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Center(
          child: Text('Change Language'.tr, textAlign: TextAlign.center),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Display Language'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: languageController.language.length,
              itemBuilder: (context, index) {
                return Obx(() {
                  return LanguageTile(
                    languageName:
                        languageController.language[index].toString().tr,
                    languageCode: languageController.languageCode[index],
                    isSelected: languageController.selectedIndex.value == index,
                    onSelected: () async {
                      languageController.changeLanguage(
                        languageController.languageCode[index],
                        index,
                      );

                      settingController.getCountry();
                      languageController.getselectedCountry();
                      Get.back();
                    },
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class LanguageTile extends StatelessWidget {
  final String languageName;
  final String languageCode;
  final bool isSelected;
  final VoidCallback onSelected;

  LanguageTile({
    required this.languageName,
    required this.languageCode,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(languageName, style: TextStyle(color: Colors.white)),
      trailing: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFFFE9E02) : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Color(0xFFFFE9E02) : Colors.grey,
            width: 2,
          ),
        ),
        child:
            isSelected
                ? Icon(Icons.check, size: 18, color: Colors.black)
                : null,
      ),
      onTap: onSelected,
    );
  }
}
