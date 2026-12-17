import 'package:afrapay/controllers/categories_controller.dart';
import 'package:afrapay/controllers/delete_selling_price_controller.dart';
import 'package:afrapay/controllers/only_service_controller.dart';
import 'package:afrapay/controllers/selling_price_controller.dart';
import 'package:afrapay/controllers/update_selling_price_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/screens/create_selling_price_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

/// Selling prices: compact, theme-aware list with the original CRUD flow.
/// Original controller methods and backend field names are preserved.
class SellingPriceScreen extends StatefulWidget {
  const SellingPriceScreen({super.key});

  @override
  State<SellingPriceScreen> createState() => _SellingPriceScreenState();
}

class _SellingPriceScreenState extends State<SellingPriceScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final SellingPriceController sellingPriceController = Get.put(
    SellingPriceController(),
  );
  final UpdateSellingPriceController updateSellingPriceController = Get.put(
    UpdateSellingPriceController(),
  );
  final CategorisListController categorisListController =
      Get.find<CategorisListController>();
  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _soft =>
      _dark ? const Color(0xFF1C304E) : AppColors.primaryExtraLight;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);

  @override
  void initState() {
    super.initState();
    categorisListController.fetchcategories();
    sellingPriceController.fetchpriceData();
    serviceController.fetchservices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    sellingPriceController.fetchpriceData();
    serviceController.fetchservices();
    categorisListController.fetchcategories();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;
      final background = _background;
      final dark = _dark;
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: background,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: background,
          systemNavigationBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          backgroundColor: background,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 10),
                _buildControlBar(),
                const SizedBox(height: 10),
                Expanded(child: _buildPricingList()),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 9, 15, 9),
      decoration: BoxDecoration(
        color: _background,
        border: Border(bottom: BorderSide(color: _border.withOpacity(0.6))),
      ),
      child: Row(
        children: [
          _headerButton(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              _tr('SELLING_PRICE'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _foreground,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 7),
          _headerButton(
            themeController.isDarkMode.value
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            themeController.toggleTheme,
          ),
          const SizedBox(width: 7),
          _headerButton(
            Icons.menu_rounded,
            () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 39,
          width: 39,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, color: _foreground, size: 20),
        ),
      ),
    );
  }

  Widget _buildControlBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                textInputAction: TextInputAction.search,
                cursorColor: _accent,
                style: TextStyle(color: _foreground, fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: _surface,
                  hintText: _tr('SEARCH'),
                  hintStyle: TextStyle(color: _muted, fontSize: 12.5),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: _muted,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: _muted,
                          ),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: _outline(_border),
                  enabledBorder: _outline(_border),
                  focusedBorder: _outline(_accent, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          _primaryButton(
            label: _tr('CREATE_NEW'),
            icon: Icons.add_rounded,
            onTap: () => mypagecontroller.changePage(
              CreateSellingPriceScreen(),
              isMainPage: false,
            ),
            height: 46,
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _primaryButton({
    required String label,
    required VoidCallback onTap,
    IconData? icon,
    double height = 46,
  }) {
    return Material(
      color: AppColors.primaryColor,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: Colors.white),
                  const SizedBox(width: 4),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 112),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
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

  Widget _buildPricingList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Obx(() {
        final loading =
            sellingPriceController.isLoading.value ||
            serviceController.isLoading.value;
        final allPrices =
            sellingPriceController.allpricelist.value.data?.pricings ?? [];
        if (loading && allPrices.isEmpty) {
          return Center(child: CircularProgressIndicator(color: _accent));
        }

        final prices = allPrices.where((item) {
          if (_query.isEmpty) return true;
          final service = _findServiceById(item.serviceId?.toString() ?? '');
          final categoryId =
              item.service?.serviceCategoryId?.toString() ??
              service?.serviceCategoryId?.toString() ??
              '';
          final category = _findCategoryName(categoryId);
          final values = [
            service?.company?.companyName,
            service?.company?.companyLogo,
            category,
            item.amount,
            item.commissionType,
            item.serviceId,
          ].map((v) => v?.toString().toLowerCase() ?? '').join(' ');
          return values.contains(_query);
        }).toList();

        if (prices.isEmpty) return _emptyState();
        return RefreshIndicator(
          color: _accent,
          onRefresh: _refresh,
          child: ListView.separated(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: 24, top: 2),
            itemCount: prices.length + (loading ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index >= prices.length) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: CircularProgressIndicator(color: _accent),
                  ),
                );
              }
              return _buildPricingCard(prices[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _emptyState() {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: _accent,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 88),
          Icon(Icons.sell_outlined, size: 40, color: _muted),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _tr('NO_DATA_FOUND'),
              style: TextStyle(color: _muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(dynamic data) {
    final service = _findServiceById(data.serviceId?.toString() ?? '');
    final companyName = service?.company?.companyName?.toString() ?? '';
    final logo = service?.company?.companyLogo?.toString() ?? '';
    final categoryId =
        data.service?.serviceCategoryId?.toString() ??
        service?.serviceCategoryId?.toString() ??
        '';
    final category = _findCategoryName(categoryId);
    final isPercent =
        data.commissionType?.toString().toLowerCase() == 'percentage';
    final typeLabel = _tr(isPercent ? 'PERCENTAGE' : 'FIXED');

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 7, 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          _companyLogo(logo, size: 43),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  companyName.isNotEmpty ? companyName : _tr('SERVICE'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _foreground,
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (category.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _muted, fontSize: 10.5),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 7,
                  runSpacing: 3,
                  children: [
                    Text(
                      data.amount?.toString() ?? '',
                      style: TextStyle(
                        color: _accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          color: _accent,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            children: [
              _cardAction(
                Icons.edit_outlined,
                _accent,
                () => _prepareEdit(data),
              ),
              const SizedBox(height: 7),
              _cardAction(
                Icons.delete_outline_rounded,
                AppColors.errorColor,
                () => _showDeleteDialog(data.id?.toString() ?? ''),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _companyLogo(String url, {double size = 43}) {
    final imageOk = url.trim().isNotEmpty && url.trim().toLowerCase() != 'null';
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border.withOpacity(0.5)),
      ),
      child: imageOk
          ? Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.business_outlined, color: _accent, size: 21),
            )
          : Icon(Icons.business_outlined, color: _accent, size: 21),
    );
  }

  Widget _cardAction(IconData icon, Color accent, VoidCallback onTap) {
    return Material(
      color: _soft,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: accent),
        ),
      ),
    );
  }

  dynamic _findServiceById(String id) {
    try {
      final services = serviceController.allservices.value.data?.services ?? [];
      for (final service in services) {
        if (service.id?.toString() == id) return service;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String _findCategoryName(String id) {
    try {
      final categories =
          categorisListController
              .allcategorieslist
              .value
              .data
              ?.servicecategories ??
          [];
      for (final category in categories) {
        if (category.id?.toString() == id) {
          return category.categoryName?.toString() ?? '';
        }
      }
    } catch (_) {
      return '';
    }
    return '';
  }

  /// Populate *every* edit controller field before opening the dialog.
  /// The original screen populated only amount, which could leave stale
  /// commission type or service from a previous edit.
  void _prepareEdit(dynamic data) {
    final serviceId = data.serviceId?.toString() ?? '';
    final service = _findServiceById(serviceId);
    final commissionValue = data.commissionType?.toString().toLowerCase() ?? '';
    final categoryId =
        data.service?.serviceCategoryId?.toString() ??
        service?.serviceCategoryId?.toString() ??
        '';

    updateSellingPriceController.amountController.text =
        data.amount?.toString() ?? '';
    updateSellingPriceController.commissiontype.value = commissionValue;
    updateSellingPriceController.commitype.value =
        commissionValue == 'percentage'
        ? _tr('PERCENTAGE')
        : commissionValue == 'fixed'
        ? _tr('FIXED')
        : '';
    updateSellingPriceController.serviceidcontroller.text = serviceId;
    updateSellingPriceController.catName.value = _findCategoryName(categoryId);
    updateSellingPriceController.logolink.value =
        service?.company?.companyLogo?.toString() ?? '';
    updateSellingPriceController.serviceName.value =
        service?.company?.companyName?.toString() ?? '';
    _showUpdateDialog(data.id?.toString() ?? '');
  }

  void _showUpdateDialog(String priceId) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 19, vertical: 20),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(dialogContext).size.height * 0.82,
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.edit_note_rounded, color: _accent, size: 24),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        _tr('SELLING_PRICE'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _foreground,
                        ),
                      ),
                    ),
                    _dialogClose(dialogContext),
                  ],
                ),
                const SizedBox(height: 17),
                _fieldLabel(_tr('AMOUNT')),
                const SizedBox(height: 7),
                TextField(
                  controller: updateSellingPriceController.amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  scrollPadding: const EdgeInsets.only(bottom: 22),
                  cursorColor: _accent,
                  style: TextStyle(
                    color: _foreground,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: _fieldDecoration(
                    hint: _tr('ENTER_AMOUNT'),
                    icon: Icons.payments_outlined,
                  ),
                ),
                const SizedBox(height: 16),
                _fieldLabel(_tr('COMMISSION_TYPE')),
                const SizedBox(height: 8),
                Obx(() {
                  final selected =
                      updateSellingPriceController.commissiontype.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _commissionOption(
                          'percentage',
                          _tr('PERCENTAGE'),
                          selected,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _commissionOption(
                          'fixed',
                          _tr('FIXED'),
                          selected,
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 16),
                _fieldLabel(_tr('SERVICE')),
                const SizedBox(height: 8),
                Material(
                  color: _soft,
                  borderRadius: BorderRadius.circular(13),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => showDialog<void>(
                      context: dialogContext,
                      builder: (_) => Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 34,
                        ),
                        child: UpdateServiceBox(),
                      ),
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 58),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: _border),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Obx(() {
                        final name =
                            updateSellingPriceController.serviceName.value;
                        final category =
                            updateSellingPriceController.catName.value;
                        final logo =
                            updateSellingPriceController.logolink.value;
                        return Row(
                          children: [
                            _companyLogo(logo, size: 38),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name.isEmpty ? _tr('SERVICE') : name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: name.isEmpty
                                          ? _muted
                                          : _foreground,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (category.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: _accent,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 19),
                Obx(() {
                  final saving = updateSellingPriceController.isLoading.value;
                  return SizedBox(
                    width: double.infinity,
                    child: _primaryButton(
                      label: saving ? _tr('PLEASE_WAIT') : _tr('UPDATE_NOW'),
                      icon: saving ? null : Icons.check_rounded,
                      onTap: saving ? () {} : () => _submitUpdate(priceId),
                      height: 47,
                    ),
                  );
                }),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) => Text(
    label,
    style: TextStyle(
      color: _foreground,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
    ),
  );

  InputDecoration _fieldDecoration({required String hint, IconData? icon}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: _surface,
      hintText: hint,
      hintStyle: TextStyle(color: _muted, fontSize: 13),
      prefixIcon: icon == null ? null : Icon(icon, color: _accent, size: 19),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: _outline(_border),
      enabledBorder: _outline(_border),
      focusedBorder: _outline(_accent, width: 1.5),
    );
  }

  Widget _commissionOption(String value, String label, String selected) {
    final active = selected == value;
    return Material(
      color: active ? _soft : _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          updateSellingPriceController.commissiontype.value = value;
          updateSellingPriceController.commitype.value = label;
        },
        child: Container(
          alignment: Alignment.center,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? _accent : _border,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? _accent : _foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogClose(BuildContext dialogContext) {
    return IconButton(
      onPressed: () => Navigator.pop(dialogContext),
      icon: Icon(Icons.close_rounded, size: 20, color: _muted),
      constraints: const BoxConstraints(minHeight: 34, minWidth: 34),
      padding: EdgeInsets.zero,
    );
  }

  void _submitUpdate(String priceId) {
    if (updateSellingPriceController.amountController.text.trim().isEmpty ||
        updateSellingPriceController.commissiontype.value.trim().isEmpty ||
        updateSellingPriceController.serviceidcontroller.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: _tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }
    updateSellingPriceController.updatenow(priceId);
  }

  void _showDeleteDialog(String priceId) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: DeleteDialog(priceID: priceId),
      ),
    );
  }
}

/// Keep the public class name used by the original screen.
class DeleteDialog extends StatelessWidget {
  DeleteDialog({super.key, required this.priceID});

  final String priceID;
  final DeleteSellingPriceController controller = Get.put(
    DeleteSellingPriceController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.errorColor.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.errorColor,
              size: 27,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            languagesController.tr('DO_YOU_WANT_TO_DELETE'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Obx(() {
                  final loading = controller.isLoading.value;
                  return Material(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.errorColor,
                    child: InkWell(
                      onTap: loading
                          ? null
                          : () {
                              controller.deleteprice(priceID);
                              Navigator.pop(context);
                            },
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: 45,
                        child: Center(
                          child: Text(
                            languagesController.tr(
                              loading ? 'PLEASE_WAIT' : 'YES',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Material(
                  color: dark
                      ? const Color(0xFF20324E)
                      : AppColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      height: 45,
                      child: Center(
                        child: Text(
                          languagesController.tr('NO'),
                          style: TextStyle(
                            color: text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Service picker used by Edit. Preserves all original controller assignments.
class UpdateServiceBox extends StatelessWidget {
  UpdateServiceBox({super.key});

  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );
  final CategorisListController categorisListController =
      Get.find<CategorisListController>();
  final UpdateSellingPriceController updateSellingPriceController = Get.put(
    UpdateSellingPriceController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  String _categoryNameFor(String categoryId) {
    try {
      final categories =
          categorisListController
              .allcategorieslist
              .value
              .data
              ?.servicecategories ??
          [];
      for (final cat in categories) {
        if (cat.id?.toString() == categoryId) {
          return cat.categoryName?.toString() ?? '';
        }
      }
    } catch (_) {
      return '';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final soft = dark ? const Color(0xFF1C304E) : AppColors.primaryExtraLight;
    final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * .74,
      ),
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  languagesController.tr('SERVICE'),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: muted, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (serviceController.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: accent));
              }
              final services =
                  serviceController.allservices.value.data?.services ?? [];
              if (services.isEmpty) {
                return Center(
                  child: Text(
                    languagesController.tr('NO_DATA_FOUND'),
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                );
              }
              return GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: services.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.87,
                ),
                itemBuilder: (context, index) {
                  final service = services[index];
                  final category = _categoryNameFor(
                    service.serviceCategoryId?.toString() ?? '',
                  );
                  final url = service.company?.companyLogo?.toString() ?? '';
                  final hasLogo =
                      url.trim().isNotEmpty && url.toLowerCase() != 'null';
                  return Material(
                    color: soft,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: () {
                        updateSellingPriceController.serviceidcontroller.text =
                            service.id.toString();
                        updateSellingPriceController.catName.value = category;
                        updateSellingPriceController.logolink.value = url;
                        updateSellingPriceController.serviceName.value =
                            service.company?.companyName?.toString() ?? '';
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          border: Border.all(color: border),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 43,
                              width: 43,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: hasLogo
                                  ? Image.network(
                                      url,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.business_outlined,
                                        color: accent,
                                        size: 22,
                                      ),
                                    )
                                  : Icon(
                                      Icons.business_outlined,
                                      color: accent,
                                      size: 22,
                                    ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              service.company?.companyName?.toString() ?? '',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: foreground,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (category.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                category,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: muted, fontSize: 9),
                              ),
                            ],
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
}
