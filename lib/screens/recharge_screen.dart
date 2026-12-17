import 'dart:async';

import 'package:afrapay/controllers/bundle_controller.dart';
import 'package:afrapay/controllers/confirm_pin_controller.dart';
import 'package:afrapay/controllers/service_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/helpers/price.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:afrapay/widgets/number_textfield.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key, required this.enableOperatorLookup});

  final bool enableOperatorLookup;

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ConfirmPinController confirmPinController =
      Get.find<ConfirmPinController>();

  final ServiceController serviceController = Get.find<ServiceController>();

  final BundleController bundleController = Get.find<BundleController>();

  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();

  final GetStorage box = GetStorage();

  final ThemeController themeController = Get.find<ThemeController>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final ScrollController scrollController = ScrollController();

  int selectedIndex = -1;
  int durationSelectedIndex = 0;

  List<Map<String, String>> duration = [];

  String inputNumber = "";
  String _lastProcessedNumber = "";

  bool isOperatorLookupConfirmed = false;

  Timer? _lookupDebounce;
  String? _noticeNumber;
  Object? _noticeResponse;

  String? originalCompanyId;
  String? detectedCompanyId;

  bool get isOperatorLookupEnabled {
    final dynamic storedValue = box.read("enable_operator_lookup");

    if (storedValue is bool) {
      return storedValue;
    }

    if (storedValue is int) {
      return storedValue == 1;
    }

    final normalizedValue = storedValue?.toString().trim().toLowerCase() ?? "";

    if (normalizedValue == "true" ||
        normalizedValue == "1" ||
        normalizedValue == "yes") {
      return true;
    }

    if (normalizedValue == "false" ||
        normalizedValue == "0" ||
        normalizedValue == "no") {
      return false;
    }

    return widget.enableOperatorLookup;
  }

  int get _maximumPhoneLength {
    final storedLength = box.read("maxlength");

    return int.tryParse(storedLength?.toString() ?? "") ?? 0;
  }

  @override
  void initState() {
    super.initState();

    _initializeDuration();

    bundleController.resetBundles();

    confirmPinController.pinController.clear();
    confirmPinController.numberController.clear();

    box.write("company_id", "");

    serviceController.fetchservices();
    bundleController.fetchallbundles();

    confirmPinController.numberController.addListener(_onTextChanged);

    scrollController.addListener(_loadMoreBundles);
  }

  @override
  void dispose() {
    _lookupDebounce?.cancel();

    confirmPinController.numberController.removeListener(_onTextChanged);

    scrollController.removeListener(_loadMoreBundles);

    scrollController.dispose();

    super.dispose();
  }

  void _initializeDuration() {
    duration = [
      {"Name": languagesController.tr("All"), "Value": ""},
      {"Name": languagesController.tr("UNLIMITED"), "Value": "unlimited"},
      {"Name": languagesController.tr("MONTHLY"), "Value": "monthly"},
      {"Name": languagesController.tr("WEEKLY"), "Value": "weekly"},
      {"Name": languagesController.tr("DAILY"), "Value": "daily"},
      {"Name": languagesController.tr("HOURLY"), "Value": "hourly"},
      {"Name": languagesController.tr("NIGHTLY"), "Value": "nightly"},
    ];
  }

  Future<void> _loadMoreBundles() async {
    if (bundleController.isLoading.value ||
        bundleController.isLookupLoading.value ||
        !bundleController.hasMore) {
      return;
    }

    if (!scrollController.hasClients) {
      return;
    }

    final reachedBottom =
        scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 80;

    if (!reachedBottom) {
      return;
    }

    final phoneNumber = confirmPinController.numberController.text.trim();

    final requiredLength = _maximumPhoneLength;

    final isLookupModeActive =
        isOperatorLookupEnabled &&
        requiredLength > 0 &&
        phoneNumber.length == requiredLength;

    if (isLookupModeActive) {
      await bundleController.loadNextPage(phoneNumber: phoneNumber);
    } else {
      await bundleController.loadNextPage();
    }
  }

  Future<void> _pullRefresh() async {
    final phoneNumber = confirmPinController.numberController.text.trim();

    final requiredLength = _maximumPhoneLength;

    bundleController.initialpage = 1;
    bundleController.finalList.clear();

    if (isOperatorLookupEnabled &&
        requiredLength > 0 &&
        phoneNumber.length == requiredLength) {
      await _fetchLookupWithNotice(phoneNumber);

      return;
    }

    await bundleController.fetchallbundles();
  }

  void _onTextChanged() {
    if (!mounted) {
      return;
    }

    final number = confirmPinController.numberController.text.trim();

    if (number == _lastProcessedNumber) {
      return;
    }

    _lastProcessedNumber = number;

    final requiredLength = _maximumPhoneLength;

    final services =
        serviceController.allserviceslist.value.data?.services ?? [];

    String? matchedOriginalCompanyId;

    for (final service in services) {
      final companyCodes = service.company?.companycodes ?? [];

      for (final code in companyCodes) {
        final reservedDigit = code.reservedDigit?.toString().trim() ?? "";

        if (reservedDigit.isEmpty) {
          continue;
        }

        final normalizedNumber = number.startsWith("0")
            ? number.substring(1)
            : number;

        final normalizedReservedDigit = reservedDigit.startsWith("0")
            ? reservedDigit.substring(1)
            : reservedDigit;

        final prefixMatched =
            number.startsWith(reservedDigit) ||
            normalizedNumber.startsWith(normalizedReservedDigit);

        if (prefixMatched) {
          matchedOriginalCompanyId = service.companyId?.toString();

          break;
        }
      }

      if (matchedOriginalCompanyId != null) {
        break;
      }
    }

    _lookupDebounce?.cancel();

    setState(() {
      _noticeNumber = null;
      inputNumber = number;
      originalCompanyId = matchedOriginalCompanyId;
      detectedCompanyId = null;
      isOperatorLookupConfirmed = false;
    });

    if (!isOperatorLookupEnabled) {
      _handleNormalNumber(number);

      return;
    }

    if (number.isEmpty) {
      setState(() {
        originalCompanyId = null;
        detectedCompanyId = null;
        isOperatorLookupConfirmed = false;
        selectedIndex = -1;
      });

      bundleController.initialpage = 1;
      bundleController.finalList.clear();

      bundleController.fetchallbundles();

      return;
    }

    if (requiredLength <= 0 || number.length != requiredLength) {
      return;
    }

    _lookupDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) {
        return;
      }

      final requestedNumber = confirmPinController.numberController.text.trim();

      if (requestedNumber != number) {
        return;
      }

      if (requestedNumber.length != requiredLength) {
        return;
      }

      bundleController.initialpage = 1;
      bundleController.finalList.clear();

      try {
        await _fetchLookupWithNotice(requestedNumber);

        if (!mounted) {
          return;
        }

        final latestNumber = confirmPinController.numberController.text.trim();

        if (latestNumber != requestedNumber) {
          return;
        }

        String? lookupCompanyId;

        if (bundleController.finalList.isNotEmpty) {
          final firstBundle = bundleController.finalList.first;

          lookupCompanyId = firstBundle.service?.company?.id?.toString();
        }

        setState(() {
          detectedCompanyId = lookupCompanyId;
          isOperatorLookupConfirmed = lookupCompanyId != null;
        });
      } catch (_) {
        if (!mounted) {
          return;
        }

        setState(() {
          detectedCompanyId = null;
          isOperatorLookupConfirmed = false;
        });
      }
    });
  }

  Future<void> _handleNormalNumber(String number) async {
    _lookupDebounce?.cancel();

    final cleanNumber = number.trim();

    if (cleanNumber.isEmpty) {
      box.write("company_id", "");

      setState(() {
        selectedIndex = -1;
      });

      bundleController.initialpage = 1;
      bundleController.finalList.clear();

      await bundleController.fetchallbundles();

      return;
    }

    final services =
        serviceController.allserviceslist.value.data?.services ?? [];

    String? matchedCompanyId;

    for (final service in services) {
      final companyCodes = service.company?.companycodes ?? [];

      for (final code in companyCodes) {
        final reservedDigit = code.reservedDigit?.toString().trim() ?? "";

        if (reservedDigit.isEmpty) {
          continue;
        }

        final normalizedNumber = cleanNumber.startsWith("0")
            ? cleanNumber.substring(1)
            : cleanNumber;

        final normalizedReservedDigit = reservedDigit.startsWith("0")
            ? reservedDigit.substring(1)
            : reservedDigit;

        final matched =
            cleanNumber.startsWith(reservedDigit) ||
            normalizedNumber.startsWith(normalizedReservedDigit);

        if (matched) {
          matchedCompanyId = service.companyId?.toString();

          break;
        }
      }

      if (matchedCompanyId != null) {
        break;
      }
    }

    if (matchedCompanyId == null) {
      return;
    }

    final currentCompanyId = box.read("company_id")?.toString() ?? "";

    if (currentCompanyId == matchedCompanyId) {
      return;
    }

    await box.write("company_id", matchedCompanyId);

    bundleController.initialpage = 1;
    bundleController.finalList.clear();

    await bundleController.fetchallbundles();
  }

  // Theme values share one surface system with the other ManshorPay pages.
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _soft =>
      _dark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  Widget build(BuildContext context) {
    final overlay = SystemUiOverlayStyle(
      statusBarColor: _bg,
      statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _bg,
      systemNavigationBarIconBrightness: _dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _bg,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

              // Reserve room for the header and bundle list on short screens.
              // The service/operator strip is always built, even while typing.
              const headerHeight = 59.0;
              const bundleListMinHeight = 56.0;
              const sectionGap = 10.0;
              final maxControlPanelHeight =
                  (constraints.maxHeight -
                          headerHeight -
                          bundleListMinHeight -
                          sectionGap)
                      .clamp(0.0, double.infinity)
                      .toDouble();

              return Column(
                children: [
                  _buildHeader(),
                  if (keyboardOpen)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: maxControlPanelHeight,
                      ),
                      child: SingleChildScrollView(
                        // On compact screens, scroll the controls instead of
                        // removing the operator/service or duration filters.
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.manual,
                        child: _buildControlPanel(),
                      ),
                    )
                  else
                    _buildControlPanel(),
                  const SizedBox(height: 10),
                  Expanded(child: _buildBundleList()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final country = box.read('countryName')?.toString() ?? '';
    final title = '$country ${languagesController.tr('INTERNET_PACKAGE')}'
        .trim();
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 9, 15, 12),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: () {
              confirmPinController.numberController.clear();
              mypagecontroller.goBack();
            },
          ),
          const SizedBox(width: 7),
          Expanded(
            child: GestureDetector(
              onTap: () {
                print(box.read("userToken"));
              },
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _text,
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Obx(() {
            final isDark = themeController.isDarkMode.value;
            return _headerButton(
              icon: isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onTap: themeController.toggleTheme,
            );
          }),
          const SizedBox(width: 6),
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
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Icon(icon, color: _text, size: 20),
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Do not replace CustomTextField with a basic TextField: it owns
          // existing phone number formatting, validation and permission UX.
          // There is intentionally no empty Obx wrapper around it.
          CustomTextField(
            confirmPinController: confirmPinController.numberController,
            languageData: languagesController.tr('ENTER_PHONE_NUMBER'),
          ),
          const SizedBox(height: 10),
          _buildOperators(),
          const SizedBox(height: 10),
          _buildDurationFilters(),
        ],
      ),
    );
  }

  Widget _buildOperators() {
    return SizedBox(
      height: 61,
      child: Obx(() {
        final services =
            serviceController.allserviceslist.value.data?.services ?? [];

        final isFullNumber =
            _maximumPhoneLength > 0 &&
            inputNumber.length == _maximumPhoneLength;

        // Original MNP/ported-number filtering preserved.
        final filteredServices = inputNumber.isEmpty
            ? services
            : isOperatorLookupEnabled
            ? services.where((service) {
                final currentCompanyId = service.companyId?.toString() ?? '';
                final isOriginal =
                    originalCompanyId != null &&
                    currentCompanyId == originalCompanyId;
                final isDetected =
                    isFullNumber &&
                    isOperatorLookupConfirmed &&
                    detectedCompanyId != null &&
                    currentCompanyId == detectedCompanyId;
                return isOriginal || isDetected;
              }).toList()
            : services.where((service) {
                return service.company?.companycodes?.any((code) {
                      final reservedDigit =
                          code.reservedDigit?.toString() ?? '';
                      return reservedDigit.isNotEmpty &&
                          inputNumber.startsWith(reservedDigit);
                    }) ??
                    false;
              }).toList();

        if (serviceController.isLoading.value) {
          return Center(
            child: SizedBox(
              height: 19,
              width: 19,
              child: CircularProgressIndicator(strokeWidth: 2, color: _blue),
            ),
          );
        }
        if (filteredServices.isEmpty) {
          return Center(
            child: Text(
              languagesController.tr('NO_DATA_FOUND'),
              style: TextStyle(color: _muted, fontSize: 11),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(filteredServices.length, (index) {
                    final data = filteredServices[index];
                    final currentCompanyId = data.companyId?.toString() ?? '';
                    final isDetectedOperator =
                        isOperatorLookupEnabled &&
                        isOperatorLookupConfirmed &&
                        inputNumber.length == _maximumPhoneLength &&
                        detectedCompanyId != null &&
                        currentCompanyId == detectedCompanyId;
                    final isPorted =
                        isOperatorLookupConfirmed &&
                        inputNumber.length == _maximumPhoneLength &&
                        originalCompanyId != null &&
                        detectedCompanyId != null &&
                        originalCompanyId != detectedCompanyId;
                    final showPortedBadge = isDetectedOperator && isPorted;
                    final isSelected =
                        isOperatorLookupEnabled &&
                            isOperatorLookupConfirmed &&
                            inputNumber.length == _maximumPhoneLength
                        ? isDetectedOperator
                        : selectedIndex == index;
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index == filteredServices.length - 1 ? 0 : 8,
                      ),
                      child: _operatorCard(
                        data: data,
                        index: index,
                        isSelected: isSelected,
                        showPortedBadge: showPortedBadge,
                      ),
                    );
                  }),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _operatorCard({
    required dynamic data,
    required int index,
    required bool isSelected,
    required bool showPortedBadge,
  }) {
    final logo = data.company?.companyLogo?.toString() ?? '';
    final selectedBorder = showPortedBadge
        ? const Color(0xFFE4AA28)
        : isSelected
        ? _blue
        : _border;
    return Material(
      color: isSelected ? _soft : _bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final isFullNumber =
              _maximumPhoneLength > 0 &&
              inputNumber.length == _maximumPhoneLength;
          final shouldLockOperatorSelection =
              isOperatorLookupEnabled &&
              isFullNumber &&
              isOperatorLookupConfirmed;
          if (shouldLockOperatorSelection) return;

          setState(() {
            bundleController.initialpage = 1;
            bundleController.finalList.clear();
            selectedIndex = index;
            box.write('company_id', data.companyId);
          });
          await bundleController.fetchallbundles();
        },
        child: Container(
          width: showPortedBadge ? 76 : 57,
          height: 59,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selectedBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(child: _networkLogo(logo, size: 43)),
              if (showPortedBadge)
                Positioned(
                  right: -3,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4AA28),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      languagesController.tr('PORTED'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (isSelected && !showPortedBadge)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: _blue,
                    size: 14,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _networkLogo(String logo, {double size = 43}) {
    if (logo.trim().isEmpty || logo.toLowerCase() == 'null') {
      return Icon(Icons.sim_card_outlined, color: _blue, size: 22);
    }
    return SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImage(
        imageUrl: logo,
        fit: BoxFit.contain,
        placeholder: (_, __) => Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 1.5, color: _blue),
          ),
        ),
        errorWidget: (_, __, ___) =>
            Icon(Icons.sim_card_outlined, color: _blue, size: 22),
      ),
    );
  }

  Widget _buildDurationFilters() {
    return SizedBox(
      height: 33,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: duration.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, index) {
          final selected = durationSelectedIndex == index;
          return Material(
            color: selected ? _blue : _soft,
            borderRadius: BorderRadius.circular(9),
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () async {
                setState(() => durationSelectedIndex = index);
                box.write('validity_type', duration[index]['Value']);
                bundleController.initialpage = 1;
                bundleController.finalList.clear();

                if (isOperatorLookupEnabled) {
                  final phoneNumber = confirmPinController.numberController.text
                      .trim();
                  final requiredLength = _maximumPhoneLength;
                  if (requiredLength > 0 &&
                      phoneNumber.length == requiredLength) {
                    await _fetchLookupWithNotice(phoneNumber);
                  }
                  return;
                }
                await bundleController.fetchallbundles();
              },
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: selected ? _blue : _border),
                ),
                child: Text(
                  duration[index]['Name'] ?? '',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _text,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _fetchLookupWithNotice(String number) async {
    final before = bundleController.allbundleslist.value;
    final request = ++_noticeRequest;
    _noticeNumber = null;
    await bundleController.fetchlookupbundles(number);
    if (!mounted ||
        request != _noticeRequest ||
        confirmPinController.numberController.text.trim() != number)
      return;
    final response = bundleController.allbundleslist.value;
    if (identical(response, before)) return;
    setState(() {
      _noticeNumber = number;
      _noticeResponse = response;
    });
  }

  int _noticeRequest = 0;

  Widget _buildEmptyPackageCard() {
    final response = bundleController.allbundleslist.value;
    final currentLookup =
        _noticeNumber != null &&
        _noticeNumber == confirmPinController.numberController.text.trim() &&
        identical(_noticeResponse, response);
    final inquiry = currentLookup ? response.payload?.packageInquiry : null;
    final english =
        [
              inquiry?.messageEn,
              inquiry?.message,
              currentLookup ? response.message : null,
            ]
            .whereType<String>()
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty);
    final messages = <String, String?>{
      'EN': english.isEmpty ? null : english.first,
      'FA': inquiry?.messageFa,
      'TR': inquiry?.messageTr,
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: _soft,
            child: Icon(Icons.inventory_2_outlined, color: _blue, size: 30),
          ),
          const SizedBox(height: 14),
          Text(
            'No packages available right now',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final entry in messages.entries)
            if (entry.value?.trim().isNotEmpty == true)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Container(
                      width: 34,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: _blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: _blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(width: 1, height: 22, color: _border),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value!.trim(),
                        textDirection: entry.key == 'FA'
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: TextStyle(
                          color: _text,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 16),
          Text(
            currentLookup
                ? 'Please try another number or check again later.'
                : 'Please check again later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Display the current number's package inquiry messages below the bundles.
  // A top-level response message is used only as an English fallback.
  Map<String, String> _currentPackageInquiryMessages() {
    final response = bundleController.allbundleslist.value;
    final currentLookup =
        _noticeNumber != null &&
        _noticeNumber == confirmPinController.numberController.text.trim() &&
        identical(_noticeResponse, response);

    if (!currentLookup) return {};

    final inquiry = response.payload?.packageInquiry;
    if (inquiry == null) return {};

    final english = [inquiry.messageEn, inquiry.message, response.message]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);

    final rawMessages = <String, String?>{
      'EN': english.isEmpty ? null : english.first,
      'FA': inquiry.messageFa,
      'TR': inquiry.messageTr,
    };

    final messages = <String, String>{};
    for (final entry in rawMessages.entries) {
      final value = entry.value?.trim();
      if (value != null && value.isNotEmpty) {
        messages[entry.key] = value;
      }
    }
    return messages;
  }

  Widget _buildPackageInquiryNoticeCard(Map<String, String> messages) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: _blue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Package inquiry notice',
                  style: TextStyle(
                    color: _text,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          for (final entry in messages.entries)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _soft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  Container(
                    width: 34,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: _blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.key,
                      style: TextStyle(
                        color: _blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(width: 1, height: 22, color: _border),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.value,
                      textDirection: entry.key == 'FA'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: TextStyle(color: _text, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBundleList() {
    return Obx(() {
      final bundles = bundleController.finalList;
      final loading =
          bundleController.isLoading.value ||
          bundleController.isLookupLoading.value;
      final inquiryMessages = _currentPackageInquiryMessages();
      final showInquiryNotice = inquiryMessages.isNotEmpty;

      if (loading && bundles.isEmpty) {
        return Center(child: CircularProgressIndicator(color: _blue));
      }
      if (bundles.isEmpty) {
        return RefreshIndicator(
          color: _blue,
          onRefresh: _pullRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [_buildEmptyPackageCard()],
          ),
        );
      }
      return RefreshIndicator(
        color: _blue,
        onRefresh: _pullRefresh,
        child: ListView.separated(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(15, 2, 15, 26),
          itemCount:
              bundles.length + (showInquiryNotice ? 1 : 0) + (loading ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, index) {
            if (showInquiryNotice && index == bundles.length) {
              return _buildPackageInquiryNoticeCard(inquiryMessages);
            }
            if (index >= bundles.length) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator(color: _blue)),
              );
            }
            return _buildBundleCard(bundles[index]);
          },
        ),
      );
    });
  }

  Widget _buildBundleCard(dynamic data) {
    final logo = data.service?.company?.companyLogo?.toString() ?? '';
    final validity = _validityText(data.validityType?.toString());
    final currency = box.read('currency_code')?.toString() ?? '';
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _validateAndOpenBundle(data),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 47,
                height: 47,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _networkLogo(logo, size: 39),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            data.bundleTitle?.toString() ?? '',
                            style: TextStyle(
                              color: _text,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (validity.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _soft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              validity,
                              style: TextStyle(
                                color: _blue,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _compactPrice(
                            label: languagesController.tr('BUY'),
                            price: data.buyingPrice?.toString() ?? '0',
                            currency: currency,
                            color: AppColors.errorColor,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _compactPrice(
                            label: languagesController.tr('SALE'),
                            price: data.sellingPrice?.toString() ?? '0',
                            currency: currency,
                            color: AppColors.successColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.chevron_right_rounded, color: _muted, size: 17),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compactPrice({
    required String label,
    required String price,
    required String currency,
    required Color color,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(color: _muted, fontSize: 10)),
          PriceTextView(
            price: price,
            textStyle: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (currency.isNotEmpty) ...[
            const SizedBox(width: 3),
            Text(currency, style: TextStyle(color: color, fontSize: 9)),
          ],
        ],
      ),
    );
  }

  void _validateAndOpenBundle(dynamic data) {
    final number = confirmPinController.numberController.text.trim();

    if (number.isEmpty) {
      Fluttertoast.showToast(
        msg: languagesController.tr('ENTER_PHONE_NUMBER'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }

    if (box.read('permission') == 'no' ||
        number.length.toString() != box.read('maxlength').toString()) {
      Fluttertoast.showToast(
        msg: languagesController.tr('ENTER_CORRECT_NUMBER'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }

    box.write('bundleID', data.id.toString());
    _showBundleConfirmationDialog(data);
  }

  void _showBundleConfirmationDialog(dynamic data) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dialogBackground =
            Theme.of(dialogContext).brightness == Brightness.dark
            ? AppColors.darkSurface
            : AppColors.lightSurface;
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 20,
          ),
          backgroundColor: dialogBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(21),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.77,
            ),
            child: Obx(() {
              if (confirmPinController.isLoading.value) {
                return SizedBox(
                  height: 220,
                  child: Center(
                    child: Lottie.asset(
                      'assets/loties/recharge.json',
                      height: 160,
                    ),
                  ),
                );
              }
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDialogHeader(data, dialogContext),
                    const SizedBox(height: 12),
                    _buildPriceBlock(data),
                    const SizedBox(height: 10),
                    _buildPhoneBlock(),
                    const SizedBox(height: 14),
                    _buildPinField(),
                    const SizedBox(height: 16),
                    _buildDialogActions(dialogContext),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildDialogHeader(dynamic data, BuildContext dialogContext) {
    final logo = data.service?.company?.companyLogo?.toString() ?? '';
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _soft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _networkLogo(logo, size: 35),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            data.bundleTitle?.toString() ?? '',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 7),
        _dialogClose(dialogContext),
      ],
    );
  }

  Widget _dialogClose(BuildContext dialogContext) {
    return Material(
      color: _soft,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.pop(dialogContext),
        child: SizedBox(
          height: 32,
          width: 32,
          child: Icon(Icons.close_rounded, color: _text, size: 19),
        ),
      ),
    );
  }

  Widget _buildPriceBlock(dynamic data) {
    final currency = box.read('currency_code')?.toString() ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          _dialogPriceRow(
            label: languagesController.tr('BUY'),
            price: data.buyingPrice?.toString() ?? '0',
            currency: currency,
            accent: AppColors.errorColor,
          ),
          Divider(color: _border, height: 1),
          _dialogPriceRow(
            label: languagesController.tr('SELL'),
            price: data.sellingPrice?.toString() ?? '0',
            currency: currency,
            accent: AppColors.successColor,
          ),
        ],
      ),
    );
  }

  Widget _dialogPriceRow({
    required String label,
    required String price,
    required String currency,
    required Color accent,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: _muted, fontSize: 12)),
          ),
          PriceTextView(
            price: price,
            textStyle: TextStyle(
              color: accent,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          Text(currency, style: TextStyle(color: accent, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildPhoneBlock() {
    return Row(
      children: [
        Icon(Icons.phone_iphone_rounded, color: _blue, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            languagesController.tr('PHONENUMBER'),
            style: TextStyle(color: _muted, fontSize: 11.5),
          ),
        ),
        Flexible(
          child: Text(
            confirmPinController.numberController.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _text,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPinField() {
    return SizedBox(
      width: 185,
      child: TextField(
        controller: confirmPinController.pinController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        maxLength: 4,
        maxLines: 1,
        obscureText: true,
        textAlign: TextAlign.center,
        cursorColor: _blue,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: TextStyle(
          color: _text,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: _bg,
          prefixIcon: Icon(Icons.lock_outline_rounded, color: _blue, size: 19),
          hintText: languagesController.tr('PIN'),
          hintStyle: TextStyle(color: _muted, fontSize: 12),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 12,
          ),
          border: _pinBorder(_border),
          enabledBorder: _pinBorder(_border),
          focusedBorder: _pinBorder(_blue, width: 1.4),
        ),
      ),
    );
  }

  OutlineInputBorder _pinBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildDialogActions(BuildContext dialogContext) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _dialogButton(
            label: languagesController.tr('CONFIRMATION'),
            filled: true,
            icon: Icons.check_circle_outline_rounded,
            onTap: () async {
              if (confirmPinController.isLoading.value) return;
              if (confirmPinController.pinController.text.length != 4) {
                Fluttertoast.showToast(
                  msg: languagesController.tr('ENTER_YOUR_PIN'),
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  timeInSecForIosWeb: 1,
                  backgroundColor: Colors.black,
                  textColor: Colors.white,
                  fontSize: 16,
                );
                return;
              }
              FocusScope.of(dialogContext).unfocus();
              await confirmPinController.placeOrder(dialogContext);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: _dialogButton(
            label: languagesController.tr('CANCEL'),
            filled: false,
            icon: null,
            onTap: () => Navigator.pop(dialogContext),
          ),
        ),
      ],
    );
  }

  Widget _dialogButton({
    required String label,
    required bool filled,
    required IconData? icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: filled ? _blue : _soft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: filled ? Colors.white : _text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _validityText(String? value) {
    switch (value?.toLowerCase()) {
      case 'unlimited':
        return languagesController.tr('UNLIMITED');
      case 'monthly':
        return languagesController.tr('MONTHLY');
      case 'weekly':
        return languagesController.tr('WEEKLY');
      case 'daily':
        return languagesController.tr('DAILY');
      case 'hourly':
        return languagesController.tr('HOURLY');
      case 'nightly':
        return languagesController.tr('NIGHTLY');
      default:
        return '';
    }
  }
}
