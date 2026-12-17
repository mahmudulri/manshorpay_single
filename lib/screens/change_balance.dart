import 'package:afrapay/controllers/change_balance_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Modern, compact Change Balance screen.
/// Existing BalanceController credit/debit API calls are preserved.
class ChangeBalance extends StatefulWidget {
  const ChangeBalance({super.key, this.subID});

  final String? subID;

  @override
  State<ChangeBalance> createState() => _ChangeBalanceState();
}

class _ChangeBalanceState extends State<ChangeBalance> {
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final BalanceController balanceController = Get.put(BalanceController());
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedType = 1; // 1: credit, 2: debit

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _pageColor =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _fieldBackground =>
      _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _secondary =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _selectionColor =>
      _selectedType == 1 ? AppColors.successColor : AppColors.errorColor;

  @override
  void initState() {
    super.initState();
    balanceController.status.value = 'credit';
  }

  @override
  Widget build(BuildContext context) {
    // Use the current theme so the status bar also adapts to dark mode.
    final dark = _dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _pageColor,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _pageColor,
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
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  children: [
                    _buildTypeSelector(),
                    const SizedBox(height: 16),
                    _buildAmountPanel(),
                    const SizedBox(height: 18),
                    _buildConfirmButton(),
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: _pageColor,
        border: Border(bottom: BorderSide(color: _border.withOpacity(0.75))),
      ),
      child: Row(
        children: [
          _headerAction(
            icon: Icons.arrow_back_rounded,
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NText(
              text: languagesController.tr('CHANGE_BALANCE'),
              color: _foreground,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => _headerAction(
              icon: themeController.isDarkMode.value
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              onTap: themeController.toggleTheme,
            ),
          ),
          const SizedBox(width: 7),
          _headerAction(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerAction({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: AppColors.primaryColor),
        ),
      ),
    );
  }

  // Not a second heading or an oversized gradient banner: just two compact
  // selectable account-operation tiles.
  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _typeTile(
            type: 1,
            title: languagesController.tr('CREDIT'),
            icon: Icons.south_west_rounded,
            color: AppColors.successColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _typeTile(
            type: 2,
            title: languagesController.tr('DEBIT'),
            icon: Icons.north_east_rounded,
            color: AppColors.errorColor,
          ),
        ),
      ],
    );
  }

  Widget _typeTile({
    required int type,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    final selected = _selectedType == type;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (_selectedType == type) return;
            setState(() {
              _selectedType = type;
              balanceController.status.value = type == 1 ? 'credit' : 'debit';
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 71,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected
                  ? color.withOpacity(_dark ? 0.15 : 0.08)
                  : _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? color.withOpacity(0.75) : _border,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: color.withOpacity(_dark ? 0.20 : 0.11),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 21, color: color),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: NText(
                    text: title,
                    color: _foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: color, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 17, 15, 18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _border),
        boxShadow: _dark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.035),
                  blurRadius: 22,
                  offset: const Offset(0, 7),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 19,
                decoration: BoxDecoration(
                  color: _selectionColor,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 9),
              NText(
                text: languagesController.tr('AMOUNT'),
                color: _foreground,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              const Spacer(),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: _secondary,
                size: 19,
              ),
            ],
          ),
          const SizedBox(height: 13),
          _buildAmountField(),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    final currency = box.read('currency_code')?.toString() ?? '';
    // Apply the fill and rounded border to the TextField itself, rather than
    // nesting a second differently-colored TextField in a rounded container.
    return TextField(
      controller: balanceController.amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      cursorColor: AppColors.primaryColor,
      scrollPadding: const EdgeInsets.only(bottom: 16),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: TextStyle(
        color: _foreground,
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: _fieldBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
        ),
        hintText: languagesController.tr('ENTER_AMOUNT'),
        hintStyle: TextStyle(
          fontSize: 14,
          color: _secondary,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(
          Icons.payments_outlined,
          color: AppColors.primaryColor.withOpacity(0.85),
          size: 21,
        ),
        suffixIcon: currency.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    currency,
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _border, width: 1.1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.primaryColor,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1.2),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Obx(() {
      final loading = balanceController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: loading ? null : _submitBalanceChange,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.50),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 17),
          ),
          child: loading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    NText(
                      text: languagesController.tr('PLEASE_WAIT'),
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NText(
                      text: languagesController.tr('CONFIRMATION'),
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ],
                ),
        ),
      );
    });
  }

  void _submitBalanceChange() {
    if (balanceController.amountController.text.trim().isEmpty ||
        balanceController.status.value.isEmpty) {
      Fluttertoast.showToast(
        msg: languagesController.tr('ENTER_AMOUNT'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    if (balanceController.status.value == 'credit') {
      balanceController.credit(widget.subID.toString());
    } else {
      balanceController.debit(widget.subID.toString());
    }
  }
}

/// Preserved public widget API, now theme-aware and without a nested fill.
class PasswordBox extends StatefulWidget {
  const PasswordBox({super.key, this.hintText});

  final String? hintText;

  @override
  State<PasswordBox> createState() => _PasswordBoxState();
}

class _PasswordBoxState extends State<PasswordBox> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final outline = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;

    return TextField(
      obscureText: _obscure,
      cursorColor: AppColors.primaryColor,
      style: TextStyle(color: foreground, fontSize: 14),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintText: widget.hintText,
        hintStyle: TextStyle(color: muted, fontSize: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.primaryColor,
            width: 1.5,
          ),
        ),
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: muted,
            size: 20,
          ),
        ),
      ),
    );
  }
}
