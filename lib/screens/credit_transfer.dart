import 'package:afrapay/controllers/company_controller.dart';
import 'package:afrapay/controllers/conversation_controller.dart';
import 'package:afrapay/controllers/currency_controller.dart';
import 'package:afrapay/controllers/custom_history_controller.dart';
import 'package:afrapay/controllers/custom_recharge_controller.dart';
import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/recharge_config_controller.dart';
import 'package:afrapay/global_controller/afghan_recharge_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

/// Afghanistan recharge and recharge history.
///
/// Keeps the original controllers, number/operator matching, live conversion,
/// confirmation/placeOrder flow, pull-to-refresh and paginated history.
///
/// History cards use Material + InkWell instead of ExpansionTile/ListTile.
/// This avoids Flutter's "ListTile background color or ink splashes may be
/// invisible" assertion caused by a decorated ancestor covering ink effects.
class CreditTransfer extends StatefulWidget {
  const CreditTransfer({super.key});

  @override
  State<CreditTransfer> createState() => _CreditTransferState();
}

class _CreditTransferState extends State<CreditTransfer> {
  final CustomHistoryController customhistoryController =
      Get.find<CustomHistoryController>();
  final CurrencyController currencyController = Get.find<CurrencyController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final CustomRechargeController customRechargeController = Get.put(
    CustomRechargeController(),
  );
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final CompanyController companyController = Get.find<CompanyController>();
  final ConversationController conversationController = Get.put(
    ConversationController(),
  );
  final AfghanRechargeController controller =
      Get.find<AfghanRechargeController>();
  final RechargeConfigController configController =
      Get.find<RechargeConfigController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // The index stays stable as the existing pagination appends more history.
  // Non-reactive on purpose: toggled using setState, not mutated inside Obx.
  final Set<int> _expandedHistory = <int>{};

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _softBlue =>
      _dark ? AppColors.primaryColor.withOpacity(0.20) : AppColors.primarySoft;

  @override
  void initState() {
    super.initState();

    // Preserve the original screen initialization and API fetches.
    configController.fetchrechargeConfig();
    controller.reset();
    conversationController.resetConversion();
    customRechargeController.amountController.clear();
    customRechargeController.numberController.clear();
    currencyController.fetchCurrencyList();
    customhistoryController.finalList.clear();
    customhistoryController.initialpage = 1;
    customhistoryController.fetchHistory();

    scrollController.addListener(_loadMoreHistory);
    customRechargeController.numberController.addListener(
      _matchCompanyFromPhone,
    );
  }

  @override
  void dispose() {
    scrollController.removeListener(_loadMoreHistory);
    scrollController.dispose();
    customRechargeController.numberController.removeListener(
      _matchCompanyFromPhone,
    );
    super.dispose();
  }

  void _matchCompanyFromPhone() {
    companyController.matchCompanyByPhoneNumber(
      customRechargeController.numberController.text,
    );
  }

  void _loadMoreHistory() {
    if (!scrollController.hasClients ||
        customhistoryController.isLoading.value) {
      return;
    }

    final pagination =
        customhistoryController.allorderlist.value.payload?.pagination;
    final totalPages = pagination?.totalPages ?? 0;
    final currentPage = customhistoryController.initialpage;
    if (totalPages <= 0 || currentPage >= totalPages) return;

    if (scrollController.position.extentAfter <= 120) {
      customhistoryController.initialpage++;
      customhistoryController.fetchHistory();
    }
  }

