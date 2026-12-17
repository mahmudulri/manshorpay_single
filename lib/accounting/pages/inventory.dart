import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/utils/colors.dart';

class Inventory extends StatelessWidget {
  Inventory({super.key});

  final languagesController = Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? AppColors.darkBackground : Colors.white;
    final titleColor = isDark ? AppColors.darkText : Colors.black;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          languagesController.tr("INVENTORY"),
          style: TextStyle(
            color: titleColor,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        scrolledUnderElevation: 0.0,
        surfaceTintColor: backgroundColor,
        elevation: 0.0,
        backgroundColor: backgroundColor,
        centerTitle: true,
      ),
      body: Container(height: screenHeight, width: screenWidth),
    );
  }
}
