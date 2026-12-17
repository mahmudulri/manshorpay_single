import 'package:afrapay/controllers/change_password_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

/// Compact, theme-aware password update form.
/// All API calls and TextEditingControllers remain in ChangePasswordController.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final ChangePasswordController changePasswordController = Get.put(
    ChangePasswordController(),
  );

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();

  final ThemeController themeController = Get.find<ThemeController>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  Color get _page =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;

  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;

  @override
  Widget build(BuildContext context) {
    final dark = _dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _page,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _page,
        body: SafeArea(
          bottom: false,
          child: Obx(() {
            // Refresh localized labels when the selected language changes.
            languagesController.selectedlan.value;

            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildSecureMark(),
                              const SizedBox(height: 22),
                              _buildForm(),
                              const SizedBox(height: 20),
                              _buildSubmitButton(),
                              const SizedBox(height: 14),
                              _buildFooterMark(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      child: Row(
        children: [
          _headerIcon(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              languagesController.tr('CHANGE_PASSWORD'),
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
          const SizedBox(width: 10),
          Obx(() {
            final isDarkMode = themeController.isDarkMode.value;
            return _headerIcon(
              icon: isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              tooltip: 'Toggle theme',
              onTap: themeController.toggleTheme,
            );
          }),
          const SizedBox(width: 7),
          _headerIcon(
            icon: Icons.menu_rounded,
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Tooltip(
          message: tooltip,
          child: Container(
            height: 41,
            width: 41,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 21),
          ),
        ),
      ),
    );
  }

  /// Small shield ornament only: avoids repeating the screen's title
  /// inside a large banner as in the previous layout.
  Widget _buildSecureMark() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Container(
            height: 49,
            width: 49,
            decoration: BoxDecoration(
              color: _dark
                  ? AppColors.primaryColor.withOpacity(0.20)
                  : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.shield_outlined,
              color: _dark ? AppColors.primaryLight : AppColors.primaryColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Row(
              children: [
                _miniDash(true),
                const SizedBox(width: 5),
                _miniDash(false),
                const SizedBox(width: 5),
                _miniDash(false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniDash(bool highlighted) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 4,
      width: highlighted ? 40 : 20,
      decoration: BoxDecoration(
        color: highlighted
            ? (_dark ? AppColors.primaryLight : AppColors.primaryColor)
            : _border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 17, 15, 17),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_dark ? 0.10 : 0.035),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _passwordStep(
            number: '01',
            label: languagesController.tr('CURRENT_PASSWORD'),
            controller: changePasswordController.currentpassController,
            icon: Icons.lock_outline_rounded,
            inputAction: TextInputAction.next,
          ),
          _stepDivider(),
          _passwordStep(
            number: '02',
            label: languagesController.tr('NEW_PASSWORD'),
            controller: changePasswordController.newpassController,
            icon: Icons.key_rounded,
            inputAction: TextInputAction.next,
          ),
          _stepDivider(),
          _passwordStep(
            number: '03',
            label: languagesController.tr('CONFIRM_NEW_PASSWORD'),
            controller: changePasswordController.confirmpassController,
            icon: Icons.verified_user_outlined,
            inputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  Widget _passwordStep({
    required String number,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required TextInputAction inputAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 30,
          width: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _dark
                ? AppColors.primaryColor.withOpacity(0.20)
                : AppColors.primaryExtraLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primaryColor.withOpacity(0.10)),
          ),
          child: Text(
            number,
            style: TextStyle(
              color: _dark ? AppColors.primaryLight : AppColors.primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5, bottom: 9),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _text,
                  ),
                ),
              ),
              PasswordFieldBox(
                hintText: label,
                controller: controller,
                icon: icon,
                textInputAction: inputAction,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepDivider() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(41, 15, 0, 15),
      child: Divider(height: 1, thickness: 1, color: _border),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = changePasswordController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 49,
        child: ElevatedButton(
          onPressed: loading ? null : _changePassword,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.55),
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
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
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      languagesController.tr('PLEASE_WAIT'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      languagesController.tr('CHANGE_NOW'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(Icons.arrow_forward_rounded, size: 19),
                  ],
                ),
        ),
      );
    });
  }

  Widget _buildFooterMark() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded, size: 14, color: _muted),
        const SizedBox(width: 7),
        Text(
          '••••••••',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.3,
            color: _muted,
          ),
        ),
      ],
    );
  }

  void _changePassword() {
    final current = changePasswordController.currentpassController.text.trim();
    final next = changePasswordController.newpassController.text.trim();
    final confirmation = changePasswordController.confirmpassController.text
        .trim();

    if (current.isEmpty || next.isEmpty || confirmation.isEmpty) {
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

    FocusScope.of(context).unfocus();
    changePasswordController.change();
  }
}

/// Kept as a public widget so any existing screen referencing it will still
/// compile. There is exactly ONE decorated TextField (not a decorated outer
/// Container + another filled inner TextField), which fixes dark corner cuts.
class PasswordFieldBox extends StatefulWidget {
  const PasswordFieldBox({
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
  State<PasswordFieldBox> createState() => _PasswordFieldBoxState();
}

class _PasswordFieldBoxState extends State<PasswordFieldBox> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final fill = dark ? AppColors.darkBackground : AppColors.primaryExtraLight;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;

    OutlineInputBorder inputBorder(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      enableSuggestions: false,
      autocorrect: false,
      cursorColor: AppColors.primaryColor,
      textInputAction: widget.textInputAction,
      scrollPadding: const EdgeInsets.only(bottom: 14),
      onSubmitted: (_) {
        if (widget.textInputAction == TextInputAction.done) {
          FocusScope.of(context).unfocus();
        } else {
          FocusScope.of(context).nextFocus();
        }
      },
      style: TextStyle(
        color: foreground,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintMaxLines: 1,
        isDense: true,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 11,
        ),
        border: inputBorder(border, 1),
        enabledBorder: inputBorder(border, 1),
        focusedBorder: inputBorder(AppColors.primaryColor, 1.5),
        disabledBorder: inputBorder(border, 1),
        errorBorder: inputBorder(AppColors.errorColor, 1),
        focusedErrorBorder: inputBorder(AppColors.errorColor, 1.5),
        hintStyle: TextStyle(color: muted, fontSize: 12.5),
        prefixIcon: Icon(
          widget.icon,
          size: 18,
          color: dark ? AppColors.primaryLight : AppColors.primaryColor,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 41,
          minHeight: 42,
        ),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscureText = !_obscureText),
          icon: Icon(
            _obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 19,
            color: muted,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 41, minHeight: 42),
          splashRadius: 19,
          tooltip: _obscureText ? 'Show password' : 'Hide password',
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 41,
          minHeight: 42,
        ),
      ),
    );
  }
}
