import 'package:afrapay/controllers/add_hawala_controller.dart';
import 'package:afrapay/controllers/branch_controller.dart';
import 'package:afrapay/controllers/conversation_controller.dart';
import 'package:afrapay/controllers/currency_controller.dart';
import 'package:afrapay/controllers/hawala_currency_controller.dart';
import 'package:afrapay/controllers/sign_in_controller.dart';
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

/// A compact Hawala form with the same GetX controllers and API flow.
class HawalaScreen extends StatefulWidget {
  const HawalaScreen({super.key});

  @override
  State<HawalaScreen> createState() => _HawalaScreenState();
}

class _HawalaScreenState extends State<HawalaScreen> {
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final AddHawalaController addHawalaController = Get.put(
    AddHawalaController(),
  );
  final SignInController signInController = Get.put(SignInController());
  final CurrencyController currencyController = Get.put(CurrencyController());
  final BranchController branchController = Get.put(BranchController());
  final HawalaCurrencyController hawalaCurrencyController = Get.put(
    HawalaCurrencyController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ConversationController conversationController = Get.put(
    ConversationController(),
  );
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _subText =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    _resetForm();
    hawalaCurrencyController.fetchcurrency();
    currencyController.fetchCurrencyList();
    branchController.fetchallbranch();
  }

