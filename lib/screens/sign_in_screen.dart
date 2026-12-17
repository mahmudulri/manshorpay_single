import 'dart:io';

import 'package:afrapay/controllers/sign_in_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/screens/sign_up_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/language_number_dialog.dart';
import 'package:afrapay/widgets/app_social_links_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:afrapay/widgets/support_contacts_sheet.dart';

/// Redesigned sign-in screen: responsive, theme-aware, and compatible with
/// existing GetX login, language, registration and support flows.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final SignInController signInController = Get.find<SignInController>();
  final ThemeController themeController = Get.find<ThemeController>();

  bool isPasswordVisible = false;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _foreground => _isDark ? AppColors.darkText : AppColors.lightText;

  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _fieldBackground =>
      _isDark ? AppColors.darkBackground : AppColors.primaryExtraLight;

  // All localizable labels are resolved by LanguagesController.tr().
  // Add CONTACT_SUPPORT to the app's existing language dictionaries.

  // Keep the original Android back-to-exit behavior.
  Future<bool> showExitPopup() async {
    if (Platform.isAndroid) {
      await SystemChannels.platform.invokeMethod<void>('SystemNavigator.pop');
      return false;
    }
    return true;
  }

  Future<void> loginNow() async {
    FocusScope.of(context).unfocus();
    if (signInController.isLoading.value) return;

    if (signInController.usernameController.text.trim().isEmpty ||
        signInController.passwordController.text.trim().isEmpty) {
      Get.snackbar(
        'Oops!',
        'Fill the text fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: _surface,
        colorText: _foreground,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    // The existing controller remains responsible for authentication.
    await signInController.signIn();
  }

  void _openSupport() {
    SupportContactsSheet.show(
      context,
      languageCode: languagesController.selectedlan.value,
    );
  }

  void _showLanguageDialog() {
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          LanguageNumberDialog(languagesController: languagesController),
    );
  }

  // ------------------------------------------
  // Modern top bar: language and theme adjacent
  // ------------------------------------------
  Widget _buildTopBar(bool compact) {
    return Row(
      children: [
        Container(
          height: 42,
          width: 42,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: _border),
          ),
          child: Image.asset(
            'assets/icons/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.primaryColor,
            ),
          ),
        ),
        SizedBox(width: compact ? 7 : 10),
        Expanded(
          child: GestureDetector(
            onTap: _openSupport,
            child: Text(
              'ManshorPay',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _foreground,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 14 : 17,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        _buildLanguageButton(compact),
        const SizedBox(width: 8),
        _buildThemeButton(),
      ],
    );
  }

  Widget _buildLanguageButton(bool compact) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: _showLanguageDialog,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 43,
          padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 11),
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.language_rounded,
                size: 19,
                color: AppColors.primaryColor,
              ),
              const SizedBox(width: 6),
              Obx(
                () => ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: compact ? 42 : 58),
                  child: Text(
                    languagesController.selectedlan.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton() {
    return Obx(() {
      final isDarkMode = themeController.isDarkMode.value;
      return Material(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: () => themeController.toggleTheme(),
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 43,
            height: 43,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Tooltip(
              message: isDarkMode ? 'Light Mode' : 'Dark Mode',
              child: Icon(
                isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: AppColors.primaryColor,
                size: 21,
              ),
            ),
          ),
        ),
      );
    });
  }

  // ------------------------------------------
  // Login form
  // ------------------------------------------
  Widget _buildLoginCard(bool compact, {required bool tight}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 20,
        tight ? 15 : 20,
        compact ? 16 : 20,
        tight ? 14 : 19,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.08 : 0.025),
            blurRadius: 24,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languagesController.tr('LOGIN'),
            style: TextStyle(
              color: _foreground,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            languagesController.tr('PLEASE_ENTER_YOUR_INFORMATION'),
            style: TextStyle(color: _muted, fontSize: 12.5, height: 1.45),
          ),
          SizedBox(height: tight ? 14 : 20),
          _buildTextField(
            controller: signInController.usernameController,
            label: languagesController.tr('USERNAME'),
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            tight: tight,
          ),
          SizedBox(height: tight ? 10 : 14),
          _buildTextField(
            controller: signInController.passwordController,
            label: languagesController.tr('PASSWORD'),
            icon: Icons.lock_outline_rounded,
            obscureText: !isPasswordVisible,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            tight: tight,
            onSubmitted: (_) => loginNow(),
            suffix: IconButton(
              tooltip: isPasswordVisible ? 'Hide password' : 'Show password',
              onPressed: () => setState(() {
                isPasswordVisible = !isPasswordVisible;
              }),
              icon: Icon(
                isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _muted,
                size: 21,
              ),
            ),
          ),
          SizedBox(height: tight ? 9 : 13),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            runSpacing: 5,
            children: [
              Text(
                languagesController.tr('FORGOT_YOUR_PASSWORD'),
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: _openSupport,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    languagesController.tr('PASSWORD_RECOVERY'),
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tight ? 13 : 18),
          Obx(() {
            final loading = signInController.isLoading.value;
            return SizedBox(
              width: double.infinity,
              height: tight ? 48 : 52,
              child: ElevatedButton(
                onPressed: loading ? null : loginNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primaryColor.withOpacity(
                    0.55,
                  ),
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading) ...[
                      const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        loading
                            ? languagesController.tr('PLEASE_WAIT')
                            : languagesController.tr('LOGIN'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!loading) ...[
                      const SizedBox(width: 9),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ],
                ),
              ),
            );
          }),
          SizedBox(height: tight ? 12 : 17),
          Row(
            children: [
              Expanded(child: Divider(color: _border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  languagesController.tr('OR'),
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ),
              Expanded(child: Divider(color: _border)),
            ],
          ),
          SizedBox(height: tight ? 5 : 9),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Text(
                  languagesController.tr('HAVE_NOT_REGISTERED_YET'),
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
                TextButton(
                  onPressed: () => Get.to(() => const SignUpScreen()),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryColor,
                    minimumSize: Size(0, tight ? 30 : 34),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    languagesController.tr('REGISTER'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffix,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    ValueChanged<String>? onSubmitted,
    bool tight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _foreground,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted,
          cursorColor: AppColors.primaryColor,
          style: TextStyle(
            color: _foreground,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: label,
            hintStyle: TextStyle(color: _muted, fontSize: 13),
            isDense: true,
            filled: true,
            fillColor: _fieldBackground,
            prefixIcon: Icon(icon, color: _muted, size: 21),
            suffixIcon: suffix,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: tight ? 12 : 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1.5,
              ),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
          ),
        ),
      ],
    );
  }

  // Keep Contact Support and Social Media on the same row.
  // The social action remains available without a second section below it.
  Widget _buildSupportArea(bool compact) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: _openSupport,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                backgroundColor: _surface,
                side: BorderSide(color: _border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.support_agent_rounded, size: 21),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      languagesController.tr('CONTACT_SUPPORT'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 13),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: languagesController.tr('FIND_US_ON'),
          child: Material(
            color: _surface,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () => AppSocialLinksSheet.show(context),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _border),
                ),
                child: Image.asset(
                  'assets/icons/social-media.png',
                  width: 23,
                  height: 23,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.public_rounded,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark;
    final Color background = dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: background,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: WillPopScope(
        onWillPop: showExitPopup,
        child: Scaffold(
          backgroundColor: background,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: dark
                          ? [
                              AppColors.darkBackground,
                              AppColors.darkSurface,
                              AppColors.darkBackground,
                            ]
                          : [
                              AppColors.primaryExtraLight,
                              AppColors.lightBackground,
                              AppColors.lightBackground,
                            ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = MediaQuery.of(context).size.width < 370;
                    // Reduce vertical spacing on shorter screens while keeping
                    // scrolling available for the keyboard and accessibility.
                    final tight = constraints.maxHeight < 740;
                    final horizontalPadding = compact ? 14.0 : 20.0;
                    final bottomPadding =
                        MediaQuery.of(context).padding.bottom +
                        (tight ? 12.0 : 18.0);

                    // Rebuild translated labels when selected language changes.
                    return Obx(() {
                      languagesController.selectedlan.value;
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          tight ? 9 : 12,
                          horizontalPadding,
                          bottomPadding,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                constraints.maxHeight -
                                (tight ? 9 : 12) -
                                bottomPadding,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 480),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildTopBar(compact),
                                  SizedBox(height: tight ? 12 : 20),
                                  _buildLoginCard(compact, tight: tight),
                                  SizedBox(height: tight ? 12 : 17),
                                  _buildSupportArea(compact),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
