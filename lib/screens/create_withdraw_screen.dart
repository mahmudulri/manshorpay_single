import 'package:afrapay/controllers/create_withdraw_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Compact, light/dark-friendly withdrawal form.
/// All fields and the existing createBankWithdraw() flow are preserved.
class CreateWithdrawScreen extends StatelessWidget {
  CreateWithdrawScreen({super.key});

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final CreateWithdrawController createWithdrawController = Get.put(
    CreateWithdrawController(),
  );

  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();

  final ThemeController themeController = Get.find<ThemeController>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _tr(String key) => languagesController.tr(key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rebuild labels when the user changes the app language.
      languagesController.selectedlan.value;
      final dark = themeController.isDarkMode.value;
      final background = dark
          ? AppColors.darkBackground
          : AppColors.lightBackground;
      final foreground = dark ? AppColors.darkText : AppColors.lightText;
      final border = dark ? AppColors.darkBorder : AppColors.lightBorder;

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
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          backgroundColor: background,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(dark, border),
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    children: [
                      _buildAmountPanel(dark, foreground, border),
                      const SizedBox(height: 18),
                      _buildField(
                        label: _tr('ACCOUNT_NAME'),
                        controller:
                            createWithdrawController.accountNameController,
                        icon: Icons.person_outline_rounded,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('ACCOUNT_NUMBER'),
                        controller:
                            createWithdrawController.accountNumberController,
                        icon: Icons.numbers_rounded,
                        dark: dark,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('BANK_NAME'),
                        controller: createWithdrawController.bankNameController,
                        icon: Icons.account_balance_outlined,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('NOTES'),
                        controller: createWithdrawController.notesController,
                        icon: Icons.edit_note_rounded,
                        dark: dark,
                        optional: true,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 23),
                      _buildBankSectionHeading(foreground, border),
                      const SizedBox(height: 16),
                      _buildField(
                        label: _tr('BANK_NAME'),
                        controller:
                            createWithdrawController.bankDetailNameController,
                        icon: Icons.account_balance_rounded,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('ACCOUNT_HOLDER_NAME'),
                        controller:
                            createWithdrawController.bankHolderNameController,
                        icon: Icons.badge_outlined,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('ACCOUNT_NUMBER'),
                        controller: createWithdrawController
                            .bankAccountNumberController,
                        icon: Icons.credit_card_rounded,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('IBAN'),
                        controller: createWithdrawController.ibanController,
                        icon: Icons.tag_rounded,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('BRANCH'),
                        controller: createWithdrawController.branchController,
                        icon: Icons.location_on_outlined,
                        dark: dark,
                      ),
                      const SizedBox(height: 13),
                      _buildField(
                        label: _tr('SWIFT_CODE'),
                        controller:
                            createWithdrawController.swiftCodeController,
                        icon: Icons.language_rounded,
                        dark: dark,
                      ),
                      const SizedBox(height: 23),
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

  Widget _buildHeader(bool dark, Color border) {
    // Keep the header on the exact same background as the screen.
    // A separate darkSurface/lightSurface strip made the AppBar look detached.
    return Container(
      color: dark ? AppColors.darkBackground : AppColors.lightBackground,
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 8),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => mypagecontroller.goBack(),
            border: border,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              _tr('CREATE_NEW_WITHDRAW'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dark ? AppColors.darkText : AppColors.primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 7),
          _headerButton(
            icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            onTap: () => themeController.toggleTheme(),
            border: border,
          ),
          const SizedBox(width: 7),
          _headerButton(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            border: border,
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color border,
  }) {
    final dark = themeController.isDarkMode.value;
    return Material(
      color: dark ? AppColors.darkSurface : AppColors.primaryExtraLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Icon(
            icon,
            size: 21,
            color: dark ? AppColors.primaryLight : AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildAmountPanel(bool dark, Color foreground, Color border) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 29,
                width: 29,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(dark ? 0.22 : 0.09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 17,
                  color: dark ? AppColors.primaryLight : AppColors.primaryColor,
                ),
              ),
              const SizedBox(width: 9),
              Text(
                _tr('AMOUNT'),
                style: TextStyle(
                  color: foreground,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          _buildInput(
            controller: createWithdrawController.amountController,
            hint: _tr('AMOUNT'),
            icon: Icons.payments_outlined,
            dark: dark,
            emphasized: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    );
  }

  Widget _buildBankSectionHeading(Color foreground, Color border) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 9),
        Icon(
          Icons.account_balance_outlined,
          size: 20,
          color: AppColors.primaryColor,
        ),
        const SizedBox(width: 8),
        Text(
          _tr('BANK_DETAILS'),
          style: TextStyle(
            color: foreground,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Divider(height: 1, color: border)),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool dark,
    bool optional = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (optional) ...[
              const SizedBox(width: 6),
              Text(
                '(${_tr('OPTIONAL')})',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        _buildInput(
          controller: controller,
          hint: label,
          icon: icon,
          dark: dark,
          maxLines: maxLines,
          keyboardType: keyboardType,
        ),
      ],
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool dark,
    bool emphasized = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    final fill = dark ? AppColors.darkSurface : Colors.white;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;

    OutlineInputBorder borderShape(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    // A single InputDecoration owns BOTH the fill and border.
    // No external DecoratedBox/Container hides or clips the corners in dark mode.
    return TextField(
      controller: controller,
      // Multiline fields must use TextInputType.multiline when the action is newline.
      keyboardType: maxLines > 1
          ? TextInputType.multiline
          : (keyboardType ?? TextInputType.text),
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      maxLines: maxLines,
      scrollPadding: const EdgeInsets.only(bottom: 18),
      cursorColor: accent,
      style: TextStyle(
        color: foreground,
        fontSize: emphasized ? 18 : 13,
        fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: fill,
        hintText: hint,
        hintMaxLines: 1,
        hintStyle: TextStyle(
          color: muted,
          fontSize: emphasized ? 14 : 12.5,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(icon, color: accent, size: emphasized ? 21 : 18),
        prefixIconConstraints: const BoxConstraints(minWidth: 42),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 11,
          vertical: maxLines > 1 ? 12 : (emphasized ? 16 : 14),
        ),
        border: borderShape(border, 1),
        enabledBorder: borderShape(border, 1),
        focusedBorder: borderShape(accent, 1.4),
        disabledBorder: borderShape(border, 1),
        errorBorder: borderShape(AppColors.errorColor, 1),
        focusedErrorBorder: borderShape(AppColors.errorColor, 1.4),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = createWithdrawController.isLoading.value;
      return SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading
              ? null
              : () => createWithdrawController.createBankWithdraw(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.48),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          child: loading
              ? Row(
                  mainAxisSize: MainAxisSize.min,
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
                      _tr('PLEASE_WAIT'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _tr('CREATE_NOW'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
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
}
