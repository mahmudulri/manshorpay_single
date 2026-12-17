import 'dart:math' as math;

import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/screens/change_password_screen.dart';
import 'package:afrapay/screens/change_pin.dart';
import 'package:afrapay/screens/commission_group_screen.dart';
import 'package:afrapay/screens/helpscreen.dart';
import 'package:afrapay/screens/profile_screen.dart';
import 'package:afrapay/screens/selling_price_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_social_links_sheet.dart';
import 'support_contacts_sheet.dart';
import 'language_number_dialog.dart';
import 'logoutbox.dart';

/// Compact, theme-aware ManshorPay navigation drawer.
/// All original destinations, dialogs and controller flows are preserved.
class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  String _version = '';

  bool get _isDark => themeController.isDarkMode.value;
  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _foreground => _isDark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (error) {
      debugPrint('Unable to read app version: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isRtl = box.read('direction')?.toString().toLowerCase() == 'rtl';
    final drawerWidth = math.min(318.0, mediaQuery.size.width * 0.87);
    final radius = isRtl
        ? const BorderRadius.only(
            topLeft: Radius.circular(26),
            bottomLeft: Radius.circular(26),
          )
        : const BorderRadius.only(
            topRight: Radius.circular(26),
            bottomRight: Radius.circular(26),
          );

    return Obx(() {
      // Rebuild both colors and menu labels after a theme/language change.
      themeController.isDarkMode.value;
      languagesController.selectedlan.value;

      final deactivated =
          dashboardController.deactiveStatus.value.trim().toLowerCase() ==
          'deactivated';

      return SizedBox(
        height: mediaQuery.size.height,
        width: drawerWidth,
        child: Material(
          color: _background,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: deactivated
              ? _buildDeactivatedState()
              : Column(
                  children: [
                    _buildHeader(mediaQuery.padding.top),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(11, 11, 11, 8),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _menu(
                            keyName: 'PROFILE',
                            image: 'assets/icons/drawerprofile.png',
                            icon: Icons.person_outline_rounded,
                            onTap: () => _openPage(ProfileScreen()),
                          ),
                          _menu(
                            keyName: 'SET_SALE_PRICE',
                            image: 'assets/icons/faq.png',
                            icon: Icons.sell_outlined,
                            onTap: () => _openPage(SellingPriceScreen()),
                          ),
                          _menu(
                            keyName: 'COMMISSION_GROUP',
                            image: 'assets/icons/discount.png',
                            icon: Icons.percent_rounded,
                            onTap: () => _openPage(CommissionGroupScreen()),
                          ),

                          _menu(
                            keyName: 'CHANGE_PIN',
                            image: 'assets/icons/key.png',
                            icon: Icons.pin_outlined,
                            onTap: () => _openPage(ChangePinScreen()),
                          ),
                          _menu(
                            keyName: 'CHANGE_PASSWORD',
                            image: 'assets/icons/padlock.png',
                            icon: Icons.lock_reset_rounded,
                            onTap: () => _openPage(ChangePasswordScreen()),
                          ),

                          _menu(
                            keyName: 'HELP',
                            image: 'assets/icons/drawerguide.png',
                            icon: Icons.help_outline_rounded,
                            onTap: () => _openPage(Helpscreen()),
                          ),
                          _menu(
                            keyName: 'CONTACT_SUPPORT',
                            image: 'assets/icons/whatsapp.png',
                            icon: Icons.support_agent_rounded,
                            onTap: _showSupportSheet,
                          ),
                          _menu(
                            keyName: 'SOCIAL_MEDIA',
                            image: 'assets/icons/global.png',
                            icon: Icons.public_rounded,
                            onTap: _showSocialSheet,
                          ),
                          _menu(
                            keyName: 'LANGUAGES',
                            image: 'assets/icons/global.png',
                            icon: Icons.language_rounded,
                            onTap: _showLanguageDialog,
                          ),
                          _groupDivider(),
                          _menu(
                            keyName: 'LOGOUT',
                            image: 'assets/icons/logout.png',
                            icon: Icons.logout_rounded,
                            danger: true,
                            onTap: _showLogoutDialog,
                          ),
                        ],
                      ),
                    ),
                    _buildFooter(mediaQuery.padding.bottom),
                  ],
                ),
        ),
      );
    });
  }

  /// Compact logo-only header — no profile picture, username, or profile row.
  Widget _buildHeader(double topInset) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topInset + 11, 16, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            AppColors.primaryColor,
            AppColors.primaryLight,
          ],
          stops: [0.0, 0.58, 1.0],
        ),
      ),
      child: SizedBox(
        height: 76,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -37,
              bottom: -65,
              child: Container(
                width: 126,
                height: 126,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.11),
                    width: 20,
                  ),
                ),
              ),
            ),
            Positioned(
              left: -38,
              top: -62,
              child: Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.055),
                ),
              ),
            ),
            Center(
              child: Container(
                height: 65,
                width: 65,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.72),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 17,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/icons/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AppColors.primaryColor,
                    size: 35,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 5,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _headerIcon(
                    tooltip: _isDark ? 'Light Mode' : 'Dark Mode',
                    icon: _isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    onTap: () => themeController.toggleTheme(),
                  ),
                  const SizedBox(width: 7),
                  _headerIcon(
                    tooltip: 'Close',
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerIcon({
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: SizedBox(
            height: 34,
            width: 34,
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }

  Widget _menu({
    required String keyName,
    required String image,
    required IconData icon,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: DrawerMenu(
        menuName: languagesController.tr(keyName),
        imageLink: image,
        iconData: icon,
        isDanger: danger,
        onPressed: onTap,
      ),
    );
  }

  Widget _groupDivider() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
    child: Divider(color: _border, height: 1, thickness: 1),
  );

  Widget _buildFooter(double bottomInset) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        11,
        16,
        math.max(13.0, bottomInset + 5.0),
      ),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_outlined, color: _muted, size: 14),
          const SizedBox(width: 6),
          Text(
            '${languagesController.tr('VERSION')} ${_version.isEmpty ? '...' : _version}',
            style: TextStyle(
              color: _muted,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  void _openPage(Widget page) {
    // Keep the original Mypagecontroller navigation flow.
    mypagecontroller.changePage(page, isMainPage: false);
    Navigator.of(context).pop();
  }

  void _showSupportSheet() {
    final navigator = Navigator.of(context);
    navigator.pop(); // Close the drawer before opening the sheet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) return;
      SupportContactsSheet.show(navigator.context);
    });
  }

  void _showSocialSheet() {
    final navigator = Navigator.of(context);
    navigator.pop(); // Close the drawer before opening the sheet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) return;
      AppSocialLinksSheet.show(navigator.context);
    });
  }

  void _showLanguageDialog() {
    showDialog<void>(
      context: context,
      builder: (_) =>
          LanguageNumberDialog(languagesController: languagesController),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(dialogContext).colorScheme.surface,
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: LogoutDialogBox(),
      ),
    );
  }

  Widget _buildDeactivatedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: AppColors.errorColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.block_rounded,
                color: AppColors.errorColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 15),
            NText(
              text: dashboardController.deactivateMessage.value.toString(),
              color: _foreground,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
              height: 1.4,
            ),
          ],
        ),
      ),
    );
  }
}

