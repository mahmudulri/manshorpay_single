import 'dart:io';

import 'package:afrapay/controllers/currency_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/utils/string.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/language_number_dialog.dart';
import 'package:afrapay/widgets/socialbuttonbox.dart';
import 'package:afrapay/widgets/support_contacts_sheet.dart';
import 'package:afrapay/widgets/app_social_links_sheet.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/country_list_controller.dart';
import '../controllers/district_controller.dart';
import '../controllers/province_controller.dart';
import '../controllers/sign_up_controller.dart';
import '../models/currency_model.dart';

/// Theme-aware, responsive ManshorPay registration page.
/// Keeps the existing SignUpController, data sources, upload actions,
/// validation, registration action, and contact workflows.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final CountryListController countryListController = Get.put(
    CountryListController(),
  );
  final ProvinceController provinceController = Get.put(ProvinceController());
  final DistrictController districtController = Get.put(DistrictController());
  final CurrencyController currencyController = Get.put(CurrencyController());
  final SignUpController signUpController = Get.put(SignUpController());
  final GetStorage box = GetStorage();

  String selectedCountry = '';
  String selectedProvince = '';
  String selectedDistrict = '';
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _isDark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _fieldBackground =>
      _isDark ? AppColors.darkBackground : AppColors.primaryExtraLight;
  Color get _accent =>
      _isDark ? AppColors.primaryLight : AppColors.primaryColor;
  String _tr(String key) => languagesController.tr(key);

  bool get isRtl {
    final direction = box.read('direction')?.toString().toLowerCase();
    return direction == 'rtl';
  }

  Alignment get fieldAlignment =>
      isRtl ? Alignment.centerRight : Alignment.centerLeft;
  TextAlign get fieldTextAlign => isRtl ? TextAlign.right : TextAlign.left;

  @override
  void initState() {
    super.initState();
    countryListController.fetchCountryData();
    districtController.fetchDistrict();
    provinceController.fetchProvince();
    currencyController.fetchCurrencyList();
  }

  // ------------------------------------------------------------
  // Language and theme controls (same design as Sign In Screen)
  // ------------------------------------------------------------
  void _showLanguageDialog() {
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (_) =>
          LanguageNumberDialog(languagesController: languagesController),
    );
  }

  Widget _buildTopBar(bool compact) {
    return Row(
      children: [
        Material(
          color: _surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(13),
            child: Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: _border),
              ),
              child: Icon(Icons.arrow_back_rounded, color: _foreground),
            ),
          ),
        ),
        SizedBox(width: compact ? 7 : 10),
        Expanded(
          child: Text(
            'ManshorPay',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _foreground,
              fontSize: compact ? 14 : 17,
              letterSpacing: -0.4,
              fontWeight: FontWeight.w800,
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

  // ------------------------------------------------------------
  // Header hero
  // ------------------------------------------------------------
  Widget _buildHero(bool compact) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight,
            AppColors.primaryColor,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(_isDark ? 0.13 : 0.18),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(right: -58, top: -62, child: _heroRing(205)),
            Positioned(right: 38, bottom: -82, child: _heroRing(152)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 17 : 22,
                vertical: compact ? 20 : 24,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            'MANSHORPAY',
                            style: TextStyle(
                              color: Colors.white,
                              letterSpacing: 1.6,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _tr('REGISTER'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 23 : 28,
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          _tr('PLEASE_ENTER_YOUR_INFORMATION'),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.86),
                            fontSize: compact ? 11.5 : 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: compact ? 64 : 82,
                    width: compact ? 64 : 82,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.25)),
                    ),
                    child: Image.asset(
                      'assets/icons/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroRing(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.09), width: 23),
      ),
    );
  }

  // ------------------------------------------------------------
  // Form sections and form elements
  // ------------------------------------------------------------
  Widget _sectionHeading({
    required int number,
    required IconData icon,
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Row(
        children: [
          Container(
            height: 39,
            width: 39,
            decoration: BoxDecoration(
              color: _isDark ? AppColors.darkBorder : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _accent, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _foreground,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            '${number.toString().padLeft(2, '0')} / 04',
            style: TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _formCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.07 : 0.025),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _fieldLabel(String label, {bool optional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Wrap(
        spacing: 5,
        runSpacing: 3,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: _foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (optional)
            Text(
              '(${_tr('OPTIONAL')})',
              style: TextStyle(color: _muted, fontSize: 11.5),
            ),
        ],
      ),
    );
  }

  Widget _authField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textAlign: fieldTextAlign,
      textInputAction: textInputAction,
      cursorColor: AppColors.primaryColor,
      style: TextStyle(
        color: _foreground,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: _muted, fontSize: 13),
        filled: true,
        fillColor: _fieldBackground,
        prefixIcon: Icon(icon, color: _accent, size: 20),
        suffixIcon: suffixIcon,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _border),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.primaryColor,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // Same field shape and colors as the sign-in text fields.
  // Individual DropdownButton widgets handle their own menu styles;
  // no additional DropdownButtonTheme widget is needed.
  Widget _dropdownWrapper({required Widget child}) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _fieldBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _dropdownIcon() {
    return Icon(Icons.keyboard_arrow_down_rounded, color: _accent, size: 23);
  }

  Widget _buildPersonalSection() {
    return _formCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            number: 1,
            icon: Icons.badge_outlined,
            title: _tr('FULL_NAME'),
          ),
          _fieldLabel(_tr('FULL_NAME')),
          _authField(
            controller: signUpController.resellerNameController,
            hintText: _tr('ENTER_YOUR_FULL_NAME'),
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('CONTACT_NAME')),
          _authField(
            controller: signUpController.contactNameController,
            hintText: _tr('ENTER_CONTACT_NAME'),
            icon: Icons.perm_contact_calendar_outlined,
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('PHONE_NUMBER')),
          _authField(
            controller: signUpController.phoneController,
            hintText: _tr('ENTER_PHONE_NUMBER'),
            icon: Icons.phone_iphone_rounded,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('EMAIL'), optional: true),
          _authField(
            controller: signUpController.emailController,
            hintText: _tr('EMAIL_ADDRESS'),
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return _formCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            number: 2,
            icon: Icons.public_rounded,
            title: _tr('COUNTRY_OF_RESIDENCE'),
          ),
          _fieldLabel(_tr('CURRENCY')),
          _currencyDropdown(),
          const SizedBox(height: 16),
          _fieldLabel(_tr('COUNTRY_OF_RESIDENCE')),
          _countryDropdown(),
          const SizedBox(height: 16),
          _fieldLabel(_tr('PROVINCE'), optional: true),
          _provinceDropdown(),
          const SizedBox(height: 16),
          _fieldLabel(_tr('DISTRICT'), optional: true),
          _districtDropdown(),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection() {
    return _formCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            number: 3,
            icon: Icons.verified_user_outlined,
            title: _tr('IDENTITY_ATTACHMENT'),
          ),
          _buildProfilePhoto(),
          const SizedBox(height: 22),
          _fieldLabel(_tr('IDENTITY_ATTACHMENT'), optional: true),
          Obx(
            () => _uploadBox(
              hasImage: signUpController.selectedIdentityPath.value.isNotEmpty,
              imagePath: signUpController.selectedIdentityPath.value,
              emptyText: _tr('TAP_TO_UPLOAD_IDENTITY_IMAGE'),
              onTap: () async {
                await signUpController.uploadIdentityAttachment();
                if (mounted) setState(() {});
              },
              onRemove: () {
                signUpController.selectedIdentityPath.value = '';
              },
            ),
          ),
          const SizedBox(height: 17),
          _fieldLabel(_tr('EXTRA_PROOF'), optional: true),
          Obx(
            () => _uploadBox(
              hasImage:
                  signUpController.selectedExtraProofPath.value.isNotEmpty,
              imagePath: signUpController.selectedExtraProofPath.value,
              emptyText: _tr('TAP_TO_UPLOAD_EXTRA_PROOF'),
              onTap: () async {
                await signUpController.uploadExtraOptionalProof();
                if (mounted) setState(() {});
              },
              onRemove: () {
                signUpController.selectedExtraProofPath.value = '';
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePhoto() {
    return Obx(() {
      final hasPhoto =
          signUpController.selectedImagePath.value.isNotEmpty &&
          signUpController.imageFile != null;
      return Material(
        color: _fieldBackground,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () async {
            await signUpController.uploadImage();
            if (mounted) setState(() {});
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                DottedBorder(
                  options: CircularDottedBorderOptions(
                    color: AppColors.primaryColor.withOpacity(0.55),
                    strokeWidth: 1.5,
                    dashPattern: const [5, 4],
                    padding: const EdgeInsets.all(3),
                  ),
                  child: Container(
                    height: 72,
                    width: 72,
                    decoration: BoxDecoration(
                      color: _surface,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: hasPhoto
                          ? Image.file(
                              signUpController.imageFile!,
                              fit: BoxFit.cover,
                              height: 72,
                              width: 72,
                            )
                          : Icon(
                              Icons.add_a_photo_outlined,
                              color: _accent,
                              size: 29,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tr('UPLOAD_PHOTO'),
                        style: TextStyle(
                          color: _foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'JPG / PNG',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(
                  hasPhoto
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: _accent,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSecuritySection() {
    return _formCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            number: 4,
            icon: Icons.lock_person_outlined,
            title: _tr('PASSWORD'),
          ),
          _fieldLabel(_tr('ENTER_YOUR_PIN'), optional: true),
          _authField(
            controller: signUpController.pinController,
            hintText: _tr('NEW_PIN'),
            icon: Icons.pin_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('CONFIRM_PIN'), optional: true),
          _authField(
            controller: signUpController.confirmPinController,
            hintText: _tr('CONFIRM_PIN'),
            icon: Icons.password_rounded,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('PASSWORD')),
          _authField(
            controller: signUpController.passwordController,
            hintText: _tr('PASSWORD'),
            icon: Icons.lock_outline_rounded,
            obscureText: !isPasswordVisible,
            suffixIcon: IconButton(
              tooltip: isPasswordVisible ? 'Hide password' : 'Show password',
              onPressed: () {
                setState(() => isPasswordVisible = !isPasswordVisible);
              },
              icon: Icon(
                isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _muted,
                size: 21,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _fieldLabel(_tr('CONFIRM_PASSWORD')),
          _authField(
            controller: signUpController.confirmPassController,
            hintText: _tr('CONFIRM_PASSWORD'),
            icon: Icons.lock_reset_outlined,
            obscureText: !isConfirmPasswordVisible,
            textInputAction: TextInputAction.done,
            suffixIcon: IconButton(
              tooltip: isConfirmPasswordVisible
                  ? 'Hide password'
                  : 'Show password',
              onPressed: () {
                setState(() {
                  isConfirmPasswordVisible = !isConfirmPasswordVisible;
                });
              },
              icon: Icon(
                isConfirmPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _muted,
                size: 21,
              ),
            ),
          ),
          const SizedBox(height: 23),
          _buildRegisterButton(),
          const SizedBox(height: 17),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              runSpacing: 3,
              children: [
                Text(
                  _tr('ALREADY_REGISTERED'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
                TextButton(
                  onPressed: () => Get.back(),
                  style: TextButton.styleFrom(
                    foregroundColor: _accent,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 34),
                  ),
                  child: Text(
                    _tr('LOGIN'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton() {
    return Obx(() {
      final loading = signUpController.isLoading.value;
      return SizedBox(
        height: 55,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : _registerNow,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.55),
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
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  loading ? _tr('PLEASE_WAIT') : _tr('REGISTER'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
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
    });
  }

  Future<void> _registerNow() async {
    FocusScope.of(context).unfocus();
    if (signUpController.isLoading.value) return;
    final error = signUpController.validateInputs();
    if (error != null) {
      Get.snackbar(
        _tr('INVALID_INPUT'),
        error,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: _surface,
        colorText: _foreground,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }
    await signUpController.registernow();
  }

  Widget _currencyDropdown() {
    return _dropdownWrapper(
      child: Obx(() {
        final List<Currency> currencies =
            currencyController.allcurrencylist.value.data?.currencies ??
            <Currency>[];
        final List<Currency> usable = currencies
            .where((currency) => currency.id != null)
            .toList();
        final String? selectedCurrencyId =
            signUpController.currencyId.value.isEmpty
            ? null
            : signUpController.currencyId.value;
        final bool selectedExists =
            selectedCurrencyId != null &&
            usable.any(
              (currency) => currency.id.toString() == selectedCurrencyId,
            );
        final String? currentValue = selectedExists ? selectedCurrencyId : null;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: _surface,
            icon: _dropdownIcon(),
            borderRadius: BorderRadius.circular(12),
            hint: Align(
              alignment: fieldAlignment,
              child: NText(
                text: languagesController.tr("CURRENCY"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: _muted,
                fontSize: 14,
                textAlign: fieldTextAlign,
              ),
            ),
            selectedItemBuilder: (context) {
              return usable.map<Widget>((currency) {
                return Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: _currencyName(currency),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                );
              }).toList();
            },
            items: usable.map<DropdownMenuItem<String>>((currency) {
              return DropdownMenuItem<String>(
                value: currency.id.toString(),
                child: Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: _currencyName(currency),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              signUpController.currencyId.value = value;
            },
          ),
        );
      }),
    );
  }

  String _currencyName(Currency currency) {
    final name = (currency.name ?? '').trim();
    final code = (currency.code ?? '').trim();
    final symbol = (currency.symbol ?? '').trim();
    if (name.isNotEmpty && code.isNotEmpty) {
      return "$name ($code)";
    }
    if (code.isNotEmpty && symbol.isNotEmpty) {
      return "$code ($symbol)";
    }
    if (code.isNotEmpty) {
      return code;
    }
    if (symbol.isNotEmpty) {
      return symbol;
    }
    return name;
  }

  /// ============================================================
  /// COUNTRY DROPDOWN
  /// ============================================================

  Widget _countryDropdown() {
    return _dropdownWrapper(
      child: Obx(() {
        final countries =
            countryListController.allcountryListData.value.data?.countries ??
            <dynamic>[];
        final String? selectedCountryId =
            signUpController.countryId.value.isEmpty
            ? null
            : signUpController.countryId.value;
        final bool selectedExists =
            selectedCountryId != null &&
            countries.any(
              (country) =>
                  ((country?.id) ?? '').toString() == selectedCountryId,
            );
        final String? currentValue = selectedExists ? selectedCountryId : null;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: _surface,
            borderRadius: BorderRadius.circular(12),
            icon: _dropdownIcon(),
            hint: Align(
              alignment: fieldAlignment,
              child: NText(
                text: languagesController.tr("COUNTRY_OF_RESIDENCE"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: _muted,
                fontSize: 14,
                textAlign: fieldTextAlign,
              ),
            ),
            selectedItemBuilder: (context) {
              return countries.map<Widget>((country) {
                final name = ((country?.countryName) ?? '').toString();
                return Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                );
              }).toList();
            },
            items: countries.map<DropdownMenuItem<String>>((country) {
              final id = ((country?.id) ?? '').toString();
              final name = ((country?.countryName) ?? '').toString();
              final flagUrl = ((country?.countryFlagImageUrl) ?? '').toString();
              return DropdownMenuItem<String>(
                value: id,
                child: Row(
                  children: [
                    if (flagUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          flagUrl,
                          height: 24,
                          width: 36,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox();
                          },
                        ),
                      ),
                    if (flagUrl.isNotEmpty) const SizedBox(width: 10),
                    Expanded(
                      child: NText(
                        text: name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        color: _foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        textAlign: fieldTextAlign,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              dynamic picked;
              for (final country in countries) {
                if (((country?.id) ?? '').toString() == value) {
                  picked = country;
                  break;
                }
              }
              signUpController.countryId.value = value;
              selectedCountry = ((picked?.countryName) ?? '').toString();
              setState(() {});
            },
          ),
        );
      }),
    );
  }

  /// ============================================================
  /// PROVINCE DROPDOWN
  /// ============================================================

  Widget _provinceDropdown() {
    return _dropdownWrapper(
      child: Obx(() {
        final provinces =
            provinceController.allprovincelist.value.data?.provinces ??
            <dynamic>[];
        final String? selectedProvinceId =
            signUpController.provinceId.value.isEmpty
            ? null
            : signUpController.provinceId.value;
        final bool selectedExists =
            selectedProvinceId != null &&
            provinces.any(
              (province) =>
                  ((province?.id) ?? '').toString() == selectedProvinceId,
            );
        final String? currentValue = selectedExists ? selectedProvinceId : null;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: _surface,
            borderRadius: BorderRadius.circular(12),
            icon: _dropdownIcon(),
            hint: Align(
              alignment: fieldAlignment,
              child: NText(
                text: languagesController.tr("PROVINCE"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: _muted,
                fontSize: 14,
                textAlign: fieldTextAlign,
              ),
            ),
            selectedItemBuilder: (context) {
              return provinces.map<Widget>((province) {
                final name = ((province?.provinceName) ?? '').toString();
                return Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                );
              }).toList();
            },
            items: provinces.map<DropdownMenuItem<String>>((province) {
              final id = ((province?.id) ?? '').toString();
              final name = ((province?.provinceName) ?? '').toString();
              return DropdownMenuItem<String>(
                value: id,
                child: Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              dynamic picked;
              for (final province in provinces) {
                if (((province?.id) ?? '').toString() == value) {
                  picked = province;
                  break;
                }
              }
              signUpController.provinceId.value = value;
              selectedProvince = ((picked?.provinceName) ?? '').toString();
              setState(() {});
            },
          ),
        );
      }),
    );
  }

  /// ============================================================
  /// DISTRICT DROPDOWN
  /// ============================================================

  Widget _districtDropdown() {
    return _dropdownWrapper(
      child: Obx(() {
        final districts =
            districtController.alldistrictList.value.data?.districts ??
            <dynamic>[];
        final String? selectedDistrictId =
            signUpController.districtID.value.isEmpty
            ? null
            : signUpController.districtID.value;
        final bool selectedExists =
            selectedDistrictId != null &&
            districts.any(
              (district) =>
                  ((district?.id) ?? '').toString() == selectedDistrictId,
            );
        final String? currentValue = selectedExists ? selectedDistrictId : null;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: _surface,
            borderRadius: BorderRadius.circular(12),
            icon: _dropdownIcon(),
            hint: Align(
              alignment: fieldAlignment,
              child: NText(
                text: languagesController.tr("DISTRICT"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: _muted,
                fontSize: 14,
                textAlign: fieldTextAlign,
              ),
            ),
            selectedItemBuilder: (context) {
              return districts.map<Widget>((district) {
                final name = ((district?.districtName) ?? '').toString();
                return Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                );
              }).toList();
            },
            items: districts.map<DropdownMenuItem<String>>((district) {
              final id = ((district?.id) ?? '').toString();
              final name = ((district?.districtName) ?? '').toString();
              return DropdownMenuItem<String>(
                value: id,
                child: Align(
                  alignment: fieldAlignment,
                  child: NText(
                    text: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: _foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: fieldTextAlign,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              dynamic picked;
              for (final district in districts) {
                if (((district?.id) ?? '').toString() == value) {
                  picked = district;
                  break;
                }
              }
              signUpController.districtID.value = value;
              selectedDistrict = ((picked?.districtName) ?? '').toString();
              setState(() {});
            },
          ),
        );
      }),
    );
  }

  // ------------------------------------------------------------
  // Document attachment card
  // ------------------------------------------------------------
  Widget _uploadBox({
    required bool hasImage,
    required String imagePath,
    required String emptyText,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        color: AppColors.primaryColor.withOpacity(_isDark ? 0.60 : 0.34),
        strokeWidth: 1.3,
        dashPattern: const [6, 4],
        radius: const Radius.circular(15),
        padding: const EdgeInsets.all(2),
      ),
      child: Material(
        color: _fieldBackground,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: hasImage ? 144 : 112,
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.file(
                          File(imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: _muted,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.black.withOpacity(0.75),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onRemove,
                            child: const SizedBox(
                              height: 36,
                              width: 36,
                              child: Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: _isDark
                                ? AppColors.darkBorder
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.cloud_upload_outlined,
                            color: _accent,
                            size: 23,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          emptyText,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // Footer and support buttons
  // ------------------------------------------------------------
  Widget _buildSupportArea(bool compact) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: () => SupportContactsSheet.show(context),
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

  Widget _supportButton({
    required String tooltip,
    required VoidCallback onTap,
    required Widget icon,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: 54,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _border),
            ),
            child: icon,
          ),
        ),
      ),
    );
  }

  void whatsapp() => _showContactNumberPicker(isWhatsApp: true);

  void _showContactNumberPicker({required bool isWhatsApp}) {
    FocusScope.of(context).unfocus();

    // No hardcoded count: the list automatically reflects AppString values.
    final numbers = AppString.phoneNumbers
        .where((number) => number.trim().isNotEmpty)
        .toList(growable: false);

    final Color actionColor = isWhatsApp
        ? const Color(0xFF25D366)
        : AppColors.primaryColor;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final dark = Theme.of(sheetContext).brightness == Brightness.dark;
        final sheetSurface = dark
            ? AppColors.darkSurface
            : AppColors.lightSurface;
        final textColor = dark ? AppColors.darkText : AppColors.lightText;
        final secondary = dark
            ? AppColors.darkSecondaryText
            : AppColors.lightSecondaryText;
        final tileColor = dark
            ? AppColors.darkBackground
            : AppColors.primaryExtraLight;
        final borderColor = dark ? AppColors.darkBorder : AppColors.lightBorder;

        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.82,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            22 + MediaQuery.of(sheetContext).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: sheetSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 44,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: actionColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FaIcon(
                      isWhatsApp
                          ? FontAwesomeIcons.whatsapp
                          : FontAwesomeIcons.phone,
                      size: 23,
                      color: actionColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isWhatsApp ? 'WhatsApp Support' : 'Call Support',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select a number to continue',
                          style: TextStyle(color: secondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: Icon(Icons.close_rounded, color: secondary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (numbers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  child: Text(
                    'No contact numbers available',
                    style: TextStyle(color: secondary),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: numbers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final number = numbers[index];
                      return Material(
                        color: tileColor,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            if (isWhatsApp) {
                              _openWhatsApp(number);
                            } else {
                              _makePhoneCall(number);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: actionColor.withOpacity(0.09),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${index + 1}'.padLeft(2, '0'),
                                    style: TextStyle(
                                      color: actionColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        number,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        isWhatsApp
                                            ? 'Tap to chat'
                                            : 'Tap to call',
                                        style: TextStyle(
                                          color: secondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 15,
                                  color: actionColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openWhatsApp(String number) async {
    final contact = number.replaceAll(RegExp(r'[^0-9]'), '');
    const message = 'Hi, I need some help';

    final appUrl = Uri(
      scheme: 'whatsapp',
      host: 'send',
      queryParameters: {'phone': contact, 'text': message},
    );
    final webUrl = Uri.https('wa.me', '/$contact', {'text': message});

    try {
      if (await launchUrl(appUrl, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (error) {
      debugPrint('WhatsApp app launch failed: $error');
    }

    try {
      if (await launchUrl(webUrl, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (error) {
      debugPrint('WhatsApp web launch failed: $error');
    }

    if (!mounted) return;
    Get.snackbar(
      'WhatsApp unavailable',
      'Unable to open WhatsApp. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: _surface,
      colorText: _foreground,
    );
  }

  Future<void> _makePhoneCall(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (error) {
      debugPrint('Phone call launch failed: $error');
    }

    if (!mounted) return;
    Get.snackbar(
      'Call unavailable',
      'No phone app is available to call this number.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: _surface,
      colorText: _foreground,
    );
  }

  // ------------------------------------------------------------
  // Complete screen
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final dark = _isDark;
    final background = dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: background,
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
                  final compact = constraints.maxWidth < 370;
                  final horizontalPadding = compact ? 14.0 : 20.0;
                  final bottomPadding =
                      MediaQuery.of(context).padding.bottom + 24.0;

                  // Rebuild labels when a new app language is selected.
                  return Obx(() {
                    languagesController.selectedlan.value;

                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        14,
                        horizontalPadding,
                        bottomPadding,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTopBar(compact),
                              SizedBox(height: compact ? 18 : 24),
                              _buildHero(compact),
                              const SizedBox(height: 17),
                              _buildPersonalSection(),
                              const SizedBox(height: 15),
                              _buildLocationSection(),
                              const SizedBox(height: 15),
                              _buildDocumentsSection(),
                              const SizedBox(height: 15),
                              _buildSecuritySection(),
                              const SizedBox(height: 25),
                              _buildSupportArea(compact),
                              const SizedBox(height: 12),
                            ],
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
    );
  }
}
