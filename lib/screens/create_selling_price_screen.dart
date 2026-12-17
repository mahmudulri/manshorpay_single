import 'package:afrapay/controllers/add_selling_price_controller.dart';
import 'package:afrapay/controllers/categories_controller.dart';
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

/// Create selling price: compact form with an inline commission-type selector.
/// All API calls and controller fields are kept from the original screen.
class CreateSellingPriceScreen extends StatefulWidget {
  const CreateSellingPriceScreen({super.key});

  @override
  State<CreateSellingPriceScreen> createState() =>
      _CreateSellingPriceScreenState();
}

class _CreateSellingPriceScreenState extends State<CreateSellingPriceScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final CategorisListController categorisListController =
      Get.find<CategorisListController>();
  final AddSellingPriceController addSellingPriceController = Get.put(
    AddSellingPriceController(),
  );
  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _soft =>
      _dark ? const Color(0xFF192D4C) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();
    // Preserve the lazy-loading behavior from the original implementation.
    if (serviceController.allservices.value.data?.services.isEmpty ?? true) {
      serviceController.fetchservices();
    }
    if (categorisListController
            .allcategorieslist
            .value
            .data
            ?.servicecategories
            ?.isEmpty ??
        true) {
      categorisListController.fetchcategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;
      final dark = _dark;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: _bg,
          systemNavigationBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          backgroundColor: _bg,
          resizeToAvoidBottomInset: true,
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
                    padding: const EdgeInsets.fromLTRB(17, 18, 17, 24),
                    children: [
                      _buildAmountField(),
                      const SizedBox(height: 22),
                      _fieldLabel(languagesController.tr('COMMISSION_TYPE')),
                      const SizedBox(height: 9),
                      _buildTypeSelector(),
                      const SizedBox(height: 22),
                      _fieldLabel(languagesController.tr('SERVICE')),
                      const SizedBox(height: 9),
                      _buildServiceSelector(),
                      const SizedBox(height: 27),
                      _buildCreateButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 12),
      decoration: BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          _headerAction(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              languagesController.tr('CREATE_SELLING_PRICE'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _headerAction(
            themeController.isDarkMode.value
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            themeController.toggleTheme,
          ),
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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, size: 20, color: _text),
        ),
      ),
    );
  }

  Widget _fieldLabel(String title) {
    return Text(
      title,
      style: TextStyle(
        color: _text,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // A single TextField surface: no outer painted input container and no
  // inherited filled background, preventing dark-mode rounded corner clipping.
  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(languagesController.tr('AMOUNT')),
        const SizedBox(height: 9),
        TextField(
          controller: addSellingPriceController.amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          scrollPadding: const EdgeInsets.only(bottom: 22),
          cursorColor: AppColors.primaryColor,
          style: TextStyle(
            color: _text,
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: .2,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: _surface,
            hintText: languagesController.tr('ENTER_AMOUNT'),
            hintStyle: TextStyle(
              color: _muted,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.payments_outlined,
                size: 22,
                color: AppColors.primaryColor,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 45),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Both original values (percentage/fixed) are still sent to the controller.
  // Inline selection saves a tap without adding an unnecessary dialog.
  Widget _buildTypeSelector() {
    return Obx(() {
      final current = addSellingPriceController.commissiontype.value;
      return Row(
        children: [
          Expanded(
            child: _typeButton(
              value: 'percentage',
              label: languagesController.tr('PERCENTAGE'),
              icon: Icons.percent_rounded,
              selected: current == 'percentage',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _typeButton(
              value: 'fixed',
              label: languagesController.tr('FIXED'),
              icon: Icons.price_change_outlined,
              selected: current == 'fixed',
            ),
          ),
        ],
      );
    });
  }

  Widget _typeButton({
    required String value,
    required String label,
    required IconData icon,
    required bool selected,
  }) {
    return Material(
      color: selected ? (_dark ? _soft : AppColors.primarySoft) : _surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          addSellingPriceController.commitype.value = label;
          addSellingPriceController.commissiontype.value = value;
        },
        child: AnimatedContainer(
          height: 55,
          duration: const Duration(milliseconds: 170),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primaryColor : _border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? AppColors.primaryLight : _muted,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? (_dark
                              ? AppColors.primaryLight
                              : AppColors.primaryColor)
                        : _text,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: AppColors.primaryColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSelector() {
    return Obx(() {
      final name = addSellingPriceController.serviceName.value;
      final category = addSellingPriceController.catName.value;
      final logo = addSellingPriceController.logolink.value;
      final selected =
          addSellingPriceController.serviceidcontroller.text.isNotEmpty;

      return Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _showServiceDialog,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 69),
            padding: const EdgeInsets.fromLTRB(12, 10, 11, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? AppColors.primaryColor.withOpacity(.40)
                    : _border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 43,
                  width: 43,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: _soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: selected && logo.isNotEmpty
                      ? Image.network(
                          logo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.widgets_outlined,
                            size: 21,
                            color: AppColors.primaryColor,
                          ),
                        )
                      : const Icon(
                          Icons.widgets_outlined,
                          size: 21,
                          color: AppColors.primaryColor,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selected && name.isNotEmpty
                            ? name
                            : languagesController.tr('SERVICE'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? _text : _muted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (selected && category.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 22,
                  color: _muted,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCreateButton() {
    return Obx(() {
      final loading = addSellingPriceController.isLoading.value;
      return SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : _createSellingPrice,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(.50),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: loading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      languagesController.tr('PLEASE_WAIT'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 19),
                    const SizedBox(width: 8),
                    Text(
                      languagesController.tr('CREATE_NOW'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  void _createSellingPrice() {
    // Original form validation and API invocation (unchanged).
    final hasAmount =
        addSellingPriceController.amountController.text.isNotEmpty;
    final hasCommissionType =
        addSellingPriceController.commissiontype.value.isNotEmpty;
    final hasService =
        addSellingPriceController.serviceidcontroller.text.isNotEmpty;

    if (hasAmount && hasCommissionType && hasService) {
      FocusManager.instance.primaryFocus?.unfocus();
      addSellingPriceController.createnow();
      return;
    }

    Fluttertoast.showToast(
      msg: languagesController.tr('FILL_DATA_CORRECTLY'),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16,
    );
  }

  void _showServiceDialog() {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ServiceBox(),
    );
  }
}

/// Compact service picker; keeps the public class used by the original screen.
class ServiceBox extends StatelessWidget {
  const ServiceBox({super.key});

  OnlyServiceController get serviceController =>
      Get.find<OnlyServiceController>();
  CategorisListController get categorisListController =>
      Get.find<CategorisListController>();
  AddSellingPriceController get addSellingPriceController =>
      Get.find<AddSellingPriceController>();
  LanguagesController get languagesController =>
      Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final soft = dark ? const Color(0xFF192D4C) : AppColors.primaryExtraLight;

    return Container(
      height: MediaQuery.of(context).size.height * .71,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        17,
        10,
        17,
        MediaQuery.of(context).padding.bottom + 14,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: border,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.grid_view_rounded,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  languagesController.tr('SERVICE'),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: muted),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Divider(height: 1, thickness: 1, color: border),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              final loading = serviceController.isLoading.value;
              final services =
                  serviceController.allservices.value.data?.services ?? [];

              if (loading && services.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                );
              }
              if (services.isEmpty) {
                return Center(
                  child: Text(
                    languagesController.tr('NO_DATA_FOUND'),
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                );
              }

              return ListView.separated(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const BouncingScrollPhysics(),
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 7),
                itemBuilder: (context, index) {
                  final data = services[index];
                  final logo = data.company?.companyLogo?.toString() ?? '';
                  final name = data.company?.companyName?.toString() ?? '';
                  final category = _categoryNameFor(
                    data.serviceCategoryId?.toString() ?? '',
                  );
                  final selected =
                      addSellingPriceController.serviceidcontroller.text ==
                      data.id.toString();

                  return Material(
                    color: selected ? soft : surface,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: () {
                        addSellingPriceController.serviceidcontroller.text =
                            data.id.toString();
                        addSellingPriceController.catName.value = category;
                        addSellingPriceController.logolink.value = logo;
                        addSellingPriceController.serviceName.value = name;
                        Navigator.pop(context);
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 65),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selected ? AppColors.primaryColor : border,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: soft,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: logo.isEmpty
                                  ? const Icon(
                                      Icons.business_outlined,
                                      color: AppColors.primaryColor,
                                      size: 22,
                                    )
                                  : Image.network(
                                      logo,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.business_outlined,
                                        color: AppColors.primaryColor,
                                        size: 22,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (category.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.chevron_right_rounded,
                              size: selected ? 20 : 21,
                              color: selected ? AppColors.primaryColor : muted,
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
