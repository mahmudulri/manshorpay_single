import 'package:afrapay/controllers/bundle_controller.dart';
import 'package:afrapay/controllers/country_list_controller.dart';
import 'package:afrapay/controllers/service_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/models/country_list_model.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'recharge_screen.dart';

class InternetPack extends StatefulWidget {
  const InternetPack({super.key});

  @override
  State<InternetPack> createState() => _InternetPackState();
}

class _InternetPackState extends State<InternetPack> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final CountryListController countrylistController = Get.put(
    CountryListController(),
  );
  final BundleController bundleController = Get.put(BundleController());
  final ServiceController serviceController = Get.put(ServiceController());
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _secondary =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rebuild the labels and colors when the language or theme changes.
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;

      final dark = _dark;
      final background = _background;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: background,
          systemNavigationBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          resizeToAvoidBottomInset: true,
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 14),
                _buildSectionLabel(),
                const SizedBox(height: 11),
                Expanded(child: _buildCountryList()),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: mypagecontroller.goBack,
            tooltip: 'Back',
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              languagesController.tr('COUNTRY_SELECTION'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 9),
          _headerButton(
            icon: themeController.isDarkMode.value
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            onTap: themeController.toggleTheme,
            tooltip: 'Change theme',
          ),
          const SizedBox(width: 7),
          _headerButton(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            tooltip: 'Menu',
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
        ),
      ),
    );
  }

  // Keep the existing BOOKING_FOR text without the oversized banner.
  Widget _buildSectionLabel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Container(
            height: 25,
            width: 25,
            decoration: BoxDecoration(
              color: _dark
                  ? AppColors.primaryColor.withOpacity(0.22)
                  : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.public_rounded,
              size: 15,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              languagesController.tr('BOOKING_FOR'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryList() {
    return Obx(() {
      if (countrylistController.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        );
      }

      final countries = countrylistController.finalCountryList;
      if (countries.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: countries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final Country country = countries[index];
          return _buildCountryItem(country);
        },
      );
    });
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 90, 20, 0),
      children: [
        Center(
          child: Container(
            height: 66,
            width: 66,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: Icon(Icons.public_off_outlined, size: 29, color: _secondary),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          languagesController.tr('NO_DATA_FOUND'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _secondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCountryItem(Country country) {
    final flagUrl = country.countryFlagImageUrl?.toString() ?? '';

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _selectCountry(country),
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              _buildCountryFlag(flagUrl),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  country.countryName ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.22,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 29,
                width: 29,
                decoration: BoxDecoration(
                  color: _dark
                      ? AppColors.primaryColor.withOpacity(0.18)
                      : AppColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountryFlag(String flagUrl) {
    return Container(
      width: 49,
      height: 43,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _dark ? AppColors.darkBackground : AppColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: flagUrl.isEmpty
            ? _flagPlaceholder()
            : Image.network(
                flagUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _flagPlaceholder(),
              ),
      ),
    );
  }

  Widget _flagPlaceholder() {
    return const Center(
      child: Icon(Icons.flag_outlined, size: 22, color: AppColors.primaryColor),
    );
  }

  // Intentionally unchanged: the country selection contract and next page.
  void _selectCountry(Country selectedCountry) {
    final enableOperatorLookup = selectedCountry.enableOperatorLookup;

    box.write('country_id', selectedCountry.id);
    box.write('countryName', selectedCountry.countryName ?? '');
    box.write('maxlength', selectedCountry.phoneNumberLength ?? '');
    box.write('enable_operator_lookup', enableOperatorLookup);
    box.write('validity_type', '');
    box.write('company_id', '');
    box.write('search_tag', '');

    serviceController.reserveDigit.clear();
    bundleController.resetBundles();

    mypagecontroller.changePage(
      RechargeScreen(enableOperatorLookup: enableOperatorLookup),
      isMainPage: false,
    );
  }
}
