import 'package:afrapay/services/dashboard_service.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../global_controller/languages_controller.dart';
import '../global_controller/page_controller.dart';
import 'receipts_screen.dart';

class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  final Mypagecontroller mypagecontroller = Get.put(Mypagecontroller());

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  static const List<String> _tabKeys = [
    'HOME',
    'TRANSACTIONS',
    'ORDERS',
    'NETWORK',
  ];

  static const List<IconData> _activeIcons = [
    Icons.home_rounded,
    Icons.swap_horiz_rounded,
    Icons.shopping_bag_rounded,
    Icons.hub_rounded,
  ];

  static const List<IconData> _inactiveIcons = [
    Icons.home_outlined,
    Icons.swap_horiz_rounded,
    Icons.shopping_bag_outlined,
    Icons.hub_outlined,
  ];

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  @override
  void initState() {
    super.initState();

    // Keep the existing page controller's selected-tab callback.
    mypagecontroller.setUpdateIndexCallback((index) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = _isDark;
    final Color background = _background;
    // The navigation dock is intended for normal browsing, not typing.
    // Hide it while any nested screen (e.g. Add User) has a keyboard open.
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;

          if (mypagecontroller.pageStack.length > 1) {
            mypagecontroller.goBack();
          } else {
            SystemNavigator.pop();
          }
        },
        child: Obx(() {
          // Rebuild navigation titles when language changes.
          languagesController.selectedlan.value;

          final int activeTab = mypagecontroller.lastSelectedIndex;
          final Widget activePage = mypagecontroller.pageStack.last;

          return Scaffold(
            backgroundColor: background,
            resizeToAvoidBottomInset: false,
            extendBody: false,
            body: activePage,

            // No FloatingActionButton: receipt is inside the nav row.
            // Avoid the ~100px dock occupying the area above the keyboard.
            bottomNavigationBar: keyboardOpen
                ? null
                : _buildBottomNavigation(activeTab),
          );
        }),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION: HOME / TRANSACTIONS / + / ORDERS / NETWORK
  // ============================================================
  Widget _buildBottomNavigation(int activeTab) {
    final Color background = _background;
    final Color surface = _surface;
    final Color border = _border;
    final bool isDark = _isDark;

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        color: background,
        padding: EdgeInsets.fromLTRB(12, 7, 12, bottomInset + 9),
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.18 : 0.055),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(child: _buildNavItem(0, activeTab)),
              Expanded(child: _buildNavItem(1, activeTab)),

              // The middle button is part of this very same Row.
              // It never floats above or outside the navigation bar.
              SizedBox(width: 60, child: _buildCenterReceiptItem()),

              Expanded(child: _buildNavItem(2, activeTab)),
              Expanded(child: _buildNavItem(3, activeTab)),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // THE FOUR NORMAL TABS
  // ============================================================
  Widget _buildNavItem(int index, int activeTab) {
    final bool selected = activeTab == index;
    final bool isDark = _isDark;

    final Color activeBackground = isDark
        ? AppColors.primaryColor.withOpacity(0.20)
        : AppColors.primarySoft;

    final Color activeForeground = isDark
        ? AppColors.primaryLight
        : AppColors.primaryColor;

    final Color foreground = selected ? activeForeground : _muted;
    final String title = languagesController.tr(_tabKeys[index]);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? activeBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => mypagecontroller.goToMainPageByIndex(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? _activeIcons[index] : _inactiveIcons[index],
                    size: selected ? 23 : 22,
                    color: foreground,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 14,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        title,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: foreground,
                          fontSize: selected ? 10.5 : 10,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECEIPT (+) AS THE MIDDLE NAVIGATION ITEM
  // ============================================================
  Widget _buildCenterReceiptItem() {
    return Semantics(
      button: true,
      label: 'Receipts',
      child: Tooltip(
        message: 'Receipts',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openReceipts,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 43,
                  width: 43,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryColor, AppColors.primaryLight],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.22),
                        blurRadius: 9,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ORIGINAL RECEIPTS ACTION / DEACTIVATED ACCOUNT CHECK
  // ============================================================
  void _openReceipts() {
    if (dashboardController.deactiveStatus.value.trim().toLowerCase() ==
        'deactivated') {
      Get.snackbar(
        dashboardController.deactiveStatus.toString(),
        dashboardController.deactivateMessage.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.errorColor,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 1),
        icon: const Icon(Icons.block_rounded, color: Colors.white),
      );
      return;
    }

    mypagecontroller.changePage(const ReceiptsScreen(), isMainPage: false);
  }
}
