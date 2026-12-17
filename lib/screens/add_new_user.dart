import 'dart:io';

import 'package:afrapay/controllers/add_sub_reseller_controller.dart';
import 'package:afrapay/controllers/commission_group_controller.dart';
import 'package:afrapay/controllers/country_list_controller.dart';
import 'package:afrapay/controllers/district_controller.dart';
import 'package:afrapay/controllers/province_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/bottomsheet.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// ManshorPay - Add Sub Reseller
/// The title is shown ONLY in the app bar, never inside the form.
class AddNewUser extends StatefulWidget {
  const AddNewUser({super.key});

  @override
  State<AddNewUser> createState() => _AddNewUserState();
}

class _AddNewUserState extends State<AddNewUser> {
  final GetStorage box = GetStorage();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();

  final AddSubResellerController addSubResellerController = Get.put(
    AddSubResellerController(),
  );
  final CountryListController countryListController = Get.put(
    CountryListController(),
  );
  final ProvinceController provinceController = Get.put(ProvinceController());
  final DistrictController districtController = Get.put(DistrictController());
  final CommissionGroupController commissionlistController = Get.put(
    CommissionGroupController(),
  );

  String selectedCommissionGroup = '';
  String selectedCountry = '';
  String selectedProvince = '';
  String selectedDistrict = '';

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _fieldSurface =>
      _dark ? const Color(0xFF192843) : AppColors.primaryExtraLight;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    _resetDataFields();
    commissionlistController.fetchGrouplist();
  }

  void _resetDataFields() {
    addSubResellerController.groupId.value = '';
    selectedCommissionGroup = '';
    addSubResellerController.countryId.value = '';
    selectedCountry = '';
    addSubResellerController.provinceId.value = '';
    selectedProvince = '';
    addSubResellerController.districtID.value = '';
    selectedDistrict = '';
  }

  @override
  Widget build(BuildContext context) {
    // Nested BaseScreen keeps its own navigation bar. While typing, avoid
    // stacking the submit bar above the keyboard.
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Obx(() {
      // React to app language changes.
      languagesController.selectedlan.value;
      final dark = _dark;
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
          resizeToAvoidBottomInset: true,
          backgroundColor: _background,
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
                    padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                    children: [
                      _buildPhotoSelector(),
                      const SizedBox(height: 12),
                      _buildPersonalSection(),
                      const SizedBox(height: 12),
                      _buildAddressSection(),
                      const SizedBox(height: 12),
                      _buildDocumentsSection(),
                    ],
                  ),
                ),
                if (!keyboardOpen) _buildBottomAction(),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 11),
      decoration: BoxDecoration(
        color: _background,
        border: Border(bottom: BorderSide(color: _border.withOpacity(0.65))),
      ),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              languagesController.tr('ADD_USER'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => _headerButton(
              icon: themeController.isDarkMode.value
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              onTap: themeController.toggleTheme,
            ),
          ),
          const SizedBox(width: 7),
          _headerButton(
            icon: Icons.menu_rounded,
            onTap: () => CustomFullScreenSheet.show(context),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: _surface,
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
            border: Border.all(color: _border),
          ),
          child: Icon(icon, color: _accent, size: 19),
        ),
      ),
    );
  }

  /// Just the avatar and upload action: no duplicate 'Add User' heading.
  Widget _buildPhotoSelector() {
    return Obx(() {
      final imagePath = addSubResellerController.selectedImagePath.value;
      final hasImage = imagePath.isNotEmpty;

      return _panel(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () async {
              await addSubResellerController.uploadImage();
              if (mounted) setState(() {});
            },
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 64,
                      width: 64,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _accent.withOpacity(0.28),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: hasImage
                            ? Image.file(
                                File(imagePath),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _emptyAvatar(),
                              )
                            : _emptyAvatar(),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -1,
                      child: Container(
                        height: 23,
                        width: 23,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: _surface, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languagesController.tr('UPLOAD_PHOTO'),
                        style: TextStyle(
                          color: _text,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasImage
                            ? imagePath.split(Platform.pathSeparator).last
                            : 'JPG / PNG',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: _dark
                        ? AppColors.primaryColor.withOpacity(0.20)
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    hasImage ? Icons.edit_rounded : Icons.add_rounded,
                    color: _accent,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _emptyAvatar() {
    return Container(
      color: _dark ? AppColors.darkBackground : AppColors.primarySoft,
      child: Icon(Icons.person_rounded, color: _accent, size: 32),
    );
  }

  Widget _buildPersonalSection() {
    return _section(
      icon: Icons.badge_outlined,
      title: languagesController.tr('PROFILE'),
      children: [
        _textField(
          label: languagesController.tr('FULL_NAME'),
          hint: languagesController.tr('ADD_FIRST_AND_LAST_NAME'),
          icon: Icons.storefront_outlined,
          controller: addSubResellerController.resellerNameController,
          capitalization: TextCapitalization.words,
        ),
        _inputGap(),
        _textField(
          label: languagesController.tr('CONTACT_NAME'),
          hint: languagesController.tr('CONTACT_NAME'),
          icon: Icons.person_outline_rounded,
          controller: addSubResellerController.contactNameController,
          capitalization: TextCapitalization.words,
        ),
        _inputGap(),
        _textField(
          label: languagesController.tr('PHONENUMBER'),
          hint: languagesController.tr('ENTER_PHONE_NUMBER'),
          icon: Icons.phone_outlined,
          controller: addSubResellerController.phoneController,
          keyboardType: TextInputType.phone,
        ),
        _inputGap(),
        _textField(
          label: languagesController.tr('EMAIL'),
          hint: languagesController.tr('ENTER_EMAIL_ADDRESS'),
          icon: Icons.alternate_email_rounded,
          controller: addSubResellerController.emailController,
          keyboardType: TextInputType.emailAddress,
          optional: true,
        ),
        _inputGap(),
        _label(languagesController.tr('COMMISSION_GROUP')),
        const SizedBox(height: 6),
        _buildCommissionDropdown(),
      ],
    );
  }

  Widget _buildAddressSection() {
    return _section(
      icon: Icons.location_on_outlined,
      title: languagesController.tr('COUNTRY_OF_RESIDENCE'),
      children: [
        _label(languagesController.tr('COUNTRY_OF_RESIDENCE')),
        const SizedBox(height: 6),
        _buildCountryDropdown(),
        _inputGap(),
        _label(languagesController.tr('PROVINCE')),
        const SizedBox(height: 6),
        _buildProvinceDropdown(),
        _inputGap(),
        _label(languagesController.tr('DISTRICT')),
        const SizedBox(height: 6),
        _buildDistrictDropdown(),
        _inputGap(),
        _label(languagesController.tr('DESIRED_CURRENCY')),
        const SizedBox(height: 6),
        Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _fieldDecoration(),
          child: Row(
            children: [
              Icon(Icons.payments_outlined, color: _accent, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  box.read('currency_code')?.toString() ?? '',
                  style: TextStyle(
                    color: _text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.lock_outline_rounded, color: _muted, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsSection() {
    return _section(
      icon: Icons.folder_open_outlined,
      title: languagesController.tr('IDENTITY_ATTACHMENT'),
      children: [
        _label(languagesController.tr('IDENTITY_ATTACHMENT'), optional: true),
        const SizedBox(height: 7),
        Obx(() {
          final path = addSubResellerController.selectedIdentityPath.value;
          return _documentUploadBox(
            imagePath: path,
            emptyText: languagesController.tr('TAP_TO_UPLOAD_IDENTITY_IMAGE'),
            onTap: () async {
              await addSubResellerController.uploadIdentityAttachment();
              if (mounted) setState(() {});
            },
            onRemove: () {
              addSubResellerController.selectedIdentityPath.value = '';
              setState(() {});
            },
          );
        }),
        const SizedBox(height: 13),
        _label(languagesController.tr('EXTRA_PROOF'), optional: true),
        const SizedBox(height: 7),
        Obx(() {
          final path = addSubResellerController.selectedExtraProofPath.value;
          return _documentUploadBox(
            imagePath: path,
            emptyText: languagesController.tr('TAP_TO_UPLOAD_EXTRA_PROOF'),
            onTap: () async {
              await addSubResellerController.uploadExtraOptionalProof();
              if (mounted) setState(() {});
            },
            onRemove: () {
              addSubResellerController.selectedExtraProofPath.value = '';
              setState(() {});
            },
          );
        }),
      ],
    );
  }

  Widget _panel({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_dark ? 0.055 : 0.025),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: _dark
                      ? AppColors.primaryColor.withOpacity(0.20)
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _accent, size: 18),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ...children,
        ],
      ),
    );
  }

  Widget _inputGap() => const SizedBox(height: 12);

  Widget _label(String label, {bool optional = false}) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _text,
            ),
          ),
        ),
        if (optional) ...[
          const SizedBox(width: 6),
          Text(
            '(${languagesController.tr('OPTIONAL')})',
            style: TextStyle(fontSize: 10.5, color: _muted),
          ),
        ],
      ],
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: _fieldSurface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _border),
    );
  }

  // A single InputDecoration paints the field background AND its border.
  // Do not wrap TextField in a second decorated Container: AppTheme's
  // InputDecorationTheme can otherwise paint an extra rectangular layer.
  Widget _textField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    bool optional = false,
  }) {
    final radius = BorderRadius.circular(12);
    final outline = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: _border, width: 1),
    );
    final focusedOutline = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: _accent, width: 1.4),
    );
    final isLastInput = keyboardType == TextInputType.emailAddress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, optional: optional),
        const SizedBox(height: 6),
        SizedBox(
          height: 46,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: capitalization,
            textInputAction: isLastInput
                ? TextInputAction.done
                : TextInputAction.next,
            onSubmitted: (_) {
              if (isLastInput) {
                FocusScope.of(context).unfocus();
              } else {
                FocusScope.of(context).nextFocus();
              }
            },
            textAlignVertical: TextAlignVertical.center,
            scrollPadding: const EdgeInsets.only(bottom: 16),
            cursorColor: _accent,
            style: TextStyle(color: _text, fontSize: 13, height: 1.2),
            decoration: InputDecoration(
              hintText: hint,
              hintMaxLines: 1,
              hintStyle: TextStyle(color: _muted, fontSize: 12.5),
              prefixIcon: Icon(icon, size: 18, color: _muted),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 41,
                minHeight: 40,
              ),
              // Override every field visual inherited from AppTheme.
              filled: true,
              fillColor: _fieldSurface,
              border: outline,
              enabledBorder: outline,
              focusedBorder: focusedOutline,
              disabledBorder: outline,
              errorBorder: outline,
              focusedErrorBorder: focusedOutline,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _selectField({
    required String placeholder,
    required List<dynamic> options,
    required String selectedId,
    required String Function(dynamic) optionId,
    required String Function(dynamic) optionTitle,
    required ValueChanged<String> onChanged,
  }) {
    final validOptions = options.where((element) {
      return optionId(element).isNotEmpty;
    }).toList();
    final selectedExists = validOptions.any(
      (item) => optionId(item) == selectedId,
    );

    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _fieldDecoration(),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedExists ? selectedId : null,
          isExpanded: true,
          dropdownColor: _surface,
          borderRadius: BorderRadius.circular(12),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _accent,
            size: 21,
          ),
          hint: Text(
            placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _muted, fontSize: 12.5),
          ),
          items: validOptions.map<DropdownMenuItem<String>>((option) {
            return DropdownMenuItem<String>(
              value: optionId(option),
              child: Text(
                optionTitle(option),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(color: _text, fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }

  Widget _buildCommissionDropdown() {
    return Obx(() {
      final List<dynamic> groups =
          commissionlistController.allgrouplist.value.data?.groups ??
          <dynamic>[];
      final selected = addSubResellerController.groupId.value;
      return _selectField(
        placeholder: languagesController.tr('COMMISSION_GROUP'),
        options: groups,
        selectedId: selected,
        optionId: (item) => item.id?.toString() ?? '',
        optionTitle: (item) => item.groupName?.toString() ?? '',
        onChanged: (value) {
          addSubResellerController.groupId.value = value;
          for (final group in groups) {
            if (group.id?.toString() == value) {
              selectedCommissionGroup = group.groupName?.toString() ?? '';
              break;
            }
          }
          setState(() {});
        },
      );
    });
  }

  Widget _buildCountryDropdown() {
    return Obx(() {
      final List<dynamic> countries =
          countryListController.allcountryListData.value.data?.countries ??
          <dynamic>[];
      final selected = addSubResellerController.countryId.value;
      return _selectField(
        placeholder: languagesController.tr('COUNTRY_OF_RESIDENCE'),
        options: countries,
        selectedId: selected,
        optionId: (item) => item.id?.toString() ?? '',
        optionTitle: (item) => item.countryName?.toString() ?? '',
        onChanged: (value) {
          addSubResellerController.countryId.value = value;
          for (final country in countries) {
            if (country.id?.toString() == value) {
              selectedCountry = country.countryName?.toString() ?? '';
              break;
            }
          }
          setState(() {});
        },
      );
    });
  }

  Widget _buildProvinceDropdown() {
    return Obx(() {
      final List<dynamic> provinces =
          provinceController.allprovincelist.value.data?.provinces ??
          <dynamic>[];
      final selected = addSubResellerController.provinceId.value;
      return _selectField(
        placeholder: languagesController.tr('PROVINCE'),
        options: provinces,
        selectedId: selected,
        optionId: (item) => item.id?.toString() ?? '',
        optionTitle: (item) => item.provinceName?.toString() ?? '',
        onChanged: (value) {
          addSubResellerController.provinceId.value = value;
          for (final province in provinces) {
            if (province.id?.toString() == value) {
              selectedProvince = province.provinceName?.toString() ?? '';
              break;
            }
          }
          setState(() {});
        },
      );
    });
  }

  Widget _buildDistrictDropdown() {
    return Obx(() {
      final List<dynamic> districts =
          districtController.alldistrictList.value.data?.districts ??
          <dynamic>[];
      final selected = addSubResellerController.districtID.value;
      return _selectField(
        placeholder: languagesController.tr('DISTRICT'),
        options: districts,
        selectedId: selected,
        optionId: (item) => item.id?.toString() ?? '',
        optionTitle: (item) => item.districtName?.toString() ?? '',
        onChanged: (value) {
          addSubResellerController.districtID.value = value;
          for (final district in districts) {
            if (district.id?.toString() == value) {
              selectedDistrict = district.districtName?.toString() ?? '';
              break;
            }
          }
          setState(() {});
        },
      );
    });
  }

  Widget _documentUploadBox({
    required String imagePath,
    required String emptyText,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    final hasImage = imagePath.isNotEmpty;

    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        color: _accent.withOpacity(0.30),
        strokeWidth: 1.2,
        dashPattern: const [5, 4],
        radius: const Radius.circular(13),
        padding: const EdgeInsets.all(1),
      ),
      child: Material(
        color: _fieldSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            height: hasImage ? 86 : 66,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                Container(
                  height: hasImage ? 67 : 40,
                  width: hasImage ? 67 : 40,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _dark
                        ? AppColors.primaryColor.withOpacity(0.20)
                        : AppColors.primarySoft,
                  ),
                  child: hasImage
                      ? Image.file(
                          File(imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.image_outlined, color: _accent),
                        )
                      : Icon(
                          Icons.cloud_upload_outlined,
                          color: _accent,
                          size: 21,
                        ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    emptyText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasImage ? _text : _muted,
                      fontSize: 11.5,
                      fontWeight: hasImage ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (hasImage)
                  IconButton(
                    tooltip: 'Remove',
                    onPressed: onRemove,
                    constraints: const BoxConstraints(
                      minHeight: 36,
                      minWidth: 36,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.errorColor,
                      size: 19,
                    ),
                  )
                else
                  Icon(
                    Icons.add_circle_outline_rounded,
                    color: _accent,
                    size: 21,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction() {
    // Only constructed while the keyboard is closed.
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(15, 10, 15, bottomInset + 10),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_dark ? 0.12 : 0.035),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Obx(() {
        final loading = addSubResellerController.isLoading.value;
        return SizedBox(
          height: 48,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: loading ? null : _submitUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              disabledBackgroundColor: AppColors.primaryColor.withOpacity(0.50),
              foregroundColor: Colors.white,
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
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        languagesController.tr('PLEASE_WAIT'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_add_alt_1_rounded, size: 19),
                      const SizedBox(width: 8),
                      Text(
                        languagesController.tr('ADD_NOW'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      }),
    );
  }

  void _submitUser() {
    if (addSubResellerController.resellerNameController.text.trim().isEmpty ||
        addSubResellerController.contactNameController.text.trim().isEmpty ||
        addSubResellerController.phoneController.text.trim().isEmpty) {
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

    addSubResellerController.addNow();
  }
}
