import 'package:afrapay/controllers/sub_reseller_password_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class SetPassword extends StatefulWidget {
  const SetPassword({super.key, this.subID});

  final String? subID;

  @override
  State<SetPassword> createState() => _SetPasswordState();
}

class _SetPasswordState extends State<SetPassword> {
  final SubresellerPassController passwordController = Get.put(
    SubresellerPassController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _isDark ? AppColors.darkText : AppColors.lightText;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent =>
      _isDark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    // Keep the original behavior: clear both fields when the page opens.
    passwordController.newpassController.clear();
    passwordController.confirmpassController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final systemOverlay = SystemUiOverlayStyle(
      statusBarColor: _background,
      statusBarIconBrightness: _isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: _isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemOverlay,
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [_buildPasswordForm()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => mypagecontroller.goBack(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NText(
              text: languagesController.tr('SET_PASSWORD'),
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 21, color: _accent),
        ),
      ),
    );
  }

  Widget _buildPasswordForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 16, 15, 16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(languagesController.tr('NEW_PASSWORD')),
          const SizedBox(height: 7),
          PasswordBox(
            controller: passwordController.newpassController,
            hintText: languagesController.tr('ENTER_NEW_PASSWORD'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _fieldLabel(languagesController.tr('CONFIRM_PASSWORD')),
          const SizedBox(height: 7),
          PasswordBox(
            controller: passwordController.confirmpassController,
            hintText: languagesController.tr('ENTER_CONFIRM_PASSWORD'),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 20),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _fieldLabel(String value) {
    return NText(
      text: value,
      color: _text,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = passwordController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 49,
        child: ElevatedButton(
          onPressed: loading ? null : _submitPassword,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.65),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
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
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: NText(
                        text: languagesController.tr('PLEASE_WAIT'),
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : NText(
                  text: languagesController.tr('CONFIRMATION'),
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
        ),
      );
    });
  }

  void _submitPassword() {
    final newPassword = passwordController.newpassController.text.trim();
    final confirmPassword = passwordController.confirmpassController.text
        .trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showToast(languagesController.tr('FILL_DATA_CORRECTLY'));
      return;
    }

    if (newPassword != confirmPassword) {
      _showToast(languagesController.tr('PASSWORD_NOT_MATCHED'));
      return;
    }

    // Preserve the existing controller method and sub-reseller ID contract.
    passwordController.change(widget.subID.toString());
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16,
    );
  }
}

// Public API preserved: other screens can still use PasswordBox(
//   hintText: ..., controller: ...).
class PasswordBox extends StatefulWidget {
  const PasswordBox({
    super.key,
    this.hintText,
    this.controller,
    this.textInputAction = TextInputAction.next,
  });

  final String? hintText;
  final TextEditingController? controller;
  final TextInputAction textInputAction;

  @override
  State<PasswordBox> createState() => _PasswordBoxState();
}

class _PasswordBoxState extends State<PasswordBox> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = isDark ? AppColors.primaryLight : AppColors.primaryColor;

    final borderShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: border),
    );
    final focusedShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: accent, width: 1.4),
    );

    // Only InputDecoration paints the field: no white Container behind it,
    // and no competing outer border or layered background in dark mode.
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      maxLines: 1,
      enableSuggestions: false,
      autocorrect: false,
      cursorColor: accent,
      style: TextStyle(
        color: text,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: surface,
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: muted,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        prefixIcon: Icon(Icons.lock_outline_rounded, size: 19, color: accent),
        suffixIcon: IconButton(
          splashRadius: 21,
          tooltip: _obscureText ? 'Show password' : 'Hide password',
          icon: Icon(
            _obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: muted,
            size: 20,
          ),
          onPressed: () => setState(() => _obscureText = !_obscureText),
        ),
        border: borderShape,
        enabledBorder: borderShape,
        focusedBorder: focusedShape,
      ),
      onSubmitted: (_) {
        if (widget.textInputAction == TextInputAction.done) {
          FocusScope.of(context).unfocus();
        } else {
          FocusScope.of(context).nextFocus();
        }
      },
    );
  }
}
