import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  final GetStorage _storage = GetStorage();

  static const String _themeKey = 'manshorpay_dark_mode';

  final RxBool isDarkMode = false.obs;

  ThemeMode get themeMode =>
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    _loadSavedTheme();
  }

  void _loadSavedTheme() {
    // Default theme is light.
    isDarkMode.value = _storage.read<bool>(_themeKey) ?? false;
  }

  Future<void> setDarkMode(bool enabled) async {
    if (isDarkMode.value == enabled) return;

    isDarkMode.value = enabled;

    Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);

    await _storage.write(_themeKey, enabled);
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!isDarkMode.value);
  }

  Future<void> enableLightMode() async {
    await setDarkMode(false);
  }

  Future<void> enableDarkMode() async {
    await setDarkMode(true);
  }
}
