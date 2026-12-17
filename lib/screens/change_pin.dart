import 'package:afrapay/controllers/change_pin_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final ChangePinController changePinController = Get.put(
    ChangePinController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _isDark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  @override
  Widget build(BuildContext context) {
    // Use the actual keyboard inset because this screen is nested in BaseScreen.
    // This prevents a second, large empty area above the keyboard.
    final double keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    final bool dark = _isDark;

    return Obx(() {
      // Rebuild all translated labels if the selected language changes.
      languagesController.selectedlan.value;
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
          // The keyboard inset is applied only once by AnimatedPadding below.
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            bottom: false,
            child: AnimatedPadding(
              padding: EdgeInsets.only(bottom: keyboardInset),
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOutCubic,
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                      children: [_buildPinForm()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          _headerAction(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              languagesController.tr('CHANGE_PIN'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _foreground,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final bool enabled = themeController.isDarkMode.value;
            return _headerAction(
              icon: enabled
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              tooltip: enabled ? 'Light mode' : 'Dark mode',
              onTap: themeController.toggleTheme,
            );
          }),
          const SizedBox(width: 7),
          _headerAction(
            icon: Icons.menu_rounded,
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 41,
            height: 41,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Icon(
              icon,
              size: 21,
              color: _isDark ? AppColors.primaryLight : AppColors.primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinForm() {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.09 : 0.035),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A compact security motif, without a second page title/banner.
            Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: _isDark
                        ? AppColors.primaryColor.withOpacity(0.20)
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      _progressLine(true),
                      const SizedBox(width: 5),
                      _progressLine(false),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '01 / 02',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _stepTitle('01', languagesController.tr('OLD_PIN')),
            const SizedBox(height: 9),
            ChangePinBox(
              hintText: languagesController.tr('ENTER_YOUR_OLD_PIN'),
              controller: changePinController.oldPinController,
              icon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 17),
            _stepTitle('02', languagesController.tr('NEW_PIN')),
            const SizedBox(height: 9),
            ChangePinBox(
              hintText: languagesController.tr('ENTER_YOUR_NEW_PIN'),
              controller: changePinController.newPinController,
              icon: Icons.password_rounded,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 22),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _progressLine(bool active) {
    return Expanded(
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primaryColor
              : (_isDark ? AppColors.darkBorder : AppColors.primarySoft),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _stepTitle(String number, String title) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _isDark
                ? AppColors.primaryColor.withOpacity(0.19)
                : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            number,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: _isDark ? AppColors.primaryLight : AppColors.primaryColor,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _foreground,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final bool loading = changePinController.isLoading.value;
      return SizedBox(
        height: 49,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : _changePin,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.5),
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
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
                    Flexible(
                      child: Text(
                        languagesController.tr('PLEASE_WAIT'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_reset_rounded, size: 19),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        languagesController.tr('CHANGE_NOW'),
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

  void _changePin() {
    if (changePinController.oldPinController.text.trim().isEmpty ||
        changePinController.newPinController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: languagesController.tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black87,
        textColor: Colors.white,
        fontSize: 14,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    // Keep the original controller/API exactly as before.
    changePinController.change();
  }
}

/// Shared PIN field retained under the original class name and API.
/// A single InputDecoration paints both the rounded background and border;
/// there is no second decorated container to clip the dark-mode corners.
class ChangePinBox extends StatefulWidget {
  const ChangePinBox({
    super.key,
    required this.hintText,
    required this.controller,
    required this.icon,
    this.textInputAction = TextInputAction.next,
  });

  final String hintText;
  final TextEditingController controller;
  final IconData icon;
  final TextInputAction textInputAction;

  @override
  State<ChangePinBox> createState() => _ChangePinBoxState();
}

class _ChangePinBoxState extends State<ChangePinBox> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = dark ? AppColors.darkText : AppColors.lightText;
    final Color muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final Color fillColor = dark
        ? AppColors.darkBackground
        : AppColors.primaryExtraLight;
    final Color borderColor = dark
        ? AppColors.darkBorder
        : AppColors.lightBorder;

    OutlineInputBorder outline(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return SizedBox(
      height: 53,
      child: TextField(
        controller: widget.controller,
        keyboardType: TextInputType.number,
        textInputAction: widget.textInputAction,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        obscureText: _obscure,
        obscuringCharacter: '•',
        autocorrect: false,
        enableSuggestions: false,
        scrollPadding: const EdgeInsets.only(bottom: 15),
        cursorColor: AppColors.primaryColor,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: _obscure ? 2.0 : 0.3,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          filled: true,
          fillColor: fillColor,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 14,
          ),
          hintStyle: TextStyle(
            color: muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          prefixIcon: Icon(
            widget.icon,
            color: dark ? AppColors.primaryLight : AppColors.primaryColor,
            size: 19,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 42,
          ),
          suffixIcon: IconButton(
            tooltip: _obscure ? 'Show PIN' : 'Hide PIN',
            splashRadius: 19,
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 19,
              color: muted,
            ),
          ),
          border: outline(borderColor, 1),
          enabledBorder: outline(borderColor, 1),
          focusedBorder: outline(AppColors.primaryColor, 1.5),
          errorBorder: outline(AppColors.errorColor, 1),
          focusedErrorBorder: outline(AppColors.errorColor, 1.5),
        ),
      ),
    );
  }
}
