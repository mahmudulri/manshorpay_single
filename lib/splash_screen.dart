import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';

import 'routes/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final DashboardController dashboardController =
      Get.find<DashboardController>();

  final GetStorage box = GetStorage();

  final LanguagesController languagesController =
      Get.isRegistered<LanguagesController>()
      ? Get.find<LanguagesController>()
      : Get.put(LanguagesController());

  Future<void> checkData() async {
    try {
      // Restore previously selected language.
      final String savedLanguage =
          box.read("language")?.toString().trim() ?? "";

      final String languageShortName = savedLanguage.isNotEmpty
          ? savedLanguage
          : "En";

      // Find saved language information.
      final matchedLang = languagesController.alllanguagedata.firstWhere(
        (lang) => lang["name"] == languageShortName,
        orElse: () => {
          "name": "En",
          "fullname": "English",
          "isoCode": "en",
          "region": "US",
          "direction": "ltr",
        },
      );

      final String restoredLanguage = matchedLang["name"]?.toString() ?? "En";

      final String isoCode = matchedLang["isoCode"]?.toString() ?? "en";

      final String region = matchedLang["region"]?.toString() ?? "US";

      final String direction = matchedLang["direction"]?.toString() ?? "ltr";

      // Synchronize all language settings with GetStorage.
      await box.write("language", restoredLanguage);
      await box.write("language_iso", isoCode);
      await box.write("language_region", region);
      await box.write("direction", direction);

      debugPrint("🌐 Restored Language: $restoredLanguage");
      debugPrint("🌐 Locale: $isoCode-$region");
      debugPrint("🌐 Direction: $direction");
      debugPrint("🌐 API Language: ${box.read("language_iso")}");

      if (!mounted) return;

      // Synchronize internal translations.
      languagesController.changeLanguage(restoredLanguage);

      if (!mounted) return;

      // Synchronize EasyLocalization.
      final Locale locale = Locale(isoCode, region);

      await context.setLocale(locale);

      if (!mounted) return;

      // Check authentication.
      final userToken = box.read("userToken");

      if (userToken == null || userToken.toString().trim().isEmpty) {
        Get.offAllNamed(welcomescreen);
      } else {
        dashboardController.fetchDashboardData();

        Get.offAllNamed(basescreen);
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Splash Screen Error: $e");
      debugPrint("❌ Stack Trace: $stackTrace");

      if (!mounted) return;

      // Prevent the application from getting stuck.
      final userToken = box.read("userToken");

      if (userToken == null || userToken.toString().trim().isEmpty) {
        Get.offAllNamed(welcomescreen);
      } else {
        dashboardController.fetchDashboardData();
        Get.offAllNamed(basescreen);
      }
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      await checkData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: Image.asset("assets/icons/logo.png", height: 180)),
    );
  }
}
