import 'dart:io';

import 'package:afrapay/controllers/add_payment_controller.dart';
import 'package:afrapay/controllers/currency_controller.dart';
import 'package:afrapay/controllers/payment_method_controller.dart';
import 'package:afrapay/controllers/payment_type_controller.dart';
import 'package:afrapay/controllers/sign_in_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/models/payment_method_model.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

/// A compact, modern receipt form. All payment controller/API calls are kept.
class CreatePaymentsScreen extends StatefulWidget {
  const CreatePaymentsScreen({super.key});

  @override
  State<CreatePaymentsScreen> createState() => _CreatePaymentsScreenState();
}

class _CreatePaymentsScreenState extends State<CreatePaymentsScreen> {
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final SignInController signInController = Get.put(SignInController());
  final CurrencyController currencyController = Get.put(CurrencyController());
  final PaymentMethodController paymentMethodController = Get.put(
    PaymentMethodController(),
  );
  final PaymentTypeController paymentTypeController = Get.put(
    PaymentTypeController(),
  );
  final AddPaymentController addPaymentController = Get.put(
    AddPaymentController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late Rx<DateTime?> mydate;
  final RxString selectedMethod = ''.obs;
  final RxString selectedType = ''.obs;
  final RxString selectedcurrency = ''.obs;

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : Colors.white;
  Color get _field => _dark ? const Color(0xFF192843) : const Color(0xFFF5F8FE);
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    mydate = Rx<DateTime?>(now);
    addPaymentController.selectedDate.value = DateFormat(
      'yyyy-MM-dd',
    ).format(now);
    paymentMethodController.fetchmethods();
    currencyController.fetchCurrencyList();
    paymentTypeController.fetchtypes();
    selectedcurrency.value = (box.read('currency_code') ?? '').toString();
    addPaymentController.currencyID.value = (box.read('countryID') ?? '')
        .toString();
  }

  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: mydate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (dialogContext, child) {
        return Theme(
          data: Theme.of(dialogContext).copyWith(
            colorScheme: Theme.of(
              dialogContext,
            ).colorScheme.copyWith(primary: AppColors.primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    mydate.value = picked;
    addPaymentController.selectedDate.value = DateFormat(
      'yyyy-MM-dd',
    ).format(picked);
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
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
                    children: [
                      _buildPaymentMethodSelector(),
                      const SizedBox(height: 20),
                      _buildAmountSection(),
                      const SizedBox(height: 18),
                      _line(),
                      const SizedBox(height: 18),
                      _buildInfoSection(),
                      const SizedBox(height: 18),
                      _line(),
                      const SizedBox(height: 18),
                      _buildImageSection(),
                      const SizedBox(height: 22),
                      _buildSubmitButton(),
                      const SizedBox(height: 8),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: _background,
        border: Border(bottom: BorderSide(color: _border.withOpacity(.8))),
      ),
      child: Row(
        children: [
          _headerAction(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              languagesController.tr('ADD_NEW_RECEIPT'),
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
            _dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            themeController.toggleTheme,
          ),
          const SizedBox(width: 8),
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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, size: 20, color: _accent),
        ),
      ),
    );
  }

  Widget _line() =>
      Divider(height: 1, thickness: 1, color: _border.withOpacity(.9));

  Widget _label(String text, {String? note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (note != null) ...[
            const SizedBox(width: 5),
            Text('($note)', style: TextStyle(color: _muted, fontSize: 10.5)),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint, {
    Widget? prefix,
    Widget? suffix,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: _border, width: 1),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: _muted,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
      ),
      isDense: true,
      filled: true,
      fillColor: _field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      prefixIcon: prefix,
      suffixIcon: suffix,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: _accent, width: 1.5),
      ),
    );
  }

  Widget _textInput({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
    Widget? prefix,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      maxLines: maxLines,
      scrollPadding: const EdgeInsets.only(bottom: 20),
      cursorColor: _accent,
      style: TextStyle(
        color: _text,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDecoration(hint, prefix: prefix),
    );
  }

  Widget _selectBox({
    required String text,
    required bool hasValue,
    required VoidCallback onTap,
    required IconData icon,
    bool prominent = false,
  }) {
    return Material(
      color: prominent ? _surface : _field,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: prominent ? 64 : 49,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: prominent ? _accent.withOpacity(.32) : _border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: prominent ? 38 : 29,
                height: prominent ? 38 : 29,
                decoration: BoxDecoration(
                  color: _accent.withOpacity(.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: prominent ? 20 : 17, color: _accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: hasValue ? _text : _muted,
                    fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 21, color: _accent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(languagesController.tr('PAYMENT_METHOD')),
        Obx(
          () => _selectBox(
            text: selectedMethod.value.isEmpty
                ? languagesController.tr('PAYMENT_METHOD')
                : selectedMethod.value,
            hasValue: selectedMethod.value.isNotEmpty,
            onTap: showPaymentMethodBottomSheet,
            icon: Icons.account_balance_wallet_outlined,
            prominent: true,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(flex: 5, child: _label(languagesController.tr('AMOUNT'))),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: _label(languagesController.tr('CURRENCY')),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _textInput(
                controller: addPaymentController.amountController,
                hint: languagesController.tr('AMOUNT'),
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                formatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                prefix: Icon(Icons.payments_outlined, size: 19, color: _accent),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Obx(
                () => _selectBox(
                  text: selectedcurrency.value.isEmpty
                      ? languagesController.tr('CURRENCY')
                      : selectedcurrency.value,
                  hasValue: selectedcurrency.value.isNotEmpty,
                  onTap: _showCurrencyDialog,
                  icon: Icons.currency_exchange_outlined,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(languagesController.tr('PAYMENT_DATE')),
        Obx(
          () => _selectBox(
            text: addPaymentController.selectedDate.value,
            hasValue: addPaymentController.selectedDate.value.isNotEmpty,
            icon: Icons.calendar_month_outlined,
            onTap: () => pickStartDate(context),
          ),
        ),
        const SizedBox(height: 14),
        _label(languagesController.tr('TRACKING_CODE')),
        _textInput(
          controller: addPaymentController.trackingCodeController,
          hint: languagesController.tr('TRACKING_CODE'),
          prefix: Icon(Icons.numbers_rounded, color: _accent, size: 19),
        ),
        const SizedBox(height: 14),
        _label(languagesController.tr('PAYMENT_TYPE')),
        Obx(
          () => _selectBox(
            text: selectedType.value.isEmpty
                ? languagesController.tr('PAYMENT_TYPE')
                : selectedType.value,
            hasValue: selectedType.value.isNotEmpty,
            icon: Icons.category_outlined,
            onTap: _showPaymentTypeDialog,
          ),
        ),
        const SizedBox(height: 14),
        _label(
          languagesController.tr('NOTES'),
          note: languagesController.tr('OPTIONAL'),
        ),
        _textInput(
          controller: addPaymentController.noteController,
          hint: languagesController.tr('NOTES'),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(languagesController.tr('UPLOAD_IMAGES')),
        const SizedBox(height: 2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              buildImageUploaderBox(
                context,
                languagesController.tr('IMAGE_ONE'),
                addPaymentController.paymentImagePath,
                () => addPaymentController.pickImage('payment'),
              ),
              const SizedBox(width: 9),
              buildImageUploaderBox(
                context,
                languagesController.tr('IMAGE_TOW'),
                addPaymentController.extraImage1Path,
                () => addPaymentController.pickImage('extra1'),
              ),
              const SizedBox(width: 9),
              buildImageUploaderBox(
                context,
                languagesController.tr('IMAGE_THREE'),
                addPaymentController.extraImage2Path,
                () => addPaymentController.pickImage('extra2'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = addPaymentController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 49,
        child: ElevatedButton(
          onPressed: loading ? null : _submitPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _muted.withOpacity(.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            elevation: 0,
          ),
          child: loading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 17,
                      width: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      languagesController.tr('PLEASE_WAIT'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      languagesController.tr('ADD_NOW'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  void _submitPayment() {
    final invalid =
        addPaymentController.payment_method_id.value.isEmpty ||
        addPaymentController.amountController.text.isEmpty ||
        addPaymentController.currencyID.value.isEmpty ||
        addPaymentController.selectedDate.value.isEmpty ||
        addPaymentController.trackingCodeController.text.isEmpty;
    if (invalid) {
      Fluttertoast.showToast(
        msg: languagesController.tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }
    addPaymentController.addNow();
  }

  void _showCurrencyDialog() {
    _showOptionsSheet(
      title: languagesController.tr('CURRENCY'),
      icon: Icons.currency_exchange_outlined,
      content: Obx(() {
        if (currencyController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final currencies =
            currencyController.allcurrencylist.value.data?.currencies ?? [];
        if (currencies.isEmpty) return _emptyState();
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: currencies.length,
          separatorBuilder: (_, __) => const SizedBox(height: 7),
          itemBuilder: (ctx, index) {
            final data = currencies[index];
            return _optionTile(
              label: data.code?.toString() ?? '',
              leading: data.symbol?.toString() ?? '',
              selected:
                  addPaymentController.currencyID.value == data.id.toString(),
              onTap: () {
                addPaymentController.currencyID.value = data.id.toString();
                selectedcurrency.value = data.code?.toString() ?? '';
                Navigator.pop(ctx);
              },
            );
          },
        );
      }),
    );
  }

  void _showPaymentTypeDialog() {
    _showOptionsSheet(
      title: languagesController.tr('PAYMENT_TYPE'),
      icon: Icons.category_outlined,
      content: Obx(() {
        if (paymentTypeController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final types =
            paymentTypeController.alltypes.value.data?.paymentTypes ?? [];
        if (types.isEmpty) return _emptyState();
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: types.length,
          separatorBuilder: (_, __) => const SizedBox(height: 7),
          itemBuilder: (ctx, index) {
            final data = types[index];
            return _optionTile(
              label: data.name?.toString() ?? '',
              leading: '•',
              selected:
                  addPaymentController.payment_type_id.value ==
                  data.id.toString(),
              onTap: () {
                addPaymentController.payment_type_id.value = data.id.toString();
                selectedType.value = data.name?.toString() ?? '';
                Navigator.pop(ctx);
              },
            );
          },
        );
      }),
    );
  }

  Widget _emptyState() => Center(
    child: Text(
      languagesController.tr('NO_DATA_FOUND'),
      style: TextStyle(color: _muted, fontSize: 13),
    ),
  );

  Widget _optionTile({
    required String label,
    required String leading,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _accent.withOpacity(.09) : _field,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? _accent : _border),
          ),
          child: Row(
            children: [
              Container(
                height: 31,
                constraints: const BoxConstraints(minWidth: 31),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  leading,
                  style: TextStyle(
                    color: _accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: _accent, size: 19),
            ],
          ),
        ),
      ),
    );
  }

  void _showOptionsSheet({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .58,
        child: Column(
          children: [
            _sheetTitle(title, icon, ctx),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _sheetTitle(String title, IconData icon, BuildContext sheetContext) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 13),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: _accent.withOpacity(.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: _accent),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(sheetContext),
            icon: Icon(Icons.close_rounded, color: _muted, size: 20),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  /// Keeps the original selection-then-Continue flow, but removes redundant
  /// tabs/filters from inside the payment method picker.
  void showPaymentMethodBottomSheet() {
    final RxString temporarySelectedId =
        addPaymentController.payment_method_id.value.obs;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * .76,
        child: Column(
          children: [
            _sheetTitle(
              languagesController.tr('PAYMENT_METHOD'),
              Icons.account_balance_wallet_outlined,
              sheetContext,
            ),
            Expanded(
              child: Obx(() {
                if (paymentMethodController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                final List<PaymentMethod> allMethods =
                    paymentMethodController
                        .allmethods
                        .value
                        .data
                        ?.paymentMethods ??
                    <PaymentMethod>[];
                if (allMethods.isEmpty) return _emptyState();
                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 3, 14, 10),
                  itemCount: allMethods.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                  itemBuilder: (_, index) {
                    final data = allMethods[index];
                    return Obx(
                      () => PaymentMethodSelectionCard(
                        paymentMethod: data,
                        isSelected:
                            temporarySelectedId.value == data.id?.toString(),
                        onTap: () => temporarySelectedId.value =
                            data.id?.toString() ?? '',
                      ),
                    );
                  },
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 15),
              child: Obx(() {
                final loading = paymentMethodController.isLoading.value;
                final id = temporarySelectedId.value;
                return SizedBox(
                  height: 47,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading || id.isEmpty
                        ? null
                        : () {
                            final List<PaymentMethod> methods =
                                paymentMethodController
                                    .allmethods
                                    .value
                                    .data
                                    ?.paymentMethods ??
                                <PaymentMethod>[];
                            PaymentMethod? picked;
                            for (final method in methods) {
                              if (method.id?.toString() == id) {
                                picked = method;
                                break;
                              }
                            }
                            if (picked == null) return;
                            addPaymentController.payment_method_id.value =
                                picked.id?.toString() ?? '';
                            selectedMethod.value = picked.methodName ?? '';
                            Navigator.pop(sheetContext);
                          },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps the same public helper signature used by the original screen.
Widget buildImageUploaderBox(
  BuildContext context,
  String label,
  RxString imagePath,
  VoidCallback onPick,
) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;
  final fill = dark ? AppColors.darkSurface : Colors.white;
  final muted = dark
      ? AppColors.darkSecondaryText
      : AppColors.lightSecondaryText;
  final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
  return Obx(
    () => SizedBox(
      width: 116,
      height: 105,
      child: Stack(
        children: [
          Material(
            color: fill,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: onPick,
              child: Container(
                width: 116,
                height: 105,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: border),
                ),
                child: imagePath.value.isNotEmpty
                    ? Image.file(
                        File(imagePath.value),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Icon(Icons.broken_image_outlined, color: accent),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: accent,
                            size: 27,
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (imagePath.value.isNotEmpty)
            Positioned(
              top: 5,
              right: 5,
              child: Material(
                color: Colors.black.withOpacity(.68),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => imagePath.value = '',
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Payment-method details remain visible (image, bank, account, IBAN, copy).
class PaymentMethodSelectionCard extends StatelessWidget {
  const PaymentMethodSelectionCard({
    super.key,
    required this.paymentMethod,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentMethod paymentMethod;
  final bool isSelected;
  final VoidCallback onTap;

  bool _hasValue(String? value) {
    final text = value?.trim() ?? '';
    return text.isNotEmpty && text.toLowerCase() != 'null' && text != '.';
  }

  String _getPrimaryNumber() {
    if (_hasValue(paymentMethod.accountNumber)) {
      return paymentMethod.accountNumber!.trim();
    }
    if (_hasValue(paymentMethod.cardNumber)) {
      return paymentMethod.cardNumber!.trim();
    }
    if (_hasValue(paymentMethod.accountHolderName)) {
      return paymentMethod.accountHolderName!.trim();
    }
    return '';
  }

  bool _shouldShowShebaWarning() {
    if (!_hasValue(paymentMethod.shebaNumber)) return false;
    final sheba = paymentMethod.shebaNumber!.trim();
    return sheba != paymentMethod.accountNumber?.trim() &&
        sheba != paymentMethod.cardNumber?.trim();
  }

  bool _hasUsableImage() {
    final image = paymentMethod.accountImage?.trim() ?? '';
    final uri = Uri.tryParse(image);
    if (uri == null ||
        !uri.hasScheme ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.pathSegments.isEmpty)
      return false;
    return uri.pathSegments.last.trim().contains('.');
  }

  Future<void> _copyValue(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    Fluttertoast.showToast(
      msg: 'Copied',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final surface = dark ? AppColors.darkSurface : Colors.white;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final primaryNumber = _getPrimaryNumber();
    return Material(
      color: isSelected ? accent.withOpacity(.075) : surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? accent : border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: accent.withOpacity(.08),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: _hasUsableImage()
                    ? Image.network(
                        paymentMethod.accountImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.account_balance_wallet_outlined,
                          color: accent,
                        ),
                      )
                    : Icon(
                        Icons.account_balance_wallet_outlined,
                        color: accent,
                        size: 23,
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paymentMethod.methodName ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_hasValue(paymentMethod.bankName)) ...[
                      const SizedBox(height: 3),
                      Text(
                        paymentMethod.bankName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (_hasValue(paymentMethod.accountHolderName)) ...[
                      const SizedBox(height: 4),
                      Text(
                        paymentMethod.accountHolderName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                    if (primaryNumber.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              primaryNumber,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: text,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _copyValue(primaryNumber),
                            constraints: const BoxConstraints(
                              minHeight: 29,
                              minWidth: 29,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: accent,
                            ),
                            tooltip: 'Copy',
                          ),
                        ],
                      ),
                    ],
                    if (_shouldShowShebaWarning()) ...[
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.warningColor,
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              paymentMethod.shebaNumber!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: muted, fontSize: 10.5),
                            ),
                          ),
                        ],
                      ),
                    ] else if (_hasValue(paymentMethod.accountDetails)) ...[
                      const SizedBox(height: 5),
                      Text(
                        paymentMethod.accountDetails!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 10.5),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 21,
                color: isSelected ? accent : muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