  Future<void> _refreshHistory() async {
    _expandedHistory.clear();
    customhistoryController.finalList.clear();
    customhistoryController.initialpage = 1;
    customhistoryController.fetchHistory();
    // Preserve the original refresh behavior; the controller owns completion.
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        backgroundColor: _background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildScrollableContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: _background, // Same color as screen; no mismatched AppBar strip.
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
      child: Row(
        children: [
          _headerAction(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              languagesController.tr('AFGHANISTAN_RECHARGE'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final isDark = themeController.isDarkMode.value;
            return _headerAction(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              themeController.toggleTheme,
            );
          }),
          const SizedBox(width: 7),
          _headerAction(
            Icons.menu_rounded,
            () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerAction(IconData icon, VoidCallback onTap) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 39,
          height: 39,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: _text),
        ),
      ),
    );
  }

  /// One scrollable screen keeps the form accessible when the keyboard opens
  /// and keeps history pagination working without nested ListViews.
  Widget _buildScrollableContent() {
    return Obx(() {
      final history = customhistoryController.finalList;
      final isLoading = customhistoryController.isLoading.value;
      final historyCount = history.length;
      final empty = historyCount == 0;
      final showFooter = isLoading && !empty;
      final itemCount = 2 + (empty ? 1 : historyCount) + (showFooter ? 1 : 0);

      return RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: _refreshHistory,
        child: ListView.builder(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 25),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index == 0) return _buildRechargeForm();
            if (index == 1) return _buildHistoryHeading(historyCount);

            if (empty) {
              if (isLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 42),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                      strokeWidth: 2.5,
                    ),
                  ),
                );
              }
              return _buildEmptyHistory();
            }

            final recordIndex = index - 2;
            if (recordIndex >= historyCount) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 17),
                child: Center(
                  child: SizedBox(
                    height: 21,
                    width: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildHistoryCard(history[recordIndex], recordIndex),
            );
          },
        ),
      );
    });
  }

  Widget _buildRechargeForm() {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset(
                  'assets/images/afnflag.jpg',
                  height: 24,
                  width: 37,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 9),
              Text(
                'AFN',
                style: TextStyle(
                  color: _text,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              Icon(Icons.bolt_rounded, size: 18, color: AppColors.primaryColor),
            ],
          ),
          const SizedBox(height: 12),
          _buildPhoneField(),
          const SizedBox(height: 9),
          _buildAmountField(),
          const SizedBox(height: 10),
          _buildPrices(),
          const SizedBox(height: 12),
          _buildSendButton(),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
    bool counterHidden = false,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: _surface,
      isDense: true,
      counterText: counterHidden ? '' : null,
      hintText: hint,
      hintStyle: TextStyle(color: _muted, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.primaryColor, size: 19),
      prefixIconConstraints: const BoxConstraints(minWidth: 43, minHeight: 42),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 43, minHeight: 40),
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 14),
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
        borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.4),
      ),
    );
  }

  Widget _buildPhoneField() {
    return TextField(
      controller: customRechargeController.numberController,
      maxLength: 10,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      scrollPadding: const EdgeInsets.only(bottom: 16),
      cursorColor: AppColors.primaryColor,
      style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600),
      decoration: _inputDecoration(
        hint: languagesController.tr('PHONENUMBER'),
        icon: Icons.phone_android_rounded,
        counterHidden: true,
        suffix: Obx(() {
          final company = companyController.matchedCompany.value;
          final logo = company?.companyLogo ?? '';
          return Padding(
            padding: const EdgeInsets.fromLTRB(3, 5, 7, 5),
            child: Container(
              width: 33,
              height: 31,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _softBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: logo.trim().isEmpty
                  ? Icon(Icons.sim_card_outlined, color: _muted, size: 19)
                  : Image.network(
                      logo,
                      width: 30,
                      height: 27,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.sim_card_outlined,
                        color: _muted,
                        size: 19,
                      ),
                    ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAmountField() {
    return TextField(
      controller: customRechargeController.amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      scrollPadding: const EdgeInsets.only(bottom: 16),
      onChanged:
          controller.calculate, // Original live buying/selling calculation.
      cursorColor: AppColors.primaryColor,
      style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700),
      decoration: _inputDecoration(
        hint: languagesController.tr('AMOUNT'),
        icon: Icons.payments_outlined,
        suffix: Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Center(
            widthFactor: 1,
            child: Text(
              'AFN',
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrices() {
    return Obx(() {
      final buying = controller.buyingPrice.value.toStringAsFixed(2);
      final selling = controller.sellingPrice.value.toStringAsFixed(2);
      final currency = box.read('currency_symbol')?.toString() ?? '';

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _dark ? AppColors.darkBackground : AppColors.primaryExtraLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: _priceColumn(
                languagesController.tr('BUYING'),
                buying,
                currency,
                const Color(0xFFD99D2F),
              ),
            ),
            Container(width: 1, height: 39, color: _border),
            Expanded(
              child: _priceColumn(
                languagesController.tr('SELLING'),
                selling,
                currency,
                AppColors.successColor,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _priceColumn(
    String label,
    String value,
    String currency,
    Color accent,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          currency.isEmpty ? value : '$value $currency',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _text,
          ),
        ),
      ],
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      height: 46,
      child: FilledButton.icon(
        onPressed: _submitRecharge,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
        label: Text(
          languagesController.tr('SEND_TO_DESTINATION'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _submitRecharge() {
    if (customRechargeController.numberController.text.isEmpty ||
        customRechargeController.amountController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: languagesController.tr('ENTER_REQUIRED_DATA'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }
    _showConfirmationDialog();
  }

  void _showConfirmationDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          contentPadding: const EdgeInsets.fromLTRB(19, 22, 19, 18),
          content: Obx(() {
            if (customRechargeController.isLoading.value) {
              return SizedBox(
                height: 210,
                child: Center(
                  child: Lottie.asset(
                    'assets/loties/recharge.json',
                    height: 165,
                  ),
                ),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 53,
                  height: 53,
                  decoration: BoxDecoration(
                    color: _softBlue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: AppColors.primaryColor,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  languagesController.tr('ARE_YOU_SURE_TO_TRANSFER'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _text,
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 19),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: () => customRechargeController.placeOrder(
                            dialogContext,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: Text(
                            languagesController.tr('CONFIRMATION'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _border),
                            foregroundColor: _text,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: Text(
                            languagesController.tr('CANCEL'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        );
      },
    );
  }

  Widget _buildHistoryHeading(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 19, 2, 12),
      child: Row(
        children: [
          const Icon(
            Icons.history_rounded,
            color: AppColors.primaryColor,
            size: 19,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              languagesController.tr('HISTORY'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
          if (count > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _softBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: _muted, size: 35),
          const SizedBox(height: 8),
          Text(
            languagesController.tr('NO_DATA_FOUND'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  /// A compact history row (~70px collapsed) with custom expansion.
  /// There is deliberately NO ListTile or ExpansionTile here.
  Widget _buildHistoryCard(dynamic data, int index) {
    final status = data.status?.toString() ?? '';
    final Color statusColor = status == '0'
        ? const Color(0xFFD99D2F)
        : status == '1'
        ? AppColors.successColor
        : AppColors.errorColor;
    final String statusText = status == '0'
        ? languagesController.tr('PENDING')
        : status == '1'
        ? languagesController.tr('SUCCESS')
        : languagesController.tr('REJECTED');
    final DateTime? createdAt = DateTime.tryParse(
      data.createdAt?.toString() ?? '',
    );
    final String logo =
        data.bundle?.service?.company?.companyLogo?.toString() ?? '';
    final String bundleName = data.bundle?.bundleTitle?.toString() ?? '';
    final String phone = data.rechargebleAccount?.toString() ?? '';
    final bool expanded = _expandedHistory.contains(index);

    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (expanded) {
                  _expandedHistory.remove(index);
                } else {
                  _expandedHistory.add(index);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 10, 10),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: _softBlue,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: logo.trim().isEmpty || logo == 'null'
                        ? const Icon(
                            Icons.sim_card_outlined,
                            color: AppColors.primaryColor,
                            size: 23,
                          )
                        : Image.network(
                            logo,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.sim_card_outlined,
                                  color: AppColors.primaryColor,
                                  size: 23,
                                ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bundleName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(_dark ? 0.20 : 0.10),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          statusText,
                          maxLines: 1,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: _muted,
                        size: 17,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(11, 0, 11, 11),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _dark
                            ? AppColors.darkBackground
                            : AppColors.primaryExtraLight,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      padding: const EdgeInsets.all(11),
                      child: Column(
                        children: [
                          _detailRow(
                            languagesController.tr('TRANSFER_STATUS'),
                            statusText,
                            valueColor: statusColor,
                          ),
                          const SizedBox(height: 8),
                          _detailRow(
                            languagesController.tr('AMOUNT'),
                            '${data.bundle?.amount ?? ''} ${box.read('currency_code') ?? ''}',
                          ),
                          const SizedBox(height: 8),
                          _detailRow(
                            languagesController.tr('DATE'),
                            createdAt == null
                                ? ''
                                : DateFormat('yyyy-MM-dd').format(createdAt),
                          ),
                          const SizedBox(height: 8),
                          _detailRow(
                            languagesController.tr('TIME'),
                            createdAt == null
                                ? ''
                                : DateFormat('hh:mm a').format(createdAt),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: _muted, fontSize: 11)),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor ?? _text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
