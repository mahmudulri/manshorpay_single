import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/utils/string.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Compact, light/dark-aware WhatsApp support confirmation.
/// All support numbers continue to come from AppString.phoneNumbers.
class ContactDialogBox extends StatelessWidget {
  const ContactDialogBox({super.key});

  static const String _defaultMessage = 'Hi, I need some help';
  static const Color _whatsAppGreen = Color(0xFF25D366);
  static const Color _whatsAppDarkGreen = Color(0xFF169B49);

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _surface(BuildContext context) =>
      _isDark(context) ? const Color(0xFF14213A) : Colors.white;

  Color _pageSurface(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1B2B46) : const Color(0xFFF5F8FE);

  Color _titleColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFFEAF1FC) : const Color(0xFF172B4D);

  Color _mutedColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFFA1B1CB) : const Color(0xFF71829B);

  Color _borderColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF2B3C58) : const Color(0xFFE1E9F5);

  /// Adding/removing values in AppString.phoneNumbers updates the picker.
  List<String> get _contactNumbers => AppString.phoneNumbers
      .map((number) => number.trim())
      .where((number) => number.isNotEmpty)
      .toSet()
      .toList();

  @override
  Widget build(BuildContext context) {
    final LanguagesController languagesController =
        Get.isRegistered<LanguagesController>()
        ? Get.find<LanguagesController>()
        : Get.put(LanguagesController());
    final dark = _isDark(context);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 430),
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 20),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(dark ? 0.15 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildWhatsAppIcon(),
          const SizedBox(height: 14),
          NText(
            text: languagesController.tr('WHATSAPP_TITLE'),
            color: _titleColor(context),
            fontWeight: FontWeight.w700,
            fontSize: 14,
            textAlign: TextAlign.center,
            height: 1.4,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 18),
          _buildActions(context, languagesController),
        ],
      ),
    );
  }

  Widget _buildWhatsAppIcon() {
    return Container(
      height: 66,
      width: 66,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _whatsAppGreen.withOpacity(0.10),
        shape: BoxShape.circle,
        border: Border.all(color: _whatsAppGreen.withOpacity(0.20)),
      ),
      child: Image.asset(
        'assets/icons/whatsapp2.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.chat_rounded, color: _whatsAppDarkGreen, size: 30),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    LanguagesController languagesController,
  ) {
    return Row(
      children: [
        Expanded(
          child: Material(
            color: _whatsAppGreen,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                // Keep confirmation open when the number sheet is dismissed.
                final selectedNumber = await _showWhatsAppNumberPicker(context);
                if (selectedNumber == null || !context.mounted) return;

                // Selected a number: close confirmation then launch WhatsApp.
                Navigator.of(context).pop();
                await whatsapp(selectedNumber);
              },
              child: SizedBox(
                height: 46,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: NText(
                        text: languagesController.tr('YES'),
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Material(
            color: _pageSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
              side: BorderSide(color: _borderColor(context)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: SizedBox(
                height: 46,
                child: Center(
                  child: NText(
                    text: languagesController.tr('CANCEL'),
                    color: _titleColor(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<String?> _showWhatsAppNumberPicker(BuildContext context) async {
    final numbers = _contactNumbers;

    return showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final maxListHeight = media.size.height * 0.42;
        final listHeight = (numbers.length * 67.0)
            .clamp(0.0, maxListHeight)
            .toDouble();

        return SafeArea(
          top: false,
          bottom: false,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(17, 12, 17, media.padding.bottom + 19),
            decoration: BoxDecoration(
              color: _surface(sheetContext),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: _borderColor(sheetContext)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 4,
                  width: 39,
                  decoration: BoxDecoration(
                    color: _borderColor(sheetContext),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: _whatsAppGreen.withOpacity(0.11),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.chat_rounded,
                        color: _whatsAppDarkGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WhatsApp Support',
                            style: TextStyle(
                              color: _titleColor(sheetContext),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Select a number to start chatting',
                            style: TextStyle(
                              color: _mutedColor(sheetContext),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 21,
                        color: _mutedColor(sheetContext),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                if (numbers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 25),
                    child: Text(
                      'No contact numbers available',
                      style: TextStyle(color: _mutedColor(sheetContext)),
                    ),
                  )
                else
                  SizedBox(
                    height: listHeight,
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      itemCount: numbers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 7),
                      itemBuilder: (_, index) {
                        final number = numbers[index];
                        return Material(
                          color: _pageSurface(sheetContext),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: _borderColor(sheetContext)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(number),
                            child: SizedBox(
                              height: 59,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 34,
                                      width: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _whatsAppGreen.withOpacity(0.11),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${index + 1}'.padLeft(2, '0'),
                                        style: const TextStyle(
                                          color: _whatsAppDarkGreen,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Text(
                                        number,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _titleColor(sheetContext),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: _whatsAppDarkGreen,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Keep the original app-first, web-fallback WhatsApp launch flow.
  Future<void> whatsapp(String number) async {
    final contact = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (contact.isEmpty) return;

    final appUri = Uri(
      scheme: 'whatsapp',
      host: 'send',
      queryParameters: {'phone': contact, 'text': _defaultMessage},
    );
    final webUri = Uri.https('wa.me', '/$contact', {'text': _defaultMessage});

    try {
      final opened = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (error) {
      debugPrint('WhatsApp app launch failed: $error');
    }

    try {
      final opened = await launchUrl(
        webUri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (error) {
      debugPrint('WhatsApp web launch failed: $error');
    }

    Get.snackbar(
      'WhatsApp unavailable',
      'Unable to open WhatsApp. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.isDarkMode ? const Color(0xFF14213A) : Colors.white,
      colorText: Get.isDarkMode
          ? const Color(0xFFEAF1FC)
          : AppColors.primaryColor,
    );
  }
}
