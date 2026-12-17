import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DashboardController dashboardController =
      Get.find<DashboardController>();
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
  Color get _text => _isDark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent =>
      _isDark ? AppColors.primaryLight : AppColors.primaryColor;

  String _safeValue(dynamic value) {
    final result = value?.toString().trim() ?? '';
    return result.toLowerCase() == 'null' ? '' : result;
  }

  // Keep the existing profile values and storage-based currency mapping.
  String _moneyValue(dynamic value) {
    final currency = _safeValue(box.read('currency_code'));
    final amount = _safeValue(value);
    if (amount.isEmpty) return currency;
    if (currency.isEmpty) return amount;
    return '$amount $currency';
  }

  @override
  Widget build(BuildContext context) {
    final systemOverlay = SystemUiOverlayStyle(
      statusBarColor: _background,
      statusBarIconBrightness: _isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: _isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemOverlay,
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
              Expanded(
                child: Obx(() {
                  final dashboardData =
                      dashboardController.alldashboardData.value.data;
                  final userInfo = dashboardData?.userInfo;
                  final imageUrl = _safeValue(userInfo?.profileImageUrl);

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
                    children: [
                      _buildIdentityCard(
                        imageUrl: imageUrl,
                        resellerName: _safeValue(userInfo?.resellerName),
                        email: _safeValue(userInfo?.email),
                        phone: _safeValue(userInfo?.phone),
                      ),
                      const SizedBox(height: 14),
                      _buildBalanceCard(_moneyValue(userInfo?.balance)),
                      const SizedBox(height: 12),
                      ProfileBox(
                        icon: Icons.account_balance_outlined,
                        boxName: languagesController.tr('LOAN_BALANCE'),
                        data: _moneyValue(userInfo?.loanBalance),
                      ),
                      ProfileBox(
                        icon: Icons.trending_up_rounded,
                        boxName: languagesController.tr('TOTAL_SOLD_AMOUNT'),
                        data: _moneyValue(dashboardData?.totalSoldAmount),
                      ),
                      ProfileBox(
                        icon: Icons.show_chart_rounded,
                        boxName: languagesController.tr('TOTAL_REVENUE'),
                        data: _moneyValue(dashboardData?.totalRevenue),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => mypagecontroller.goBack(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NText(
              text: languagesController.tr('PROFILE'),
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          _headerButton(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          width: 40,
          child: Icon(icon, color: _accent, size: 21),
        ),
      ),
    );
  }

  Widget _buildIdentityCard({
    required String imageUrl,
    required String resellerName,
    required String email,
    required String phone,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: _isDark ? AppColors.darkBorder : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(17),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imageUrl.isEmpty
                  ? _profilePlaceholder()
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _profilePlaceholder(),
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : _profilePlaceholder(),
                    ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NText(
                  text: resellerName.isEmpty ? '—' : resellerName,
                  color: _text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _contactLine(Icons.mail_outline_rounded, email),
                ],
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _contactLine(Icons.call_outlined, phone),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilePlaceholder() {
    return Container(
      color: _isDark ? AppColors.darkBorder : AppColors.primarySoft,
      alignment: Alignment.center,
      child: Icon(Icons.person_outline_rounded, color: _accent, size: 34),
    );
  }

  Widget _contactLine(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 13, color: _muted),
        const SizedBox(width: 6),
        Expanded(
          child: NText(
            text: value,
            color: _muted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(String balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: _isDark
            ? AppColors.primaryColor.withOpacity(0.16)
            : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: _isDark
              ? AppColors.primaryLight.withOpacity(0.26)
              : AppColors.primaryColor.withOpacity(0.11),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NText(
                  text: languagesController.tr('BALANCE'),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _muted,
                ),
                const SizedBox(height: 6),
                NText(
                  text: balance.isEmpty ? '—' : balance,
                  color: _text,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: _isDark
                  ? AppColors.primaryLight.withOpacity(0.17)
                  : AppColors.primaryColor.withOpacity(0.09),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: _accent,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}

// Retained as a reusable widget with its existing public constructor.
class ProfileBox extends StatelessWidget {
  const ProfileBox({
    super.key,
    required this.boxName,
    required this.data,
    required this.icon,
    this.highlight = false,
  });

  final String boxName;
  final String data;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final textColor = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? (dark
                  ? AppColors.primaryColor.withOpacity(0.14)
                  : AppColors.primarySoft)
            : surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: accent.withOpacity(dark ? 0.15 : 0.07),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: NText(
              text: boxName,
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: NText(
              text: data.isEmpty ? '—' : data,
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
