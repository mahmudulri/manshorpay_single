import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/helpers/language_changer.dart';
import 'package:afrapay/helpers/money_format_helper.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../controllers/dashboard_controller.dart';
import '../global_controller/page_controller.dart';

/// Compact financial overview for ManshorPay.
///
/// The original dashboard values, translations, money formatter, back action,
/// and language selector are kept unchanged. The page and AppBar deliberately
/// share one background color in both light and dark themes.
class FinancialScreen extends StatelessWidget {
  FinancialScreen({super.key});

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final GetStorage box = GetStorage();

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _background(BuildContext context) =>
      _isDark(context) ? AppColors.darkBackground : AppColors.lightBackground;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : AppColors.lightSurface;

  Color _foreground(BuildContext context) =>
      _isDark(context) ? AppColors.darkText : AppColors.lightText;

  Color _secondary(BuildContext context) => _isDark(context)
      ? AppColors.darkSecondaryText
      : AppColors.lightSecondaryText;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.lightBorder;

  Color _accent(BuildContext context) =>
      _isDark(context) ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);

  String _currencyCode() {
    final value = box.read('currency_code');
    final code = value?.toString().trim() ?? '';
    if (code.isEmpty || code.toLowerCase() == 'null') {
      return '--';
    }
    return code;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rebuild the AppBar labels and metrics when the language changes.
      languagesController.selectedlan.value;
      final formattedDate = DateFormat('dd MMM yyyy').format(DateTime.now());
      final background = _background(context);

      return Scaffold(
        backgroundColor: background,
        appBar: _buildAppBar(context),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Obx(() {
            final dashboardData =
                dashboardController.alldashboardData.value.data;
            final currencyCode = _currencyCode();

            return ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _buildBalancePanel(
                  context,
                  balance: dashboardController.userBalanceController.balance,
                  currencyCode: currencyCode,
                  formattedDate: formattedDate,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cellWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: cellWidth,
                          child: _FinancialMetricTile(
                            icon: Icons.shopping_bag_outlined,
                            label: _tr('SALE'),
                            amount: dashboardData?.totalSoldAmount,
                            currencyCode: currencyCode,
                            accentColor: AppColors.blueAccent,
                          ),
                        ),
                        SizedBox(
                          width: cellWidth,
                          child: _FinancialMetricTile(
                            icon: Icons.call_made_rounded,
                            label: _tr('DEBIT'),
                            // Preserve the original dashboard mapping.
                            amount: dashboardData?.totalSoldAmount,
                            currencyCode: currencyCode,
                            accentColor: AppColors.primaryLight,
                          ),
                        ),
                        SizedBox(
                          width: cellWidth,
                          child: _FinancialMetricTile(
                            icon: Icons.trending_up_rounded,
                            label: _tr('PROFIT'),
                            amount: dashboardData?.totalRevenue,
                            currencyCode: currencyCode,
                            accentColor: AppColors.successColor,
                          ),
                        ),
                        SizedBox(
                          width: cellWidth,
                          child: _FinancialMetricTile(
                            icon: Icons.account_balance_outlined,
                            label: _tr('LOAN_BALANCE'),
                            amount: dashboardData?.loanBalance,
                            currencyCode: currencyCode,
                            accentColor: AppColors.warningColor,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                _buildCommissionRow(
                  context,
                  amount: dashboardData?.userInfo?.totalearning,
                  currencyCode: currencyCode,
                ),
              ],
            );
          }),
        ),
      );
    });
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final background = _background(context);
    final foreground = _foreground(context);
    final border = _border(context);
    final dark = _isDark(context);

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 58,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      backgroundColor: background,
      titleSpacing: 16,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: background,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      title: Row(
        children: [
          Material(
            color: _surface(context),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: mypagecontroller.goBack,
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: foreground,
                  size: 21,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NText(
              text: _tr('FINANCIAL_REPORT'),
              color: foreground,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: _surface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            alignment: Alignment.center,
            child: const LanguageSelectorButton(size: 38, iconSize: 21),
          ),
        ],
      ),
    );
  }

  Widget _buildBalancePanel(
    BuildContext context, {
    required dynamic balance,
    required String currencyCode,
    required String formattedDate,
  }) {
    final accent = _accent(context);
    final text = _foreground(context);
    final muted = _secondary(context);
    final surface = _surface(context);
    final border = _border(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: accent.withOpacity(_isDark(context) ? 0.16 : 0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: NText(
                  text: _tr('BALANCE'),
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              NText(
                text: formattedDate,
                color: muted,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: NText(
                  text: formatMoney(balance),
                  color: text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: NText(
                  text: currencyCode,
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionRow(
    BuildContext context, {
    required dynamic amount,
    required String currencyCode,
  }) {
    final accent = _accent(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      decoration: BoxDecoration(
        color: _surface(context),
        border: Border.all(color: _border(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: accent.withOpacity(_isDark(context) ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.workspace_premium_outlined,
              size: 19,
              color: accent,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: NText(
              text: _tr('COMISSION'),
              color: _foreground(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                NText(
                  text: formatMoney(amount),
                  color: _foreground(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                NText(
                  text: currencyCode,
                  color: _secondary(context),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight ledger-style tiles instead of tall, decorated dashboard cards.
class _FinancialMetricTile extends StatelessWidget {
  const _FinancialMetricTile({
    required this.icon,
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final dynamic amount;
  final String currencyCode;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final secondary = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;

    return Container(
      height: 115,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(dark ? 0.17 : 0.09),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accentColor, size: 15),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: NText(
                  text: label,
                  color: secondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          NText(
            text: formatMoney(amount),
            color: foreground,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          NText(
            text: currencyCode,
            color: accentColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
