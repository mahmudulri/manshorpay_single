import 'package:afrapay/controllers/bundle_controller.dart';
import 'package:afrapay/controllers/confirm_pin_controller.dart';
import 'package:afrapay/controllers/service_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/helpers/price.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';

/// Communication / social packages. The original bundle fetching,
/// pagination, purchase controller and storage keys are unchanged.
class SocialBundles extends StatefulWidget {
  const SocialBundles({super.key});

  @override
  State<SocialBundles> createState() => _SocialBundlesState();
}

class _SocialBundlesState extends State<SocialBundles> {
  final ServiceController serviceController = Get.find<ServiceController>();
  final BundleController bundleController = Get.find<BundleController>();
  final ConfirmPinController confirmPinController =
      Get.find<ConfirmPinController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _soft =>
      _dark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();

    confirmPinController.numberController.clear();
    bundleController.finalList.clear();
    bundleController.initialpage = 1;
    scrollController.addListener(_loadMoreBundles);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      serviceController.fetchservices();
      bundleController.fetchallbundles();
    });
  }

  @override
  void dispose() {
    scrollController.removeListener(_loadMoreBundles);
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreBundles() async {
    if (!scrollController.hasClients || bundleController.isLoading.value) {
      return;
    }

    final reachedBottom =
        scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 80;
    if (!reachedBottom) return;

    final totalPages =
        bundleController.allbundleslist.value.payload?.pagination.totalPages ??
        0;
    if (totalPages <= 0 || bundleController.initialpage >= totalPages) {
      return;
    }

    bundleController.initialpage++;
    await bundleController.fetchallbundles();
  }

  Future<void> _pullRefresh() async {
    bundleController.finalList.clear();
    bundleController.initialpage = 1;
    await bundleController.fetchallbundles();
  }

  @override
  Widget build(BuildContext context) {
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: _bg,
      statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _bg,
      systemNavigationBarIconBrightness: _dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _bg,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildBundleList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 9, 15, 12),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              languagesController.tr('COMMUNICATION_PACKAGES'),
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
          const SizedBox(width: 7),
          Obx(() {
            final isDark = themeController.isDarkMode.value;
            return _headerButton(
              icon: isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onTap: themeController.toggleTheme,
            );
          }),
          const SizedBox(width: 6),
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
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, color: _text, size: 20),
        ),
      ),
    );
  }

  Widget _buildBundleList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Obx(() {
        final bundles = bundleController.finalList;
        final loading = bundleController.isLoading.value;

        if (loading && bundles.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: _blue, strokeWidth: 2.5),
          );
        }

        if (bundles.isEmpty) {
          return RefreshIndicator(
            color: _blue,
            onRefresh: _pullRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 100),
                Column(
                  children: [
                    Container(
                      height: 58,
                      width: 58,
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(Icons.forum_outlined, color: _blue, size: 27),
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
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: _blue,
          onRefresh: _pullRefresh,
          child: ListView.separated(
            controller: scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: bundles.length + (loading ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index >= bundles.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _blue,
                      ),
                    ),
                  ),
                );
              }
              return _buildBundleCard(bundles[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _buildBundleCard(dynamic data) {
    final companyName = _safeText(data.service?.company?.companyName);
    final logo = _safeText(data.service?.company?.companyLogo);
    final title = _safeText(data.bundleTitle);
    final buyingPrice = _safeText(data.buyingPrice);
    final sellingPrice = _safeText(data.sellingPrice);
    final currency = _safeText(box.read('currency_code'));

    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          box.write('bundleID', data.id.toString());
          _showBundleDialog(
            companyName: companyName,
            title: title,
            validity: _safeText(data.validityType),
            buyingPrice: buyingPrice,
            sellingPrice: sellingPrice,
            imageLink: logo,
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
          child: Row(
            children: [
              Container(
                height: 43,
                width: 43,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: _soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _companyLogo(logo),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    if (companyName.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: _inlinePrice(
                            label: languagesController.tr('BUY'),
                            price: buyingPrice,
                            currency: currency,
                            color: AppColors.errorColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _inlinePrice(
                            label: languagesController.tr('SALE'),
                            price: sellingPrice,
                            currency: currency,
                            color: AppColors.successColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.chevron_right_rounded, size: 18, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _companyLogo(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Icon(Icons.business_outlined, color: _blue, size: 22);
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.contain,
      placeholder: (_, __) => Center(
        child: SizedBox(
          height: 14,
          width: 14,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: _blue),
        ),
      ),
      errorWidget: (_, __, ___) =>
          Icon(Icons.business_outlined, color: _blue, size: 22),
    );
  }

  Widget _inlinePrice({
    required String label,
    required String price,
    required String currency,
    required Color color,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(color: _muted, fontSize: 10)),
          PriceTextView(
            price: price,
            textStyle: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (currency.isNotEmpty) ...[
            const SizedBox(width: 3),
            Text(currency, style: TextStyle(color: color, fontSize: 9)),
          ],
        ],
      ),
    );
  }

  void _showBundleDialog({
    required String companyName,
    required String title,
    required String validity,
    required String buyingPrice,
    required String sellingPrice,
    required String imageLink,
  }) {
    // Never reuse a previously entered PIN when a different bundle is opened.
    confirmPinController.pinController.clear();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dark = Theme.of(dialogContext).brightness == Brightness.dark;
        return Dialog(
          backgroundColor: dark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(21),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 20,
          ),
          child: SocialdialogBox(
            companyname: companyName,
            title: title,
            validity: validity,
            buyingprice: buyingPrice,
            sellingprice: sellingPrice,
            imagelink: imageLink,
          ),
        );
      },
    );
  }

  String _safeText(dynamic value) {
    final result = value?.toString().trim() ?? '';
    return result.toLowerCase() == 'null' ? '' : result;
  }
}

/// Kept public with the same constructor and arguments for compatibility.
class SocialdialogBox extends StatefulWidget {
  const SocialdialogBox({
    super.key,
    this.title,
    this.validity,
    this.buyingprice,
    this.sellingprice,
    this.imagelink,
    this.companyname,
  });

  final String? companyname;
  final String? title;
  final String? validity;
  final String? buyingprice;
  final String? sellingprice;
  final String? imagelink;

  @override
  State<SocialdialogBox> createState() => _SocialdialogBoxState();
}

class _SocialdialogBoxState extends State<SocialdialogBox> {
  final ConfirmPinController confirmPinController =
      Get.find<ConfirmPinController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final GetStorage box = GetStorage();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _soft =>
      _dark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  Widget build(BuildContext context) {
    // The dialog itself already follows viewInsets; the content scrolls on
    // small devices and when the keyboard is displayed.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.79,
      ),
      child: Obx(() {
        if (confirmPinController.isLoading.value) {
          return SizedBox(
            height: 220,
            child: Center(
              child: Lottie.asset('assets/loties/recharge.json', height: 160),
            ),
          );
        }

        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogHeader(context),
              const SizedBox(height: 12),
              _buildBundleInfo(),
              const SizedBox(height: 12),
              _buildIdField(),
              const SizedBox(height: 11),
              _buildPinField(),
              const SizedBox(height: 17),
              _buildActions(context),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDialogHeader(BuildContext dialogContext) {
    final logo = widget.imagelink?.trim() ?? '';
    final hasLogo = logo.isNotEmpty && logo.toLowerCase() != 'null';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 43,
          width: 43,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _soft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: hasLogo
              ? CachedNetworkImage(
                  imageUrl: logo,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) =>
                      Icon(Icons.business_outlined, color: _blue),
                )
              : Icon(Icons.business_outlined, color: _blue),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.companyname ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _text,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.title ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _muted, fontSize: 11.5),
              ),
              if ((widget.validity ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _validityText(widget.validity),
                  style: TextStyle(
                    color: _blue,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 6),
        Material(
          color: _soft,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.pop(dialogContext),
            child: SizedBox(
              height: 32,
              width: 32,
              child: Icon(Icons.close_rounded, color: _text, size: 19),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBundleInfo() {
    final currency = box.read('currency_code')?.toString() ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          _dialogPriceRow(
            label: languagesController.tr('BUY'),
            price: widget.buyingprice ?? '',
            currency: currency,
            color: AppColors.errorColor,
          ),
          Divider(height: 1, color: _border),
          _dialogPriceRow(
            label: languagesController.tr('SALE'),
            price: widget.sellingprice ?? '',
            currency: currency,
            color: AppColors.successColor,
          ),
        ],
      ),
    );
  }

  Widget _dialogPriceRow({
    required String label,
    required String price,
    required String currency,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: _muted, fontSize: 11.5)),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PriceTextView(
                    price: price,
                    textStyle: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (currency.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      currency,
                      style: TextStyle(color: color, fontSize: 10),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildIdField() {
    return TextField(
      controller: confirmPinController.numberController,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      cursorColor: _blue,
      maxLines: 1,
      style: TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        filled: true,
        fillColor: _bg,
        prefixIcon: Icon(Icons.person_outline_rounded, color: _blue, size: 19),
        hintText: languagesController.tr('ENTER_ID'),
        hintStyle: TextStyle(color: _muted, fontSize: 12.5),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
        border: _inputBorder(_border),
        enabledBorder: _inputBorder(_border),
        focusedBorder: _inputBorder(_blue, width: 1.4),
      ),
    );
  }

  Widget _buildPinField() {
    return SizedBox(
      width: 180,
      child: TextField(
        maxLength: 4,
        controller: confirmPinController.pinController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        textAlign: TextAlign.center,
        maxLines: 1,
        obscureText: true,
        cursorColor: _blue,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: TextStyle(
          color: _text,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: _bg,
          counterText: '',
          prefixIcon: Icon(Icons.lock_outline_rounded, color: _blue, size: 18),
          hintText: languagesController.tr('PIN'),
          hintStyle: TextStyle(color: _muted, fontSize: 12),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 10,
          ),
          border: _inputBorder(_border),
          enabledBorder: _inputBorder(_border),
          focusedBorder: _inputBorder(_blue, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext dialogContext) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _actionButton(
            label: languagesController.tr('CONFIRMATION'),
            primary: true,
            icon: Icons.check_circle_outline_rounded,
            onTap: () {
              if (confirmPinController.isLoading.value) return;

              if (confirmPinController.numberController.text.isEmpty) {
                _showToast(languagesController.tr('ENTER_ID'));
                return;
              }
              // Same nonempty PIN check as the original SocialBundles flow.
              if (confirmPinController.pinController.text.isEmpty) {
                _showToast(languagesController.tr('ENTER_YOUR_PIN'));
                return;
              }
              FocusScope.of(dialogContext).unfocus();
              confirmPinController.placeOrder(dialogContext);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: _actionButton(
            label: languagesController.tr('CANCEL'),
            primary: false,
            onTap: () => Navigator.pop(dialogContext),
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required bool primary,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Material(
      color: primary ? AppColors.primaryColor : _soft,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primary ? Colors.white : _text,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16,
    );
  }

  String _validityText(String? value) {
    switch (value?.toLowerCase()) {
      case 'unlimited':
        return languagesController.tr('UNLIMITED');
      case 'monthly':
        return languagesController.tr('MONTHLY');
      case 'weekly':
        return languagesController.tr('WEEKLY');
      case 'daily':
        return languagesController.tr('DAILY');
      case 'hourly':
        return languagesController.tr('HOURLY');
      case 'nightly':
        return languagesController.tr('NIGHTLY');
      default:
        return value ?? '';
    }
  }
}