  void _resetForm() {
    addHawalaController.amountController.clear();
    addHawalaController.currency.value = '';
    addHawalaController.finalAmount.value = '';
    conversationController.selectedCurrency.value = '';
    addHawalaController.senderNameController.clear();
    addHawalaController.receiverNameController.clear();
    addHawalaController.fatherNameController.clear();
    addHawalaController.idcardController.clear();
    addHawalaController.currencyID.value = '';
    addHawalaController.paidbyreceiver.value = '';
    addHawalaController.paidbysender.value = '';
    addHawalaController.branchId.value = '';
    addHawalaController.currency2.value = '';
    addHawalaController.branch.value = '';
    addHawalaController.selectedRate.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Reflect language/theme changes without changing form controller state.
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
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(17, 15, 17, 22),
                    children: [
                      _buildPeopleInputs(),
                      const SizedBox(height: 21),
                      _buildMoneyInputs(),
                      const SizedBox(height: 18),
                      _buildBranchInput(),
                      const SizedBox(height: 22),
                      _buildSubmitButton(),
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
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          _headerIcon(Icons.arrow_back_rounded, mypagecontroller.goBack),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              languagesController.tr('CREATE_HAWALA'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _headerIcon(
            themeController.isDarkMode.value
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            themeController.toggleTheme,
          ),
          const SizedBox(width: 7),
          _headerIcon(
            Icons.menu_rounded,
            () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, color: _accent, size: 21),
        ),
      ),
    );
  }

  // Sender and receiver are joined visually by a thin, unobtrusive rail.
  // No second CREATE_HAWALA heading or oversized hero card.
  Widget _buildPeopleInputs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _personField(
          label: languagesController.tr('SENDER_NAME'),
          controller: addHawalaController.senderNameController,
          icon: Icons.north_east_rounded,
          first: true,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 17),
          child: Container(height: 15, width: 1.5, color: _border),
        ),
        _personField(
          label: languagesController.tr('RECEIVER_NAME'),
          controller: addHawalaController.receiverNameController,
          icon: Icons.south_west_rounded,
          first: false,
        ),
      ],
    );
  }

  Widget _personField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool first,
  }) {
    final Color tint = first ? _accent : AppColors.successColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: tint.withOpacity(_dark ? 0.17 : 0.09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: tint),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(label),
              const SizedBox(height: 7),
              _textInput(controller: controller, hint: label),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoneyInputs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _label(languagesController.tr('HAWALA_AMOUNT')),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _label(languagesController.tr('CURRENCY')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _textInput(
                controller: addHawalaController.amountController,
                hint: languagesController.tr('ENTER_AMOUNT'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                formatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                onChanged: (_) => _recalculateFinalAmount(),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(flex: 2, child: _buildCurrencySelector()),
          ],
        ),
        const SizedBox(height: 12),
        _buildFinalAmount(),
      ],
    );
  }

  Widget _buildCurrencySelector() {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: _showCurrencyDialog,
        child: Container(
          height: 49,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Obx(() {
                  final value = addHawalaController.currency.value;
                  return Text(
                    value.isEmpty ? languagesController.tr('CURRENCY') : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: value.isEmpty ? _subText : _text,
                    ),
                  );
                }),
              ),
              Icon(Icons.expand_more_rounded, color: _accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinalAmount() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: _dark
            ? AppColors.primaryColor.withOpacity(0.17)
            : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withOpacity(0.14)),
      ),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 19,
              color: _accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languagesController.tr(
                    'FINAL_AMOUNT_DEDUCTED_FROM_YOUR_BALANCE',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.3,
                    color: _subText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Obx(() {
                  final value = addHawalaController.finalAmount.value;
                  final code = box.read('currency_code')?.toString() ?? '';
                  return Text(
                    '${value.isEmpty ? '0.00' : value} $code',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _accent,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(languagesController.tr('BRANCH')),
        const SizedBox(height: 8),
        Material(
          color: _surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: _showBranchDialog,
            child: Container(
              constraints: const BoxConstraints(minHeight: 49),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: _border),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 19, color: _accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(() {
                      final value = addHawalaController.branch.value;
                      return Text(
                        value.isEmpty
                            ? languagesController.tr('BRANCH')
                            : value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: value.isEmpty ? _subText : _text,
                        ),
                      );
                    }),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 21,
                    color: _accent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String label) {
    return Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: _text, fontSize: 12, fontWeight: FontWeight.w700),
    );
  }

  // A single filled TextField owns its border/background. Avoids nested
  // rounded containers and the clipped dark-mode corners.
  Widget _textInput({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? formatters,
    ValueChanged<String>? onChanged,
  }) {
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: color, width: 1),
    );

    return SizedBox(
      height: 49,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        onChanged: onChanged,
        cursorColor: _accent,
        scrollPadding: const EdgeInsets.only(bottom: 12),
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: _text,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          filled: true,
          fillColor: _surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 12,
          ),
          hintStyle: TextStyle(color: _subText, fontSize: 12.5),
          border: inputBorder(_border),
          enabledBorder: inputBorder(_border),
          focusedBorder: inputBorder(_accent),
          errorBorder: inputBorder(AppColors.errorColor),
          focusedErrorBorder: inputBorder(AppColors.errorColor),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = addHawalaController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: loading ? null : _submitHawala,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: _dark
                ? AppColors.darkBorder
                : AppColors.primaryColor.withOpacity(0.43),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: loading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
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
                    Text(
                      languagesController.tr('CONFIRM_AND_SUBMIT'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
        ),
      );
    });
  }

  // Original conversion logic: (entered amount / rate amount) * sell rate.
  void _recalculateFinalAmount() {
    final selected = addHawalaController.selectedRate.value;
    if (selected == null || addHawalaController.currency.value.isEmpty) {
      addHawalaController.finalAmount.value = '0.00';
      return;
    }
    final input = _toDouble(addHawalaController.amountController.text.trim());
    final rateAmount = _toDouble(selected.amount);
    final sellRate = _toDouble(selected.sellRate);
    final result = rateAmount > 0 && sellRate > 0
        ? (input / rateAmount) * sellRate
        : 0.0;
    addHawalaController.finalAmount.value = result.toStringAsFixed(2);
  }

  double _toDouble(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;

  Map<String, dynamic> _uniqueRates() {
    final List<dynamic> rates =
        (hawalaCurrencyController.hawalafilteredcurrency.value.data?.rates
            as List?) ??
        <dynamic>[];
    final Map<String, dynamic> uniqueByToId = {};
    for (final rate in rates) {
      final toId = ((rate?.toCurrency?.id) ?? '').toString();
      if (toId.isEmpty) continue;
      uniqueByToId.putIfAbsent(toId, () => rate);
    }
    return uniqueByToId;
  }

  // Pickers use one consistent bottom sheet; no extra search or filters.
  Future<void> _openPicker({
    required String title,
    required IconData icon,
    required Widget child,
  }) async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      isScrollControlled: true,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final screenHeight = MediaQuery.of(sheetContext).size.height;
        final double height = screenHeight * 0.63 > 450
            ? 450
            : screenHeight * 0.63;
        return SafeArea(
          top: false,
          bottom: false,
          child: SizedBox(
            height: height,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  height: 4,
                  width: 36,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 12, 12, 11),
                  child: Row(
                    children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(icon, size: 19, color: _accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: _subText,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: _border),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(15, 9, 15, 8),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pickerRow({
    required String title,
    required String detail,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _accent.withOpacity(_dark ? 0.17 : 0.065) : _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 53),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? _accent.withOpacity(0.6) : _border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _accent, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    if (detail.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5, color: _subText),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                Icon(Icons.check_circle_rounded, size: 20, color: _accent),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyDialog() {
    hawalaCurrencyController.fetchcurrency();
    _openPicker(
      title: languagesController.tr('CURRENCY'),
      icon: Icons.currency_exchange_rounded,
      child: Obx(() {
        if (hawalaCurrencyController.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: _accent));
        }
        final entries = _uniqueRates().entries.toList();
        if (entries.isEmpty) return _emptyPicker();
        return ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 7),
          itemBuilder: (itemContext, index) {
            final entry = entries[index];
            final rate = entry.value;
            final symbol = ((rate?.toCurrency?.symbol) ?? '').toString();
            final code = ((rate?.toCurrency?.code) ?? '').toString();
            final amount = (rate?.amount ?? '').toString();
            final sellRate = (rate?.sellRate ?? '').toString();
            final selected = addHawalaController.currencyID.value == entry.key;
            return _pickerRow(
              title: code.isEmpty ? symbol : '$code  $symbol',
              detail: '$amount / $sellRate',
              icon: Icons.payments_outlined,
              selected: selected,
              onTap: () {
                addHawalaController.currencyID.value = entry.key;
                addHawalaController.currency.value = symbol;
                addHawalaController.selectedRate.value = rate;
                _recalculateFinalAmount();
                Navigator.of(itemContext).pop();
              },
            );
          },
        );
      }),
    );
  }

  void _showBranchDialog() {
    _openPicker(
      title: languagesController.tr('BRANCH'),
      icon: Icons.location_on_outlined,
      child: Obx(() {
        if (branchController.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: _accent));
        }
        final branches =
            branchController.allbranch.value.data?.hawalabranches ?? [];
        if (branches.isEmpty) return _emptyPicker();
        return ListView.separated(
          itemCount: branches.length,
          separatorBuilder: (_, __) => const SizedBox(height: 7),
          itemBuilder: (itemContext, index) {
            final data = branches[index];
            final address = data.address?.toString() ?? '';
            return _pickerRow(
              title: data.name?.toString() ?? '',
              detail: address.trim().toLowerCase() == 'null' ? '' : address,
              icon: Icons.location_city_outlined,
              selected:
                  addHawalaController.branchId.value == data.id.toString(),
              onTap: () {
                addHawalaController.branch.value = data.name.toString();
                addHawalaController.branchId.value = data.id.toString();
                Navigator.of(itemContext).pop();
              },
            );
          },
        );
      }),
    );
  }

  Widget _emptyPicker() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, color: _subText, size: 39),
          const SizedBox(height: 9),
          Text(
            languagesController.tr('NO_DATA_FOUND'),
            style: TextStyle(color: _subText, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Future<void> _submitHawala() async {
    final hasSender = addHawalaController.senderNameController.text.isNotEmpty;
    final hasReceiver =
        addHawalaController.receiverNameController.text.isNotEmpty;
    final hasAmount = addHawalaController.amountController.text.isNotEmpty;
    final hasBranch = addHawalaController.branchId.value.isNotEmpty;
    final hasCurrency = addHawalaController.currencyID.value.isNotEmpty;

    if (!hasSender ||
        !hasReceiver ||
        !hasAmount ||
        !hasBranch ||
        !hasCurrency) {
      Fluttertoast.showToast(
        msg: languagesController.tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    final success = await addHawalaController.createhawala();
    if (success && mounted) {
      Get.find<Mypagecontroller>().goBack();
    }
  }
}
