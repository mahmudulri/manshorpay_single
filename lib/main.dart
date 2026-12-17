import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:afrapay/controllers/currency_controller.dart';
import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/recharge_config_controller.dart';

import 'package:afrapay/global_controller/afghan_recharge_controller.dart';
import 'package:afrapay/global_controller/font_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/time_zone_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';

import 'package:afrapay/helpers/network_checker.dart';
import 'package:afrapay/routes/routes.dart';
import 'package:afrapay/services/firebase_notification_service.dart';
import 'package:afrapay/utils/app_theme.dart';

import 'controllers/app_setting_controller.dart';
import 'controllers/support_controller.dart';

// ==========================================
// FIREBASE BACKGROUND MESSAGE HANDLER
// ==========================================

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

// ==========================================
// MAIN
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Localization
  await EasyLocalization.ensureInitialized();

  // Local storage
  await GetStorage.init();

  // Firebase
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // ==========================================
  // GLOBAL CONTROLLERS
  // ==========================================

  // Theme controller
  // Loads saved theme before the app starts.
  Get.put(ThemeController(), permanent: true);

  Get.put(CurrencyController(), permanent: true);

  Get.put(RechargeConfigController(), permanent: true);

  Get.put(AfghanRechargeController(), permanent: true);

  Get.put(DashboardController(), permanent: true);

  Get.put(LanguagesController(), permanent: true);

  Get.put(Mypagecontroller(), permanent: true);

  Get.put(FontController(), permanent: true);

  Get.put(SupportController(), permanent: true);
  Get.put(AppSettingController(), permanent: true);

  // ==========================================
  // FIREBASE NOTIFICATIONS
  // ==========================================

  FirebaseNotificationService.instance.configure(
    refreshOrders: (Map<String, dynamic> data) async {},

    refreshGeneralNotifications: (Map<String, dynamic> data) async {},

    refreshBalance: (Map<String, dynamic> data) async {},

    refreshPayments: (Map<String, dynamic> data) async {},

    refreshHawala: (Map<String, dynamic> data) async {},
  );

  await FirebaseNotificationService.instance.initialize();

  // ==========================================
  // START APP
  // ==========================================

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('fa', 'IR'),
        Locale('ar', 'AE'),
        Locale('ps', 'AF'),
        Locale('tr', 'TR'),
        Locale('bn', 'BD'),
      ],
      path: 'assets/langs',
      fallbackLocale: const Locale('en', 'US'),
      child: const MyApp(),
    ),
  );
}

// ==========================================
// MY APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GetStorage box = GetStorage();

  final ThemeController themeController = Get.find<ThemeController>();

  final TimeZoneController timeZoneController = Get.put(TimeZoneController());

  // ==========================================
  // INIT STATE
  // ==========================================

  @override
  void initState() {
    super.initState();

    initTimezone();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      DependencyInjection.init();
    });
  }

  // ==========================================
  // TIMEZONE
  // ==========================================

  void initTimezone() {
    final Duration offset = DateTime.now().timeZoneOffset;

    timeZoneController.sign = offset.isNegative ? '-' : '+';

    timeZoneController.hour = offset.inHours.abs().toString().padLeft(2, '0');

    timeZoneController.minute = (offset.inMinutes.abs() % 60)
        .toString()
        .padLeft(2, '0');

    debugPrint(
      'Offset = '
      '${timeZoneController.sign}'
      '${timeZoneController.hour}:'
      '${timeZoneController.minute}',
    );
  }

  // ==========================================
  // APP BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Automatically rebuild when theme changes.
      final ThemeMode currentThemeMode = themeController.themeMode;

      return GetMaterialApp(
        debugShowCheckedModeBanner: false,

        // ==================================
        // LIGHT & DARK THEME
        // ==================================
        theme: AppTheme.lightTheme,

        darkTheme: AppTheme.darkTheme,

        themeMode: currentThemeMode,

        // ==================================
        // LOCALIZATION
        // ==================================
        localizationsDelegates: context.localizationDelegates,

        supportedLocales: context.supportedLocales,

        locale: context.locale,

        // ==================================
        // ROUTING
        // ==================================
        initialRoute: splash,

        getPages: myroutes,
      );
    });
  }

  // ==========================================
  // LANGUAGE UPDATE
  // ==========================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Get.updateLocale(context.locale);
    });
  }
}
