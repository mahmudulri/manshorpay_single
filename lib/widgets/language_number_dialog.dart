import 'dart:math' as math;

import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Choose app language and number display format independently.
/// Preserves the existing GetX controller / EasyLocalization / GetStorage flow.
class LanguageNumberDialog extends StatelessWidget {
  LanguageNumberDialog({super.key, required this.languagesController});

  final LanguagesController languagesController;
  final GetStorage box = GetStorage();

  final List<Map<String, String>> numberFormats = [
    {'name': 'En', 'fullname': 'English', 'example': '123456'},
    {'name': 'Fa', 'fullname': 'فارسی', 'example': '۱۲۳۴۵۶'},
    {'name': 'Ar', 'fullname': 'العربية', 'example': '١٢٣٤٥٦'},
    {'name': 'Tr', 'fullname': 'Türkçe', 'example': '123456'},
    {'name': 'Ps', 'fullname': 'پښتو', 'example': '۱۲۳۴۵۶'},
    {'name': 'Bn', 'fullname': 'বাংলা', 'example': '১২৩৪৫৬'},
  ];

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : Colors.white;

  Color _background(BuildContext context) =>
      _isDark(context) ? AppColors.darkBackground : AppColors.lightBackground;

  Color _textColor(BuildContext context) =>
      _isDark(context) ? AppColors.darkText : AppColors.lightText;

  Color _secondaryText(BuildContext context) => _isDark(context)
      ? AppColors.darkSecondaryText
      : AppColors.lightSecondaryText;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.lightBorder;

  Color _accent(BuildContext context) =>
      _isDark(context) ? AppColors.primaryLight : AppColors.primaryColor;

  Color _selectedBackground(BuildContext context) => _isDark(context)
      ? AppColors.primaryColor.withOpacity(0.17)
      : AppColors.primarySoft;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = math.min(565.0, size.height * 0.76);

    return Dialog(
      backgroundColor: _surface(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: _border(context)),
      ),
      child: SizedBox(
        width: 460,
        height: height,
        child: Column(
          children: [
            _buildHeader(context),
            Divider(height: 1, thickness: 1, color: _border(context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 15, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _sectionTitle(
                      context,
                      icon: Icons.language_rounded,
                      title: 'Language',
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: _sectionTitle(
                      context,
                      icon: Icons.numbers_rounded,
                      title: 'Number Format',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _languageOptions(context)),
                    const SizedBox(width: 13),
                    Expanded(child: _numberOptions(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 11, 13),
      child: Row(
        children: [
          Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              color: _selectedBackground(context),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.translate_rounded,
              size: 19,
              color: _accent(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              languagesController.tr('LANGUAGES'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _textColor(context),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: _background(context),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => Navigator.of(context).pop(),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: _secondaryText(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    BuildContext context, {
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _accent(context)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _textColor(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _languageOptions(BuildContext context) {
    return Obx(() {
      final languages = languagesController.alllanguagedata;
      final selected = languagesController.selectedlan.value;

      return ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: languages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 7),
        itemBuilder: (context, index) {
          final data = languages[index];
          final name = data['name']?.toString() ?? '';
          final fullname = data['fullname']?.toString() ?? name;
          final isSelected = selected == name;

          return _optionTile(
            context,
            isSelected: isSelected,
            onTap: () async {
              if (name.isEmpty) return;

              final languageISO = data['isoCode']?.toString() ?? 'en';
              final languageRegion = data['region']?.toString() ?? 'US';
              final languageDirection = data['direction']?.toString() ?? 'ltr';

              // Keep the original order and persistence behavior.
              languagesController.changeLanguage(name);
              box.write('language', name);
              box.write('direction', languageDirection);

              final localization = EasyLocalization.of(context);
              if (localization != null) {
                await localization.setLocale(
                  Locale(languageISO, languageRegion),
                );
              }
            },
            title: fullname,
          );
        },
      );
    });
  }

  Widget _numberOptions(BuildContext context) {
    return Obx(() {
      final selected = languagesController.selectedNumberLanguage.value;

      return ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: numberFormats.length,
        separatorBuilder: (_, __) => const SizedBox(height: 7),
        itemBuilder: (context, index) {
          final data = numberFormats[index];
          final name = data['name'] ?? '';

          return _optionTile(
            context,
            isSelected: selected == name,
            onTap: () => languagesController.changeNumberLanguage(name),
            title: data['fullname'] ?? '',
            subtitle: data['example'] ?? '',
          );
        },
      );
    });
  }

  Widget _optionTile(
    BuildContext context, {
    required bool isSelected,
    required VoidCallback onTap,
    required String title,
    String? subtitle,
  }) {
    return Material(
      color: isSelected ? _selectedBackground(context) : _background(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? _accent(context) : _border(context),
          width: isSelected ? 1.2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _textColor(context),
                          fontSize: 11.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                                ? _accent(context)
                                : _secondaryText(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 3),
                  Icon(
                    Icons.check_circle_rounded,
                    color: _accent(context),
                    size: 16,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
