import 'package:afrapay/controllers/change_status_controller.dart';
import 'package:afrapay/controllers/commission_group_controller.dart';
import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/delete_sub_resellercontroller.dart';
import 'package:afrapay/controllers/drawer_controller.dart';
import 'package:afrapay/controllers/set_commission_group_controller.dart';
import 'package:afrapay/controllers/sub_reseller_controller.dart';
import 'package:afrapay/controllers/subreseller_details_controller.dart';
import 'package:afrapay/global_controller/font_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/screens/add_new_user.dart';
import 'package:afrapay/screens/change_balance.dart';
import 'package:afrapay/screens/set_password.dart';
import 'package:afrapay/screens/set_subreseller_pin.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../widgets/contact_dialogbox.dart';
import '../widgets/logoutbox.dart';

/// ManshorPay network screen.
/// Existing API, navigation and account management actions are preserved.
/// Collapsed cards stay compact; opening a reseller reveals their statistics.
class Network extends StatefulWidget {
  const Network({super.key});

  @override
  State<Network> createState() => _NetworkState();
}

class _NetworkState extends State<Network> {
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final SubresellerController subresellercontroller =
      Get.find<SubresellerController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final SubresellerDetailsController detailsController =
      Get.find<SubresellerDetailsController>();
  final CommissionGroupController commissionlistController =
      Get.find<CommissionGroupController>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final ThemeController themeController = Get.find<ThemeController>();

  final DeleteSubResellerController deleteSubResellerController = Get.put(
    DeleteSubResellerController(),
  );
  final ChangeStatusController changeStatusController = Get.put(
    ChangeStatusController(),
  );
  final SetCommissionGroupController commissionGroupController = Get.put(
    SetCommissionGroupController(),
  );
  final MyDrawerController drawerController = Get.put(MyDrawerController());

  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController phoneSearchController = TextEditingController();
  final TextEditingController nameSearchController = TextEditingController();

