import 'package:afrapay/controllers/hawala_currency_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class HawalaCurrencyScreen extends StatefulWidget {
  const HawalaCurrencyScreen({super.key});

  @override
  State<HawalaCurrencyScreen> createState() => _HawalaCurrencyScreenState();
}

class _HawalaCurrencyScreenState extends State<HawalaCurrencyScreen> {
  final HawalaCurrencyController hawalaCurrencyController = Get.put(
    HawalaCurrencyController(),
  );

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;

  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  Color get _softBlue =>
      _dark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();
    hawalaCurrencyController.fetchcurrency();
  }

  Future<void> _refreshRates() async {
    hawalaCurrencyController.fetchcurrency();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = SystemUiOverlayStyle(
      statusBarColor: _background,
      statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: _dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildListHeading(),
              const SizedBox(height: 12),
              Expanded(child: _buildRatesList()),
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
              languagesController.tr('HAWALA_RATES'),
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
        side: BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: _accent, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildListHeading() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.currency_exchange_rounded,
              size: 17,
              color: _accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              languagesController.tr('EXCHANGE_RATE'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: _surface,
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              onTap: () => hawalaCurrencyController.fetchcurrency(),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: _border),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.refresh_rounded, size: 19, color: _accent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatesList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {
        final rates =
            hawalaCurrencyController.allcurrencylist.value.data?.rates ?? [];

        if (hawalaCurrencyController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: _accent, strokeWidth: 2.5),
          );
        }

        if (rates.isEmpty) {
          return RefreshIndicator(
            color: _accent,
            onRefresh: _refreshRates,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.13),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: _softBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.currency_exchange_outlined,
                          color: _accent,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        languagesController.tr('NO_DATA_FOUND'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: _accent,
          onRefresh: _refreshRates,
          child: ListView.separated(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: 26),
            itemCount: rates.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) => _buildRateRow(rates[index]),
          ),
        );
      }),
    );
  }

  Widget _buildRateRow(dynamic data) {
    final fromName = data.fromCurrency?.name?.toString() ?? '';
    final fromSymbol = data.fromCurrency?.symbol?.toString() ?? '';
    final toName = data.toCurrency?.name?.toString() ?? '';
    final toSymbol = data.toCurrency?.symbol?.toString() ?? '';
    final amount = data.amount?.toString() ?? '';
    final buyRate = data.buyRate?.toString() ?? '';
    final sellRate = data.sellRate?.toString() ?? '';

    final fromMain = [
      amount,
      fromSymbol,
    ].where((part) => part.trim().isNotEmpty).join(' ');
    final toMain = toSymbol.isNotEmpty ? toSymbol : toName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _currencyInfo(
                  main: fromMain.isEmpty ? fromName : fromMain,
                  description: fromName,
                  alignRight: false,
                ),
              ),
              Container(
                height: 29,
                width: 29,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _softBlue,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: _accent,
                ),
              ),
              Expanded(
                child: _currencyInfo(
                  main: toMain,
                  description: toName,
                  alignRight: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Divider(height: 1, thickness: 1, color: _border),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _rateValue(
                  title: languagesController.tr('BUYING'),
                  value: buyRate,
                  symbol: toSymbol,
                  accent: AppColors.successColor,
                ),
              ),
              Container(width: 1, height: 31, color: _border),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 13),
                  child: _rateValue(
                    title: languagesController.tr('SELLING'),
                    value: sellRate,
                    symbol: toSymbol,
                    accent: AppColors.warningColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _currencyInfo({
    required String main,
    required String description,
    required bool alignRight,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: alignRight ? 9 : 0,
        right: alignRight ? 0 : 9,
      ),
      child: Column(
        crossAxisAlignment: alignRight
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            main.isEmpty ? '—' : main,
            textAlign: alignRight ? TextAlign.end : TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _text,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            textAlign: alignRight ? TextAlign.end : TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rateValue({
    required String title,
    required String value,
    required String symbol,
    required Color accent,
  }) {
    final display = [
      value,
      symbol,
    ].where((part) => part.trim().isNotEmpty).join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 6,
              width: 6,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          display.isEmpty ? '—' : display,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _text,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
