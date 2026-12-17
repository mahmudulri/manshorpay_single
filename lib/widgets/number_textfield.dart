import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:afrapay/global_controller/font_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';

class PasteRestrictionFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final bool containsOnlyEnglishDigits = RegExp(
      r'^[0-9]+$',
    ).hasMatch(newValue.text);

    if (!containsOnlyEnglishDigits) {
      Get.snackbar(
        'Error',
        'Only English number format is allowed',
        colorText: Colors.white,
        duration: const Duration(milliseconds: 1000),
        backgroundColor: Colors.black,
        snackPosition: SnackPosition.BOTTOM,
      );
      return oldValue;
    }

    return newValue;
  }
}

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.confirmPinController,
    required this.languageData,
  });

  final TextEditingController confirmPinController;
  final String languageData;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final GetStorage box = GetStorage();
  final FocusNode _numberFocusNode = FocusNode();

  String? errorMessage;

  int get maximumLength {
    return int.tryParse(box.read('maxlength')?.toString() ?? '') ?? 20;
  }

  void validateInput(String input) {
    if (!mounted) return;

    final String cleanInput = input.trim();

    if (cleanInput.isEmpty) {
      setState(() {
        errorMessage = null;
      });
      box.write('permission', 'no');
      return;
    }

    if (cleanInput.length == maximumLength) {
      setState(() {
        errorMessage = null;
      });
      box.write('permission', 'yes');
      return;
    }

    setState(() {
      errorMessage = null;
    });
    box.write('permission', 'no');
  }

  @override
  void dispose() {
    _numberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color fieldBackground = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final Color fieldBorder = isDark
        ? AppColors.darkBorder
        : AppColors.lightBorder;
    final Color inputTextColor = isDark
        ? AppColors.darkText
        : AppColors.lightText;
    final Color hintTextColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;

    final OutlineInputBorder normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: fieldBorder, width: 1),
    );

    final OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.4),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // A single filled InputDecoration controls the entire field surface.
        // No white parent Container/Padding layers, so no white side strips.
        SizedBox(
          height: 52,
          width: double.infinity,
          child: TextField(
            controller: widget.confirmPinController,
            focusNode: _numberFocusNode,
            autofocus: false,
            maxLength: maximumLength,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            cursorColor: AppColors.primaryColor,
            style: TextStyle(
              color: inputTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            inputFormatters: [
              PasteRestrictionFormatter(),
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(maximumLength),
            ],
            decoration: InputDecoration(
              filled: true,
              fillColor: fieldBackground,
              counterText: '',
              hintText: widget.languageData,
              hintStyle: TextStyle(
                color: hintTextColor,
                fontFamily: box.read('language')?.toString() == 'Fa'
                    ? Get.find<FontController>().currentFont
                    : null,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 15,
              ),
              isDense: true,
              border: normalBorder,
              enabledBorder: normalBorder,
              focusedBorder: focusedBorder,
              disabledBorder: normalBorder,
            ),
            onChanged: validateInput,
            onSubmitted: (_) => _numberFocusNode.unfocus(),
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 5),
          NText(text: errorMessage!, color: AppColors.errorColor, fontSize: 12),
        ],
      ],
    );
  }
}
