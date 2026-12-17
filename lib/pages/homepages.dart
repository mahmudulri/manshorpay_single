import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:afrapay/controllers/categories_controller.dart';
import 'package:afrapay/controllers/company_controller.dart';
import 'package:afrapay/controllers/conversation_controller.dart';
import 'package:afrapay/controllers/country_list_controller.dart';
import 'package:afrapay/controllers/custom_recharge_controller.dart';
import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/drawer_controller.dart';
import 'package:afrapay/controllers/notifications_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/models/country_list_model.dart';
import 'package:afrapay/pages/notification_details_page.dart';
import 'package:afrapay/screens/all_notifications_page.dart';
import 'package:afrapay/screens/commission_transfer_screen.dart';
import 'package:afrapay/screens/country_selection.dart';
import 'package:afrapay/screens/credit_transfer.dart';
import 'package:afrapay/screens/financial_screen.dart';
import 'package:afrapay/screens/hawala_list_screen.dart';
import 'package:afrapay/screens/hawala_rates_screen.dart';
import 'package:afrapay/screens/loan_screen.dart';
import 'package:afrapay/screens/receipts_screen.dart';
import 'package:afrapay/screens/service_screen.dart';
import 'package:afrapay/screens/withdraw_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/accounting_pin_pad.dart';
import 'package:afrapay/widgets/contact_dialogbox.dart';
import 'package:afrapay/widgets/logoutbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';

import '../widgets/drawer.dart';

/// ManshorPay Home — modern blue wallet design with persistent light/dark mode.
/// Preserves the existing dashboard APIs, service routing and notification flows.
class Homepages extends StatefulWidget {
  const Homepages({super.key});

  @override
  State<Homepages> createState() => _HomepagesState();
}

class _HomepagesState extends State<Homepages> {
  final DashboardController dashboardController = Get.put(
    DashboardController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final MyDrawerController drawerController = Get.put(MyDrawerController());
  final NotificationController notificationController = Get.put(
    NotificationController(),
  );
  final CountryListController countryListController = Get.put(
    CountryListController(),
  );
  final CategorisListController categorisListController =
      Get.find<CategorisListController>();
  final CompanyController companyController = Get.find<CompanyController>();
  final ConversationController conversationController = Get.put(
    ConversationController(),
  );
  final CustomRechargeController customRechargeController = Get.put(
    CustomRechargeController(),
  );
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();

  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final NumberFormat _balanceFormatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: 2,
  );

  bool _rechargePressed = false;

  static const List<Color> _serviceTints = [
    Color(0xFFE8F0FF),
    Color(0xFFFFEAF0),
    Color(0xFFF0ECFF),
    Color(0xFFE4F7EE),
    Color(0xFFE8F5FF),
    Color(0xFFFFF2DE),
  ];