  // One expanded reseller at a time: prevents the shared details controller
  // from accidentally displaying another reseller's statistics.
  String? _expandedResellerId;

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _secondary =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _fieldColor =>
      _dark ? AppColors.darkBackground : AppColors.primaryExtraLight;
  Color get _softBlue =>
      _dark ? AppColors.primaryColor.withOpacity(0.17) : AppColors.primarySoft;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);

  @override
  void initState() {
    super.initState();
    subresellercontroller.fetchSubReseller();
    commissionlistController.fetchGrouplist();
  }

  @override
  void dispose() {
    phoneSearchController.dispose();
    nameSearchController.dispose();
    super.dispose();
  }

  Future<void> _refreshNetwork() async {
    subresellercontroller.fetchSubReseller();
    commissionlistController.fetchGrouplist();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rebuild when language or the persisted global theme changes.
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;

      final bool deactivated =
          dashboardController.deactiveStatus.value.trim().toLowerCase() ==
          'deactivated';
      final bool dark = _dark;

      final systemUi = SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      );

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemUi,
        child: deactivated
            ? _buildDeactivatedScreen()
            : Scaffold(
                key: _scaffoldKey,
                drawer: DrawerWidget(),
                backgroundColor: _background,
                resizeToAvoidBottomInset: true,
                body: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.of(context).size.width < 350 ? 12 : 16,
                      10,
                      MediaQuery.of(context).size.width < 350 ? 12 : 16,
                      0,
                    ),
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 15),
                        _buildControls(),
                        const SizedBox(height: 12),
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.primaryColor,
                            onRefresh: _refreshNetwork,
                            child: _buildNetworkList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      );
    });
  }

  // =============================================================
  // HEADER
  // =============================================================
  Widget _buildHeader() {
    return Row(
      children: [
        Obx(() {
          final profileImageUrl = dashboardController
              .alldashboardData
              .value
              .data
              ?.userInfo
              ?.profileImageUrl;
          final String url = profileImageUrl?.toString() ?? '';

          return Container(
            height: 42,
            width: 42,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primaryColor, AppColors.primaryLight],
              ),
            ),
            child: ClipOval(
              child: Container(
                color: _surface,
                child: url.isNotEmpty && url != 'null'
                    ? Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_rounded,
                          color: AppColors.primaryColor,
                          size: 23,
                        ),
                      )
                    : const Icon(
                        Icons.person_rounded,
                        color: AppColors.primaryColor,
                        size: 23,
                      ),
              ),
            ),
          );
        }),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            _tr('NETWORK'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _foreground,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        _headerButton(
          tooltip: themeController.isDarkMode.value
              ? 'Light Mode'
              : 'Dark Mode',
          icon: themeController.isDarkMode.value
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          onTap: () => themeController.toggleTheme(),
        ),
        const SizedBox(width: 8),
        _headerButton(
          tooltip: 'Menu',
          icon: Icons.menu_rounded,
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ],
    );
  }

  Widget _headerButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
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
            height: 42,
            width: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Icon(icon, color: _accent, size: 21),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // ADD USER + LIVE LOCAL SEARCH
  // =============================================================
  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_dark ? 0.07 : 0.025),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                mypagecontroller.changePage(AddNewUser(), isMainPage: false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
              label: Text(
                _tr('ADD_USER'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool wide = constraints.maxWidth >= 435;
              if (wide) {
                return Row(
                  children: [
                    Expanded(
                      child: _searchField(
                        controller: phoneSearchController,
                        hint: _tr('SEARCH_BY_PHOENUMBER'),
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _searchField(
                        controller: nameSearchController,
                        hint: _tr('SEARCH_BY_NAME'),
                        icon: Icons.person_search_outlined,
                        keyboardType: TextInputType.text,
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _searchField(
                    controller: phoneSearchController,
                    hint: _tr('SEARCH_BY_PHOENUMBER'),
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 8),
                  _searchField(
                    controller: nameSearchController,
                    hint: _tr('SEARCH_BY_NAME'),
                    icon: Icons.person_search_outlined,
                    keyboardType: TextInputType.text,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _searchField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    final String? persianFont = box.read('language').toString() == 'Fa'
        ? Get.find<FontController>().currentFont
        : null;

    return SizedBox(
      height: 43,
      child: TextField(
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: keyboardType,
        textInputAction: TextInputAction.search,
        cursorColor: AppColors.primaryColor,
        style: TextStyle(
          color: _foreground,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          fontFamily: persianFont,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: _fieldColor,
          hintText: hint,
          hintStyle: TextStyle(
            color: _secondary,
            fontSize: 11.5,
            fontFamily: persianFont,
          ),
          prefixIcon: Icon(icon, size: 18, color: _secondary),
          prefixIconConstraints: const BoxConstraints(minWidth: 39),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.close_rounded, color: _secondary, size: 17),
                  onPressed: () {
                    controller.clear();
                    setState(() {});
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primaryColor,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // RESELLER LIST
  // =============================================================
  Widget _buildNetworkList() {
    return Obx(() {
      final bool loading = subresellercontroller.isLoading.value;
      final allResellers =
          subresellercontroller.allsubresellerData.value.data?.resellers ?? [];

      final phoneQuery = phoneSearchController.text.trim().toLowerCase();
      final nameQuery = nameSearchController.text.trim().toLowerCase();

      final filtered = allResellers.where((data) {
        final String name = (data.contactName?.toString() ?? '').toLowerCase();
        final String phone = (data.phone?.toString() ?? '').toLowerCase();
        return (nameQuery.isEmpty || name.contains(nameQuery)) &&
            (phoneQuery.isEmpty || phone.contains(phoneQuery));
      }).toList();

      if (loading && allResellers.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 230,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            ),
          ],
        );
      }

      if (filtered.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Container(
              margin: const EdgeInsets.only(top: 3),
              padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  Container(
                    height: 58,
                    width: 58,
                    decoration: BoxDecoration(
                      color: _softBlue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      Icons.people_outline_rounded,
                      size: 29,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _tr('NO_DATA_FOUND'),
                    style: TextStyle(
                      color: _secondary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        );
      }

      return ListView.separated(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          2,
          0,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 9),
        itemBuilder: (context, index) => _buildResellerCard(filtered[index]),
      );
    });
  }

  Widget _buildResellerCard(dynamic data) {
    final String id = data.id?.toString() ?? '';
    final bool expanded = id == _expandedResellerId;
    final bool active = data.status.toString() == '1';
    final String name = data.contactName?.toString() ?? '';
    final String phone = data.phone?.toString() ?? '';
    final String profileUrl = data.profileImageUrl?.toString() ?? '';
    final Color stateColor = active
        ? AppColors.successColor
        : AppColors.errorColor;

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: expanded ? _accent.withOpacity(0.40) : _border,
          ),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _expandedResellerId = expanded ? null : id;
                });
                if (!expanded && id.isNotEmpty) {
                  detailsController.fetchSubResellerDetails(id);
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 11, 8, 11),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _softBlue,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: profileUrl.isNotEmpty && profileUrl != 'null'
                            ? Image.network(
                                profileUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _avatarInitial(name),
                              )
                            : _avatarInitial(name),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? '—' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: _foreground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  phone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _secondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: stateColor,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                active ? _tr('ACTIVE') : _tr('DEACTIVE'),
                                style: TextStyle(
                                  color: stateColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    _cardActionButton(
                      icon: Icons.more_horiz_rounded,
                      tooltip: 'Manage reseller',
                      onTap: () => _showActionDialog(data),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 21,
                        color: _secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(11, 0, 11, 12),
                      child: Column(
                        children: [
                          Divider(color: _border, height: 1),
                          const SizedBox(height: 12),
                          _buildExpandedDetails(id),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarInitial(String name) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      alignment: Alignment.center,
      color: _softBlue,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: _accent,
        ),
      ),
    );
  }

  Widget _cardActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 33,
            height: 33,
            child: Icon(icon, color: _accent, size: 20),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // EXPANDED FINANCIAL SUMMARY
  // =============================================================
  Widget _buildExpandedDetails(String resellerId) {
    return Obx(() {
      if (detailsController.isLoading.value) {
        return const SizedBox(
          height: 100,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryColor,
              strokeWidth: 2,
            ),
          ),
        );
      }

      final reseller =
          detailsController.allsubresellerDetailsData.value.data?.reseller;
      if (reseller == null || resellerId != _expandedResellerId) {
        return const SizedBox.shrink();
      }

      final currency = box.read('currency_code')?.toString() ?? '';
      final stats = <_NetworkStat>[
        _NetworkStat(
          title: _tr('TODAY_ORDER'),
          value: reseller.todayOrders.toString(),
          icon: Icons.today_outlined,
          accent: AppColors.primaryColor,
        ),
        _NetworkStat(
          title: _tr('TOTAL_ORDER'),
          value: reseller.totalOrders.toString(),
          icon: Icons.receipt_long_outlined,
          accent: AppColors.blueAccent,
        ),
        _NetworkStat(
          title: _tr('TOTAL_SALE'),
          value: '${reseller.totalSale} $currency',
          icon: Icons.trending_up_rounded,
          accent: AppColors.successColor,
        ),
        _NetworkStat(
          title: _tr('TODAY_SALE'),
          value: '${reseller.todaySale} $currency',
          icon: Icons.payments_outlined,
          accent: AppColors.primaryLight,
        ),
        _NetworkStat(
          title: _tr('TOTAL_PROFIT'),
          value: '${reseller.totalProfit} $currency',
          icon: Icons.account_balance_wallet_outlined,
          accent: const Color(0xFF9A74DC),
        ),
        _NetworkStat(
          title: _tr('TODAY_PROFIT'),
          value: '${reseller.todayProfit} $currency',
          icon: Icons.auto_graph_rounded,
          accent: AppColors.warningColor,
        ),
      ];

      return Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 500 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: stats.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 77,
                ),
                itemBuilder: (_, index) => _buildStatTile(stats[index]),
              );
            },
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _tr('ACCOUNT_BALANCE'),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.87),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    '${reseller.balance} $currency',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatTile(_NetworkStat stat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 23,
                height: 23,
                decoration: BoxDecoration(
                  color: stat.accent.withOpacity(_dark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(stat.icon, color: stat.accent, size: 14),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  stat.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: _secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            stat.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _foreground,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // MANAGE RESELLER BOTTOM SHEET
  // =============================================================
  void _showActionDialog(dynamic data) {
    final bool active = data.status.toString() == '1';
    FocusScope.of(context).unfocus();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          bottom: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.86,
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              18 + MediaQuery.of(sheetContext).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              border: Border.all(color: _border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Container(
                      height: 43,
                      width: 43,
                      decoration: BoxDecoration(
                        color: _softBlue,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.manage_accounts_rounded,
                        color: _accent,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.contactName?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _foreground,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            data.phone?.toString() ?? '',
                            style: TextStyle(color: _secondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: Icon(Icons.close_rounded, color: _secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: _border, height: 1),
                const SizedBox(height: 7),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _actionTile(
                          icon: Icons.account_balance_wallet_outlined,
                          title: _tr('CHANGE_BALANCE'),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            mypagecontroller.changePage(
                              ChangeBalance(subID: data.id.toString()),
                              isMainPage: false,
                            );
                          },
                        ),
                        _actionTile(
                          icon: Icons.lock_outline_rounded,
                          title: _tr('SET_PASSWORD'),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            mypagecontroller.changePage(
                              SetPassword(subID: data.id.toString()),
                              isMainPage: false,
                            );
                          },
                        ),
                        _actionTile(
                          icon: Icons.percent_rounded,
                          title: _tr('SET_COMMISSION_GROUP'),
                          color: AppColors.successColor,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _showCommissionGroups(data);
                          },
                        ),
                        _actionTile(
                          icon: Icons.password_rounded,
                          title: _tr('SET_PIN'),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            mypagecontroller.changePage(
                              SetSubresellerPin(subID: data.id.toString()),
                              isMainPage: false,
                            );
                          },
                        ),
                        _actionTile(
                          icon: active
                              ? Icons.pause_circle_outline_rounded
                              : Icons.play_circle_outline_rounded,
                          title: active ? _tr('DEACTIVE') : _tr('ACTIVE'),
                          color: active
                              ? AppColors.warningColor
                              : AppColors.successColor,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            changeStatusController.channgestatus(
                              data.id.toString(),
                            );
                          },
                        ),
                        _actionTile(
                          icon: Icons.delete_outline_rounded,
                          title: _tr('DELETE'),
                          color: AppColors.errorColor,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            deleteSubResellerController.deletesub(
                              data.id.toString(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetHandle() {
    return Container(
      width: 42,
      height: 4,
      decoration: BoxDecoration(
        color: _border,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final foreground = color ?? _accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 53,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: foreground.withOpacity(_dark ? 0.17 : 0.09),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: foreground, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: color == AppColors.errorColor
                          ? AppColors.errorColor
                          : _foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: _secondary, size: 19),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // COMMISSION GROUP PICKER
  // =============================================================
  void _showCommissionGroups(dynamic resellerData) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          bottom: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              18 + MediaQuery.of(sheetContext).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(25),
              ),
              border: Border.all(color: _border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Container(
                      height: 37,
                      width: 37,
                      decoration: BoxDecoration(
                        color: _softBlue,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.percent_rounded,
                        size: 20,
                        color: _accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _tr('SET_COMMISSION_GROUP'),
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _foreground,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: Icon(Icons.close_rounded, color: _secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: Obx(() {
                    if (commissionlistController.isLoading.value) {
                      return const SizedBox(
                        height: 180,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      );
                    }

                    final groups =
                        commissionlistController
                            .allgrouplist
                            .value
                            .data
                            ?.groups ??
                        [];
                    return ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: groups.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final group = groups[index];
                        final bool selected =
                            resellerData.subResellerCommissionGroupId
                                .toString() ==
                            group.id.toString();

                        return Material(
                          color: selected ? _softBlue : _fieldColor,
                          borderRadius: BorderRadius.circular(13),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: () async {
                              Navigator.of(sheetContext).pop();
                              await commissionGroupController.setgroup(
                                resellerData.id.toString(),
                                group.id.toString(),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: selected ? _accent : _border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 32,
                                    width: 32,
                                    decoration: BoxDecoration(
                                      color: _surface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.percent_rounded,
                                      size: 18,
                                      color: _accent,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          group.groupName ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: _foreground,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          group.commissionType == 'percentage'
                                              ? '${group.amount} %'
                                              : '${group.amount}',
                                          style: TextStyle(
                                            color: _secondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.primaryColor,
                                      size: 21,
                                    )
                                  else
                                    Icon(
                                      Icons.radio_button_unchecked_rounded,
                                      color: _secondary,
                                      size: 21,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =============================================================
  // DEACTIVATED ACCOUNT - EXISTING SUPPORT/LOGOUT FLOWS
  // =============================================================
  Widget _buildDeactivatedScreen() {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 78,
                  width: 78,
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.block_rounded,
                    color: AppColors.errorColor,
                    size: 39,
                  ),
                ),
                const SizedBox(height: 19),
                Text(
                  dashboardController.deactiveStatus.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _foreground,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  dashboardController.deactivateMessage.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _secondary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: _surface,
                        contentPadding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                        content: ContactDialogBox(),
                      ),
                    ),
                    icon: const Icon(Icons.support_agent_rounded, size: 20),
                    label: Text(_tr('CONTACTUS')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: _surface,
                      contentPadding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      content: LogoutDialogBox(),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 19),
                  label: Text(_tr('LOGOUT')),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.errorColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NetworkStat {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  const _NetworkStat({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });
}
