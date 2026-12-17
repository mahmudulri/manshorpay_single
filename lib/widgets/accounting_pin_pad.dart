import 'package:afrapay/accounting/accounting_base.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/verify_pin_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Keep the original public language-controller reference available.
final LanguagesController languagesController = Get.find<LanguagesController>();

/// Accounting access keypad.
///
/// The PIN remains local to the sheet and is never displayed as plain text.
/// Verification and navigation still use the original application controllers.
class AccountingPinPad {
  static void show(BuildContext context) {
    final VerifyPinController verifyPinController =
        Get.isRegistered<VerifyPinController>()
        ? Get.find<VerifyPinController>()
        : Get.put(VerifyPinController());

    String enteredNumber = '';
    bool isSubmitting = false;

    verifyPinController.clearError();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.48),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, updateSheet) {
            void addNumber(String number) {
              if (isSubmitting ||
                  verifyPinController.isLoading.value ||
                  enteredNumber.length >= 4) {
                return;
              }
              verifyPinController.clearError();
              updateSheet(() => enteredNumber += number);
            }

            void removeNumber() {
              if (isSubmitting || verifyPinController.isLoading.value) return;
              verifyPinController.clearError();
              if (enteredNumber.isEmpty) return;
              updateSheet(() {
                enteredNumber = enteredNumber.substring(
                  0,
                  enteredNumber.length - 1,
                );
              });
            }

            void clearNumber() {
              if (isSubmitting || verifyPinController.isLoading.value) return;
              verifyPinController.clearError();
              if (enteredNumber.isEmpty) return;
              updateSheet(() => enteredNumber = '');
            }

            void closeSheet() {
              if (isSubmitting || verifyPinController.isLoading.value) return;
              verifyPinController.clearError();
              Navigator.of(bottomSheetContext).pop();
            }

            Future<void> submitPin() async {
              if (isSubmitting || verifyPinController.isLoading.value) return;
              if (enteredNumber.length != 4) {
                Get.snackbar(
                  languagesController.tr('INVALID_PIN'),
                  languagesController.tr('PIN_MUST_BE_4_DIGITS'),
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(15),
                );
                return;
              }

              final String pin = enteredNumber;
              updateSheet(() => isSubmitting = true);
              try {
                final bool isCorrect = await verifyPinController.verifyPin(pin);
                if (!sheetContext.mounted) return;

                if (isCorrect) {
                  Navigator.of(bottomSheetContext).pop();
                  Get.to(() => AccountingBaseScreen());
                } else {
                  updateSheet(() => enteredNumber = '');
                }
              } finally {
                if (sheetContext.mounted) {
                  updateSheet(() => isSubmitting = false);
                }
              }
            }

            return Obx(() {
              final bool loading =
                  isSubmitting || verifyPinController.isLoading.value;
              final String errorMessage =
                  verifyPinController.errorMessage.value;
              final bool dark =
                  Theme.of(sheetContext).brightness == Brightness.dark;
              final Color background = _pageBackground(dark);
              final Color textColor = _textColor(dark);
              final Color muted = _mutedColor(dark);

              final media = MediaQuery.of(sheetContext);
              return SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxHeight: media.size.height * 0.90,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(25),
                      ),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        18,
                        10,
                        18,
                        16 + media.viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: muted.withOpacity(0.32),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildHeader(
                            dark: dark,
                            loading: loading,
                            onClose: closeSheet,
                            title: languagesController.tr('ENTER_PIN'),
                            subtitle: languagesController.tr(
                              'ENTER_YOUR_ACCOUNTING_PIN',
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildPinDisplay(
                            dark: dark,
                            pinLength: enteredNumber.length,
                            hasError: errorMessage.isNotEmpty,
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 180),
                            alignment: Alignment.topCenter,
                            child: errorMessage.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: _buildErrorBanner(
                                      dark: dark,
                                      message: errorMessage,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 15),
                          _buildKeypad(
                            dark: dark,
                            enabled: !loading,
                            onNumberTap: addNumber,
                            onBackspace: removeNumber,
                            onClear: clearNumber,
                          ),
                          const SizedBox(height: 15),
                          _buildSubmitButton(
                            loading: loading,
                            enabled: enteredNumber.length == 4,
                            label: languagesController.tr('SUBMIT'),
                            onTap: submitPin,
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            height: 40,
                            child: TextButton(
                              onPressed: loading ? null : closeSheet,
                              style: TextButton.styleFrom(
                                foregroundColor: textColor,
                                disabledForegroundColor: muted.withOpacity(0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                languagesController.tr('CANCEL'),
                                style: const TextStyle(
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
                ),
              );
            });
          },
        );
      },
    );
  }

  static Color _pageBackground(bool dark) =>
      dark ? AppColors.darkBackground : AppColors.lightBackground;

  static Color _surface(bool dark) =>
      dark ? AppColors.darkSurface : AppColors.lightSurface;

  static Color _textColor(bool dark) =>
      dark ? AppColors.darkText : AppColors.lightText;

  static Color _mutedColor(bool dark) =>
      dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  static Color _border(bool dark) =>
      dark ? AppColors.darkBorder : AppColors.lightBorder;

  static Widget _buildHeader({
    required bool dark,
    required bool loading,
    required VoidCallback onClose,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(dark ? 0.23 : 0.09),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.primaryLight,
            size: 21,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _textColor(dark),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _mutedColor(dark),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: _surface(dark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
            side: BorderSide(color: _border(dark)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onClose,
            child: SizedBox(
              height: 35,
              width: 35,
              child: Icon(
                Icons.close_rounded,
                color: _mutedColor(dark).withOpacity(loading ? 0.4 : 1),
                size: 19,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildPinDisplay({
    required bool dark,
    required int pinLength,
    required bool hasError,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: _surface(dark),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: hasError ? AppColors.errorColor : _border(dark),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final filled = index < pinLength;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 43,
                height: 47,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: filled
                      ? AppColors.primaryColor.withOpacity(dark ? 0.22 : 0.08)
                      : _pageBackground(dark),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasError
                        ? AppColors.errorColor.withOpacity(0.65)
                        : filled
                        ? AppColors.primaryColor.withOpacity(0.5)
                        : _border(dark),
                  ),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: filled ? 11 : 7,
                  width: filled ? 11 : 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasError
                        ? AppColors.errorColor
                        : filled
                        ? AppColors.primaryColor
                        : _mutedColor(dark).withOpacity(0.4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 9),
          Text(
            '$pinLength / 4',
            style: TextStyle(
              color: _mutedColor(dark),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildErrorBanner({
    required bool dark,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.errorColor.withOpacity(dark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.errorColor.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.errorColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.errorColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildKeypad({
    required bool dark,
    required bool enabled,
    required ValueChanged<String> onNumberTap,
    required VoidCallback onBackspace,
    required VoidCallback onClear,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _surface(dark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border(dark)),
      ),
      child: Column(
        children: [
          _keypadRow(dark, enabled, const ['1', '2', '3'], onNumberTap),
          const SizedBox(height: 8),
          _keypadRow(dark, enabled, const ['4', '5', '6'], onNumberTap),
          const SizedBox(height: 8),
          _keypadRow(dark, enabled, const ['7', '8', '9'], onNumberTap),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _key(
                  dark: dark,
                  enabled: enabled,
                  icon: Icons.refresh_rounded,
                  onTap: onClear,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _key(
                  dark: dark,
                  enabled: enabled,
                  label: '0',
                  onTap: () => onNumberTap('0'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _key(
                  dark: dark,
                  enabled: enabled,
                  icon: Icons.backspace_outlined,
                  onTap: onBackspace,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _keypadRow(
    bool dark,
    bool enabled,
    List<String> numbers,
    ValueChanged<String> onNumberTap,
  ) {
    return Row(
      children: [
        for (int index = 0; index < numbers.length; index++) ...[
          Expanded(
            child: _key(
              dark: dark,
              enabled: enabled,
              label: numbers[index],
              onTap: () => onNumberTap(numbers[index]),
            ),
          ),
          if (index != numbers.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }

  static Widget _key({
    required bool dark,
    required bool enabled,
    required VoidCallback onTap,
    String? label,
    IconData? icon,
  }) {
    final bool isAction = icon != null;
    return Material(
      color: isAction
          ? AppColors.primaryColor.withOpacity(dark ? 0.20 : 0.07)
          : _pageBackground(dark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _border(dark)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          height: 50,
          child: Center(
            child: icon != null
                ? Icon(
                    icon,
                    size: 20,
                    color: AppColors.primaryLight.withOpacity(
                      enabled ? 1 : 0.4,
                    ),
                  )
                : Text(
                    label ?? '',
                    style: TextStyle(
                      color: _textColor(dark).withOpacity(enabled ? 1 : 0.4),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  static Widget _buildSubmitButton({
    required bool loading,
    required bool enabled,
    required String label,
    required VoidCallback onTap,
  }) {
    final bool canSubmit = enabled && !loading;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: LinearGradient(
            colors: canSubmit
                ? const [AppColors.primaryColor, AppColors.primaryLight]
                : [
                    AppColors.primaryColor.withOpacity(0.48),
                    AppColors.primaryLight.withOpacity(0.48),
                  ],
          ),
        ),
        child: InkWell(
          onTap: canSubmit ? onTap : null,
          child: SizedBox(
            width: double.infinity,
            height: 49,
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 19,
                      width: 19,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.lock_open_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
}
