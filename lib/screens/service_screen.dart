import 'package:afrapay/controllers/service_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'social_bundles.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  final ServiceController serviceController = Get.find<ServiceController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final GetStorage box = GetStorage();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _textColor => _isDark ? AppColors.darkText : AppColors.lightText;

  Color get _mutedColor =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _borderColor =>
      _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _accentColor =>
      _isDark ? AppColors.primaryLight : AppColors.primaryColor;

  Color get _logoBackground =>
      _isDark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();
    serviceController.fetchservices();
  }

  Future<void> _refreshServices() async {
    // Preserve the existing service API and refresh behavior.
    serviceController.fetchservices();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    final systemStyle = SystemUiOverlayStyle(
      statusBarColor: _background,
      statusBarIconBrightness: _isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: _isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemStyle,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: _background,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 17),
              Expanded(child: _buildServiceGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 0),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              languagesController.tr('SERVICES'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _textColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _headerButton(
            icon: Icons.menu_rounded,
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: _borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: _accentColor, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceGrid() {
    return Obx(() {
      if (serviceController.isLoading.value) {
        return Center(child: CircularProgressIndicator(color: _accentColor));
      }

      final services =
          serviceController.allserviceslist.value.data?.services ?? [];

      if (services.isEmpty) {
        return RefreshIndicator(
          color: _accentColor,
          onRefresh: _refreshServices,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 70, 16, 24),
            children: [
              Column(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: _logoBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.grid_view_rounded,
                      color: _accentColor,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    languagesController.tr('NO_DATA_FOUND'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final int columnCount = constraints.maxWidth >= 650
              ? 5
              : constraints.maxWidth >= 480
              ? 4
              : constraints.maxWidth >= 300
              ? 3
              : 2;

          return RefreshIndicator(
            color: _accentColor,
            onRefresh: _refreshServices,
            child: GridView.builder(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 125,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                return _buildServiceCard(services[index]);
              },
            ),
          );
        },
      );
    });
  }

  Widget _buildServiceCard(dynamic data) {
    final String companyName = data.company?.companyName?.toString() ?? '';
    final String logo = data.company?.companyLogo?.toString() ?? '';

    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: _borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Keep the original company selection and destination unchanged.
          box.write('company_id', data.companyId);
          mypagecontroller.changePage(const SocialBundles(), isMainPage: false);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 10, 7, 9),
          child: Column(
            children: [
              Container(
                height: 72,
                width: 72,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: _logoBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: logo.trim().isEmpty || logo == 'null'
                    ? Icon(
                        Icons.business_outlined,
                        color: _accentColor,
                        size: 28,
                      )
                    : CachedNetworkImage(
                        imageUrl: logo,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Center(
                          child: SizedBox(
                            height: 17,
                            width: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: _accentColor,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Icon(
                          Icons.business_outlined,
                          color: _accentColor,
                          size: 27,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: Text(
                    companyName,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