/// Public widget API stays compatible with existing DrawerMenu usages.
class DrawerMenu extends StatelessWidget {
  const DrawerMenu({
    super.key,
    required this.menuName,
    required this.imageLink,
    required this.onPressed,
    this.iconData,
    this.isDanger = false,
  });

  final String menuName;
  final String imageLink;
  final VoidCallback onPressed;
  final IconData? iconData;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final foreground = isDark ? AppColors.darkText : AppColors.lightText;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final iconColor = isDanger
        ? AppColors.errorColor
        : (isDark ? AppColors.primaryLight : AppColors.primaryColor);
    final backgroundColor = isDanger
        ? AppColors.errorColor.withOpacity(isDark ? 0.13 : 0.07)
        : (isDark ? AppColors.darkBackground : AppColors.primaryExtraLight);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onPressed,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: border.withOpacity(isDark ? 0.70 : 0.85)),
          ),
          child: Row(
            children: [
              Container(
                height: 32,
                width: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: iconData != null
                    ? Icon(iconData, color: iconColor, size: 19)
                    : Image.asset(
                        imageLink,
                        width: 19,
                        height: 19,
                        color: iconColor,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.circle_outlined,
                          color: iconColor,
                          size: 19,
                        ),
                      ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: NText(
                  text: menuName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isDanger ? AppColors.errorColor : foreground,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: isDanger
                    ? AppColors.errorColor.withOpacity(0.75)
                    : (isDark
                          ? AppColors.darkSecondaryText
                          : AppColors.lightSecondaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