  static const List<String> _fallbackServiceIcons = [
    'assets/icons/sim.png',
    'assets/icons/social-bundles.png',
    'assets/icons/dataplan.png',
    'assets/icons/credit-transfer.png',
    'assets/icons/callsmsplan.png',
  ];

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _subtle =>
      _dark ? AppColors.darkBackground : AppColors.primaryExtraLight;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
    notificationController.fetchData();
    companyController.fetchCompany();
    countryListController.fetchCountryData();
    dashboardController.fetchDashboardData();
    categorisListController.fetchcategories();
  }

  Future<void> _checkForUpdate() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await _update();
      }
    } catch (error) {
      debugPrint('Update check error: $error');
    }
  }

  Future<void> _update() async {
    try {
      await InAppUpdate.startFlexibleUpdate();
      await InAppUpdate.completeFlexibleUpdate();
    } catch (error) {
      debugPrint('Update error: $error');
    }
  }

  String get _formattedDate => DateFormat('dd MMM yyyy').format(DateTime.now());

  String get _formattedBalance {
    final raw = dashboardController.userBalanceController.balance.toString();
    final value = double.tryParse(raw.replaceAll(',', '')) ?? 0.0;
    return _balanceFormatter.format(value);
  }

  String get _currencyCode => box.read('currency_code')?.toString() ?? '';

  Future<void> _refreshHome() async {
    // Preserve the existing controllers and refresh workflow.
    dashboardController.fetchDashboardData();
    notificationController.fetchData();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild on theme and language changes, even when staying on this tab.
    return Obx(() {
      themeController.isDarkMode.value;
      languagesController.selectedlan.value;
      final background = _background;
      final dark = _dark;
      final overlay = SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      );

      if (dashboardController.isLoading.value) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: Scaffold(
            backgroundColor: background,
            body: const SafeArea(
              bottom: false,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            ),
          ),
        );
      }

      if (dashboardController.deactiveStatus.value.trim().toLowerCase() ==
          'deactivated') {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: _buildDeactivatedScreen(context),
        );
      }

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: Scaffold(
          key: _scaffoldKey,
          drawer: DrawerWidget(),
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: _refreshHome,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar()),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(child: _buildBalanceCard()),
                  const SliverToBoxAdapter(child: SizedBox(height: 15)),
                  SliverToBoxAdapter(child: _buildRechargeAction()),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(child: _buildTransactionActionsBlock()),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(child: _buildServicesBlock()),
                  const SliverToBoxAdapter(child: SizedBox(height: 38)),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  // --------------------------------------------------------------
  // HEADER — user, notifications, theme toggle, drawer
  // --------------------------------------------------------------
  Widget _buildTopBar() {
    final width = MediaQuery.of(context).size.width;
    final compact = width < 370;
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 14 : 18, 15, compact ? 14 : 18, 0),
      child: Row(
        children: [
          Material(
            color: _surface,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: Container(
                width: compact ? 43 : 48,
                height: compact ? 43 : 48,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryColor.withOpacity(0.30),
                    width: 1.6,
                  ),
                ),
                child: ClipOval(child: _buildProfilePhoto()),
              ),
            ),
          ),
          SizedBox(width: compact ? 8 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() {
                  final name =
                      dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.userInfo
                          ?.resellerName
                          ?.toString() ??
                      '';
                  return Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _text,
                      fontSize: compact ? 13 : 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  );
                }),
                const SizedBox(height: 4),
                Obx(() {
                  final group =
                      dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.resellerGroup
                          ?.toString() ??
                      '';
                  if (group.trim().isEmpty || group == 'null') {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    group,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _accent,
                      fontSize: compact ? 10 : 11,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Obx(() {
            final unread = notificationController.unreadlength.value;
            return _headerButton(
              tooltip: _tr('NOTIFICATIONS'),
              onTap: () => showNotificationPopup(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: _accent,
                    size: 23,
                  ),
                  if (unread > 0)
                    Positioned(
                      top: -6,
                      right: -8,
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 16,
                          minWidth: 16,
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: AppColors.errorColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _surface, width: 1.2),
                        ),
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(width: 7),
          _headerButton(
            tooltip: themeController.isDarkMode.value
                ? 'Light Mode'
                : 'Dark Mode',
            onTap: themeController.toggleTheme,
            child: Icon(
              themeController.isDarkMode.value
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              color: _accent,
              size: 21,
            ),
          ),
          const SizedBox(width: 7),
          _headerButton(
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Icon(Icons.menu_rounded, color: _accent, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePhoto() {
    final url = dashboardController
        .alldashboardData
        .value
        .data
        ?.userInfo
        ?.profileImageUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.person_rounded, color: AppColors.primaryColor),
      );
    }
    return Container(
      color: _surface,
      child: const Icon(Icons.person_rounded, color: AppColors.primaryColor),
    );
  }

  Widget _headerButton({
    required String tooltip,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 43,
            width: 43,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------
  // SIGNATURE WALLET CARD — layered card / unique blue geometry
  // --------------------------------------------------------------
  Widget _buildBalanceCard() {
    const navy = Color(0xFF0E2B65);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Physical-card depth visible behind the wallet surface.
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(0, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _dark
                      ? const Color(0xFF223E77)
                      : const Color(0xFFABC5F8),
                  borderRadius: BorderRadius.circular(27),
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(27),
              onTap: () => mypagecontroller.changePage(
                FinancialScreen(),
                isMainPage: false,
              ),
              child: Ink(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(27),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [navy, AppColors.primaryColor, Color(0xFF397FE9)],
                    stops: [0.0, 0.59, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(
                        _dark ? 0.20 : 0.22,
                      ),
                      blurRadius: 23,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(27),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -83,
                        right: -62,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              width: 34,
                              color: Colors.white.withOpacity(0.085),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -97,
                        right: 6,
                        child: Transform.rotate(
                          angle: -0.42,
                          child: Container(
                            width: 160,
                            height: 180,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(35),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.08),
                                width: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 15, 18, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 34,
                                  width: 34,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.18),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet_outlined,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    _tr('BALANCE'),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.88),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _formattedBalance,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize:
                                    MediaQuery.of(context).size.width < 355
                                    ? 25
                                    : 29,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _currencyCode,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.calendar_month_outlined,
                                  color: Colors.white.withOpacity(0.65),
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    _formattedDate,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.72),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 1,
                              color: Colors.white.withOpacity(0.19),
                            ),
                            const SizedBox(height: 9),
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF6CF3C4),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _tr('FINANCIAL_REPORT'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------
  // AFGHANISTAN RECHARGE — raised 3-D slab with pressed interaction
  // --------------------------------------------------------------
  Widget _buildRechargeAction() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Semantics(
        button: true,
        label: _tr('AFGHANISTAN_RECHARGE'),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _rechargePressed = true),
          onTapCancel: () => setState(() => _rechargePressed = false),
          onTapUp: (_) => setState(() => _rechargePressed = false),
          onTap: _openAfghanistanRecharge,
          child: SizedBox(
            height: 72,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 7,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _dark
                          ? const Color(0xFF133D88)
                          : const Color(0xFF9DBDEA),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 125),
                  curve: Curves.easeOut,
                  left: 0,
                  right: 0,
                  top: _rechargePressed ? 6 : 0,
                  bottom: _rechargePressed ? 0 : 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _dark
                            ? AppColors.primaryColor.withOpacity(0.45)
                            : const Color(0xFFC4D8FA),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(
                            _dark ? 0.17 : 0.12,
                          ),
                          blurRadius: 16,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryColor,
                                AppColors.primaryLight,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryColor.withOpacity(0.30),
                                blurRadius: 11,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            size: 24,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _tr('AFGHANISTAN_RECHARGE'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _text,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              height: 1.22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: _dark
                                ? AppColors.primaryColor.withOpacity(0.25)
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: _accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------
  // FINANCIAL SHORTCUTS — fully redesigned flat action tiles
  // --------------------------------------------------------------
  Widget _buildTransactionActionsBlock() {
    final actions = <_HomeAction>[
      _HomeAction(
        title: _tr('MY_ACCOUNTING'),
        icon: Icons.account_balance_rounded,
        color: const Color(0xFF4E76D5),
        onTap: () => AccountingPinPad.show(context),
      ),
      _HomeAction(
        title: _tr('PAYMENT_RECEIPT_REQUEST'),
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFF13A67C),
        onTap: () => _openProtectedPage(ReceiptsScreen()),
      ),
      _HomeAction(
        title: _tr('REQUES_LOAN_BALANCE'),
        icon: Icons.real_estate_agent_outlined,
        color: const Color(0xFF6684E9),
        onTap: () => _openProtectedPage(RequestLoanScreen()),
      ),
      _HomeAction(
        title: _tr('HAWALA'),
        icon: Icons.currency_exchange_rounded,
        color: const Color(0xFFF0A533),
        onTap: () => _openProtectedPage(HawalaListScreen()),
      ),
      _HomeAction(
        title: _tr('HAWALA_RATES'),
        icon: Icons.query_stats_rounded,
        color: const Color(0xFF8165D6),
        onTap: () => _openProtectedPage(HawalaCurrencyScreen()),
      ),
      _HomeAction(
        title: _tr('ACTIVE_CARD'),
        icon: Icons.credit_card_rounded,
        color: const Color(0xFFE16B82),
        onTap:
            () {}, // Keep original placeholder: no destination was configured.
      ),
      _HomeAction(
        title: _tr('TRANSFER_COMISSION_TO_BALANCE'),
        icon: Icons.swap_horizontal_circle_outlined,
        color: const Color(0xFF9362D7),
        onTap: () => _openProtectedPage(CommissionTransferScreen()),
      ),
      _HomeAction(
        title: _tr('WITHDRAW'),
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFF1F5DC1),
        onTap: () => _openProtectedPage(WithdrawScreen()),
      ),
    ];

    return _sectionFrame(
      title: _tr('TRANSACTIONS'),
      icon: Icons.grid_view_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 325 ? 3 : 4;
          return GridView.builder(
            itemCount: actions.length,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 9,
              mainAxisSpacing: 10,
              mainAxisExtent: 108,
            ),
            itemBuilder: (_, index) => _buildHomeActionItem(actions[index]),
          );
        },
      ),
    );
  }

  Widget _buildHomeActionItem(_HomeAction action) {
    final tint = _dark
        ? action.color.withOpacity(0.15)
        : action.color.withOpacity(0.09);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            color: _subtle,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _border.withOpacity(0.65)),
          ),
          padding: const EdgeInsets.fromLTRB(3, 11, 3, 5),
          child: Column(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: action.color, size: 24),
              ),
              const SizedBox(height: 7),
              Expanded(
                child: Center(
                  child: Text(
                    action.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _text,
                      fontSize: 10.1,
                      fontWeight: FontWeight.w600,
                      height: 1.18,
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

  // --------------------------------------------------------------
  // DYNAMIC SERVICES — still driven by the existing categories API
  // --------------------------------------------------------------
  Widget _buildServicesBlock() {
    return _sectionFrame(
      title: _tr('SERVICES'),
      icon: Icons.widgets_rounded,
      child: Obx(() {
        if (categorisListController.isLoading.value) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            ),
          );
        }
        final categories =
            categorisListController
                .allcategorieslist
                .value
                .data
                ?.servicecategories ??
            [];
        if (categories.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(_tr('SERVICES'), style: TextStyle(color: _muted)),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 325 ? 3 : 4;
            return GridView.builder(
              itemCount: categories.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 9,
                mainAxisSpacing: 10,
                mainAxisExtent: 108,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final url = category.categoryImageUrl?.toString() ?? '';
                final path =
                    _fallbackServiceIcons[index % _fallbackServiceIcons.length];
                final tint = _serviceTints[index % _serviceTints.length];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openService(category),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(3, 10, 3, 5),
                      decoration: BoxDecoration(
                        color: _subtle,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _border.withOpacity(0.65)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 45,
                            height: 45,
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: _dark ? AppColors.darkBorder : tint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: url.trim().isEmpty || url == 'null'
                                ? _fallbackServiceImage(path)
                                : Image.network(
                                    url,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) =>
                                        _fallbackServiceImage(path),
                                  ),
                          ),
                          const SizedBox(height: 7),
                          Expanded(
                            child: Center(
                              child: Text(
                                category.categoryName?.toString() ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 10.1,
                                  fontWeight: FontWeight.w600,
                                  height: 1.18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }

  Widget _fallbackServiceImage(String path) {
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.apps_rounded, color: AppColors.primaryColor),
    );
  }

  Widget _sectionFrame({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 16, 13, 15),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_dark ? 0.08 : 0.025),
              blurRadius: 21,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 14),
              child: Row(
                children: [
                  Container(
                    height: 31,
                    width: 31,
                    decoration: BoxDecoration(
                      color: _dark
                          ? AppColors.primaryColor.withOpacity(0.23)
                          : AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: _accent, size: 18),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  // Existing business/navigation logic preserved verbatim.
  void _openAfghanistanRecharge() {
    Country? afghanistan;

    if (countryListController.finalCountryList.isNotEmpty) {
      try {
        afghanistan = countryListController.finalCountryList.firstWhere(
          (country) =>
              country.countryName?.trim().toLowerCase() == "afghanistan",
        );
      } catch (_) {
        afghanistan = null;
      }

      if (afghanistan != null) {
        box.write("country_id", afghanistan.id);

        box.write("countryName", afghanistan.countryName ?? "Afghanistan");

        box.write("maxlength", afghanistan.phoneNumberLength ?? "10");

        box.write("enable_operator_lookup", afghanistan.enableOperatorLookup);

        box.write("validity_type", "");
        box.write("company_id", "");
        box.write("search_tag", "");
      }
    }

    mypagecontroller.changePage(CreditTransfer(), isMainPage: false);
  }

  void _openProtectedPage(Widget page) {
    if (dashboardController.deactiveStatus.value.trim().toLowerCase() ==
        "deactivated") {
      Get.snackbar(
        dashboardController.deactiveStatus.toString(),
        dashboardController.deactivateMessage.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 1),
        icon: const Icon(Icons.block_rounded, color: Colors.white),
      );

      return;
    }

    mypagecontroller.changePage(page, isMainPage: false);
  }

  void _openService(dynamic data) {
    box.write("service_category_id", data.id);

    if (data.type.toString() == "nonsocial") {
      mypagecontroller.changePage(InternetPack(), isMainPage: false);

      return;
    }

    box.write("validity_type", "");
    box.write("search_tag", "");
    box.write("service_category_id", data.id);
    box.write("country_id", "");
    box.write("company_id", "");

    mypagecontroller.changePage(ServiceScreen(), isMainPage: false);
  }

  // --------------------------------------------------------------
  // DEACTIVATED ACCOUNT — same actions, theme-aware presentation
  // --------------------------------------------------------------
  Widget _buildDeactivatedScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 82,
                      width: 82,
                      decoration: BoxDecoration(
                        color: AppColors.errorColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.block_rounded,
                        color: AppColors.errorColor,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      dashboardController.deactiveStatus.toString(),
                      style: TextStyle(
                        color: _text,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      dashboardController.deactivateMessage.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            contentPadding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            content: ContactDialogBox(),
                          ),
                        ),
                        icon: const Icon(Icons.support_agent_rounded),
                        label: Text(_tr('CONTACTUS')),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    TextButton.icon(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          contentPadding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          content: LogoutDialogBox(),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(_tr('LOGOUT')),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.errorColor,
                      ),
                    ),
                    const SizedBox(height: 9),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: dashboardController.fetchDashboardData,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------
  // NOTIFICATION PANEL — theme-aware, same details/view-all flows
  // --------------------------------------------------------------
  void showNotificationPopup(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
        final text = isDark ? AppColors.darkText : AppColors.lightText;
        final muted = isDark
            ? AppColors.darkSecondaryText
            : AppColors.lightSecondaryText;
        final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
        final tint = isDark
            ? AppColors.darkBackground
            : AppColors.primaryExtraLight;

        return Dialog(
          alignment: Alignment.topRight,
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.fromLTRB(17, 70, 17, 24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 430, maxHeight: 510),
            decoration: BoxDecoration(
              color: surface,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(23),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.35 : 0.12),
                  blurRadius: 26,
                  offset: const Offset(0, 11),
                ),
              ],
            ),
            child: Obx(() {
              final loading = notificationController.isLoading.value;
              final notifications =
                  notificationController
                      .allnotificationlist
                      .value
                      .data
                      ?.notifications ??
                  [];
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                    child: Row(
                      children: [
                        Container(
                          height: 39,
                          width: 39,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.primaryColor,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            _tr('NOTIFICATIONS'),
                            style: TextStyle(
                              color: text,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: Icon(Icons.close_rounded, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: border),
                  if (loading)
                    const SizedBox(
                      height: 235,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      ),
                    )
                  else if (notifications.isEmpty)
                    SizedBox(
                      height: 230,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: tint,
                              borderRadius: BorderRadius.circular(21),
                            ),
                            child: Icon(
                              Icons.notifications_off_outlined,
                              color: muted,
                              size: 31,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            _tr('NO_NOTIFICATIONS'),
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: math.min(notifications.length, 10),
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, indent: 70, color: border),
                        itemBuilder: (_, index) {
                          final notification = notifications[index];
                          final unread = notification.isRead == false;
                          return Material(
                            color: unread ? tint : surface,
                            child: InkWell(
                              onTap: () async {
                                Navigator.of(dialogContext).pop();
                                await Get.to(
                                  () => NotificationDetailsPage(
                                    notification: notification,
                                  ),
                                );
                                await notificationController.fetchData();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: unread
                                      ? const Border(
                                          left: BorderSide(
                                            color: AppColors.primaryColor,
                                            width: 3,
                                          ),
                                        )
                                      : null,
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  15,
                                  13,
                                  13,
                                  13,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor
                                                .withOpacity(0.10),
                                            borderRadius: BorderRadius.circular(
                                              13,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.notifications_outlined,
                                            color: AppColors.primaryColor,
                                            size: 21,
                                          ),
                                        ),
                                        if (unread)
                                          Positioned(
                                            top: -2,
                                            right: -2,
                                            child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: AppColors.errorColor,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: surface,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            notification.title ?? '',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: text,
                                              fontSize: 13.5,
                                              fontWeight: unread
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            notification.message ?? '',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: muted,
                                              fontSize: 12,
                                              height: 1.35,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            notification.createdAt == null
                                                ? ''
                                                : DateFormat(
                                                    'dd MMM yyyy, hh:mm a',
                                                  ).format(
                                                    notification.createdAt!
                                                        .toLocal(),
                                                  ),
                                            style: TextStyle(
                                              color: muted,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  Divider(height: 1, color: border),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      height: 46,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(dialogContext).pop();
                          await Get.to(() => const AllNotificationsPage());
                          await notificationController.fetchData();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Text(
                          _tr('VIEW_ALL'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }
}

class _HomeAction {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HomeAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
