import 'package:afrapay/controllers/add_selling_price_controller.dart';
import 'package:afrapay/controllers/categories_controller.dart';
import 'package:afrapay/controllers/create_transfer_controller.dart';
import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/only_service_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/models/service_category_model.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

/// A compact commission-transfer request form.
/// The same CreateTransferController and API flow are retained.
class CreateTransferScreen extends StatefulWidget {
  const CreateTransferScreen({super.key});

  @override
  State<CreateTransferScreen> createState() => _CreateTransferScreenState();
}

class _CreateTransferScreenState extends State<CreateTransferScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final CreateTransferController controller = Get.put(
    CreateTransferController(),
  );
  final ThemeController themeController = Get.find<ThemeController>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _softBlue =>
      _dark ? AppColors.primaryColor.withOpacity(.15) : AppColors.primarySoft;

  @override
  void initState() {
    super.initState();
    controller.amountController.clear();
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
        resizeToAvoidBottomInset: true,
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 19, 16, 24),
                  children: [
                    _buildAmountLabel(),
                    const SizedBox(height: 9),
                    _buildAmountField(),
                    const SizedBox(height: 14),
                    _buildCommissionBalance(),
                    const SizedBox(height: 23),
                    _buildCreateButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: _background,
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 11),
      child: Row(
        children: [
          _headerAction(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              languagesController.tr('CREATE_TRANSFER_REQUEST'),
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
          const SizedBox(width: 8),
          Obx(() {
            final isDarkMode = themeController.isDarkMode.value;
            return _headerAction(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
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
          height: 39,
          width: 39,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 21, color: _text),
        ),
      ),
    );
  }

  Widget _buildAmountLabel() {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          languagesController.tr('AMOUNT'),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _text,
          ),
        ),
      ],
    );
  }

  /// A single InputDecoration owns the fill and rounded corners.
  /// This avoids the clipped second background seen in dark mode.
  Widget _buildAmountField() {
    return TextField(
      controller: controller.amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      scrollPadding: const EdgeInsets.only(bottom: 18),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      cursorColor: AppColors.primaryColor,
      style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        filled: true,
        fillColor: _surface,
        hintText: languagesController.tr('AMOUNT'),
        hintStyle: TextStyle(
          color: _muted,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 13, right: 10),
          child: Icon(
            Icons.payments_outlined,
            color: AppColors.primaryColor,
            size: 23,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 49),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.primaryColor,
            width: 1.5,
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildCommissionBalance() {
    return Obx(() {
      final totalEarning =
          dashboardController
              .alldashboardData
              .value
              .data
              ?.userInfo
              ?.totalearning
              ?.toString() ??
          '0';

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: _softBlue,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(_dark ? .28 : .12),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 39,
              width: 39,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _dark
                    ? AppColors.primaryColor.withOpacity(.22)
                    : Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: _dark ? AppColors.primaryLight : AppColors.primaryColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Available commission',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    totalEarning,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _text,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  // Retain the original "ALL" action: copy the displayed earning.
                  controller.amountController.text = totalEarning;
                  controller.amountController.selection =
                      TextSelection.fromPosition(
                        TextPosition(
                          offset: controller.amountController.text.length,
                        ),
                      );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(
                    languagesController.tr('ALL'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildCreateButton() {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLoading ? null : _submitTransfer,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(.50),
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      languagesController.tr('PLEASE_WAIT'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.send_rounded, size: 17),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        languagesController.tr('CREATE_NOW'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  // Exactly the original validation and submission flow.
  void _submitTransfer() {
    if (controller.amountController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: languagesController.tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }
    controller.createnow();
  }
}

/// Kept for compatibility with existing imports and use sites.
/// This helper is separate from CreateTransferScreen, just as in the original.
class ServiceBox extends StatelessWidget {
  ServiceBox({super.key});

  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );
  final CategorisListController categorisListController =
      Get.find<CategorisListController>();
  final AddSellingPriceController addSellingPriceController = Get.put(
    AddSellingPriceController(),
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      constraints: const BoxConstraints(maxHeight: 550),
      margin: const EdgeInsets.all(18),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.apps_rounded,
                color: AppColors.primaryColor,
                size: 23,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Services',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: text,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: muted, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              if (serviceController.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                );
              }
              final services =
                  serviceController.allservices.value.data?.services ?? [];
              if (services.isEmpty) {
                return Center(
                  child: Text('No data found', style: TextStyle(color: muted)),
                );
              }
              return ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final data = services[index];
                  final categoryName = _categoryNameFor(
                    data.serviceCategoryId.toString(),
                  );
                  return Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: () {
                        addSellingPriceController.serviceidcontroller.text =
                            data.id.toString();
                        addSellingPriceController.catName.value = categoryName;
                        addSellingPriceController.logolink.value =
                            data.company?.companyLogo?.toString() ?? '';
                        addSellingPriceController.serviceName.value =
                            data.company?.companyName?.toString() ?? '';
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          border: Border.all(color: border),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 43,
                              height: 43,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: dark
                                    ? AppColors.darkBackground
                                    : AppColors.primaryExtraLight,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Image.network(
                                data.company?.companyLogo?.toString() ?? '',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.business_rounded,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data.company?.companyName?.toString() ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: text,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (categoryName.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      categoryName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primaryColor,
                              size: 20,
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
    );
  }

  String _categoryNameFor(String categoryId) {
    try {
      final category = categorisListController
          .allcategorieslist
          .value
          .data
          ?.servicecategories
          ?.firstWhere(
            (cat) => cat.id.toString() == categoryId,
            orElse: () => Servicecategory(categoryName: ''),
          );
      return category?.categoryName?.toString() ?? '';
    } catch (_) {
      return '';
    }
  }
}
