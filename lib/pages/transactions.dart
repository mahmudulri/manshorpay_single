import 'dart:ui' show FontFeature;

import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/transaction_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

/// ManshorPay transactions screen.
/// Keeps the existing GetX transaction API and GetStorage filter parameters.
/// Uses compact transaction rows and a separate, scrollable filter bottom sheet.
class Transactions extends StatefulWidget {
  const Transactions({super.key});

  @override
  State<Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<Transactions> {
  final TransactionController transactionController =
      Get.find<TransactionController>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();

  final GetStorage box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final RxString selectedOrderStatus = ''.obs;
  final RxString selectedCategoryType = ''.obs;
  final RxString selectedPurposeType = ''.obs;
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);

  static const List<Map<String, String>> categoryType = [
    {'titleKey': 'ADMIN_TO_RESELLER', 'value': 'admin-reseller'},
    {'titleKey': 'RESELLER_TO_ADMIN', 'value': 'reseller-subreseller'},
  ];

  static const List<Map<String, String>> purposeType = [
    {'titleKey': 'ORDER', 'value': 'order'},
    {'titleKey': 'MONEY_TRANSFER', 'value': 'money'},
  ];

  final NumberFormat amountFormatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: 2,
  );

  String _tr(String key) => languagesController.tr(key);

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;

  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _fieldBackground =>
      _dark ? AppColors.darkBackground : AppColors.primaryExtraLight;

  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  String get _currencyCode => box.read('currency_code')?.toString() ?? '';

  int get _activeFilterCount {
    int count = 0;
    if (selectedOrderStatus.value.isNotEmpty) count++;
    if (selectedCategoryType.value.isNotEmpty) count++;
    if (selectedPurposeType.value.isNotEmpty) count++;
    if (startDate.value != null) count++;
    if (endDate.value != null) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();

    // Keep the original filter-storage contract used by the API service.
    box.write('transactiontype', '');
    box.write('category', '');
    box.write('purpose', '');
    box.write('startdate', '');
    box.write('enddate', '');

    transactionController.fetchTransactionData();
  }

  Future<void> _refresh() async {
    transactionController.fetchTransactionData();
    // Original fetch method is invoked without awaiting a Future.
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (pickerContext, child) => Theme(
        data: Theme.of(pickerContext).copyWith(
          colorScheme: Theme.of(pickerContext).colorScheme.copyWith(
            primary: AppColors.primaryColor,
            onPrimary: Colors.white,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );

    if (picked == null) return;

    startDate.value = picked;
    box.write(
      'startdate',
      '&filter_startdate=${DateFormat('yyyy-MM-dd').format(picked)}',
    );

    if (endDate.value != null && endDate.value!.isBefore(picked)) {
      endDate.value = null;
      box.write('enddate', '');
    }
  }

  Future<void> pickEndDate(BuildContext context) async {
    if (startDate.value == null) {
      Get.snackbar(
        _tr('WARNING'),
        _tr('SELECT_START_DATE_FIRST'),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.primaryColor,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? startDate.value!,
      firstDate: startDate.value!,
      lastDate: DateTime(2100),
      builder: (pickerContext, child) => Theme(
        data: Theme.of(pickerContext).copyWith(
          colorScheme: Theme.of(pickerContext).colorScheme.copyWith(
            primary: AppColors.primaryColor,
            onPrimary: Colors.white,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );

    if (picked == null) return;

    endDate.value = picked;
    box.write(
      'enddate',
      '&filter_enddate=${DateFormat('yyyy-MM-dd').format(picked)}',
    );
  }

  void _removeFilter() {
    selectedOrderStatus.value = '';
    selectedCategoryType.value = '';
    selectedPurposeType.value = '';
    startDate.value = null;
    endDate.value = null;

    box.write('transactiontype', '');
    box.write('category', '');
    box.write('purpose', '');
    box.write('startdate', '');
    box.write('enddate', '');

    transactionController.fetchTransactionData();
  }

  void _applyFilter(BuildContext sheetContext) {
    transactionController.fetchTransactionData();
    Navigator.of(sheetContext).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark;
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: DrawerWidget(),
        resizeToAvoidBottomInset: false,
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _buildHeader(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFilterToolbar(),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primaryColor,
                  onRefresh: _refresh,
                  child: _buildTransactionList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // HEADER: profile / title / theme toggle / drawer
  // ------------------------------------------------------------------
  Widget _buildHeader() {
    return Row(
      children: [
        Obx(() {
          final String imageUrl =
              dashboardController
                  .alldashboardData
                  .value
                  .data
                  ?.userInfo
                  ?.profileImageUrl
                  ?.toString() ??
              '';
          final hasImage = imageUrl.isNotEmpty;

          return Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryColor.withOpacity(0.23),
                width: 1.5,
              ),
            ),
            child: ClipOval(
              child: ColoredBox(
                color: _fieldBackground,
                child: hasImage
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_rounded,
                          color: AppColors.primaryColor,
                        ),
                      )
                    : const Icon(
                        Icons.person_rounded,
                        color: AppColors.primaryColor,
                      ),
              ),
            ),
          );
        }),
        const SizedBox(width: 11),
        Expanded(
          child: Obx(() {
            languagesController.selectedlan.value;
            return Text(
              _tr('TRANSACTIONS'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            );
          }),
        ),
        const SizedBox(width: 6),
        Obx(() {
          final isDark = themeController.isDarkMode.value;
          return _topIcon(
            tooltip: isDark ? 'Light Mode' : 'Dark Mode',
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            onTap: () => themeController.toggleTheme(),
          );
        }),
        const SizedBox(width: 8),
        _topIcon(
          tooltip: 'Menu',
          icon: Icons.menu_rounded,
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ],
    );
  }

  Widget _topIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 43,
            height: 43,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _accent, size: 21),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // COMPACT FILTER TOOLBAR (opens an independent sheet)
  // ------------------------------------------------------------------
  Widget _buildFilterToolbar() {
    return Obx(() {
      final active = _activeFilterCount;
      languagesController.selectedlan.value;
      return Material(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: _showFilterSheet,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _dark
                        ? AppColors.primaryColor.withOpacity(0.17)
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.tune_rounded, color: _accent, size: 20),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    _tr('FILTER_TRANSACTION'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (active > 0) ...[
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    height: 22,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$active',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Icon(Icons.keyboard_arrow_right_rounded, color: _muted),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.87,
            ),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(sheetContext).padding.bottom + 22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _border,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _tr('FILTER_TRANSACTION'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _text,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: Icon(Icons.close_rounded, color: _muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _filterLabel(_tr('TYPE')),
                  const SizedBox(height: 9),
                  Obx(() {
                    final selected = selectedOrderStatus.value;
                    return Row(
                      children: [
                        _typeChip(_tr('ALL'), '', selected),
                        const SizedBox(width: 8),
                        _typeChip(_tr('CREDIT'), 'credit', selected),
                        const SizedBox(width: 8),
                        _typeChip(_tr('DEBIT'), 'debit', selected),
                      ],
                    );
                  }),
                  const SizedBox(height: 18),
                  _filterLabel(_tr('SELECT_CATEGORY')),
                  const SizedBox(height: 8),
                  _buildFilterDropdown(
                    selectedValue: selectedCategoryType,
                    items: categoryType,
                    onChanged: (value) {
                      selectedCategoryType.value = value ?? '';
                      box.write(
                        'category',
                        value == null || value.isEmpty
                            ? ''
                            : '&filter_transactioncategory=$value',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _filterLabel(_tr('SELECT_PURPOSE')),
                  const SizedBox(height: 8),
                  _buildFilterDropdown(
                    selectedValue: selectedPurposeType,
                    items: purposeType,
                    onChanged: (value) {
                      selectedPurposeType.value = value ?? '';
                      box.write(
                        'purpose',
                        value == null || value.isEmpty
                            ? ''
                            : '&filter_transactionpurpose=$value',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _filterLabel(_tr('START_DATE'))),
                      const SizedBox(width: 12),
                      Expanded(child: _filterLabel(_tr('END_DATE'))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _dateBox(
                          date: startDate,
                          placeholder: _tr('START_DATE'),
                          onTap: () => pickStartDate(sheetContext),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateBox(
                          date: endDate,
                          placeholder: _tr('END_DATE'),
                          onTap: () => pickEndDate(sheetContext),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 23),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              _removeFilter();
                              Navigator.of(sheetContext).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _accent,
                              side: BorderSide(color: _border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              _tr('REMOVE_FILTER'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _applyFilter(sheetContext),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              _tr('APPLY_FILTER'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterLabel(String label) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: _text,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _typeChip(String title, String value, String selected) {
    final active = value == selected;
    return Expanded(
      child: Material(
        color: active ? AppColors.primaryColor : _fieldBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            selectedOrderStatus.value = value;
            box.write(
              'transactiontype',
              value.isEmpty ? '' : '&filter_transactiontype=$value',
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? AppColors.primaryColor : _border,
              ),
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? Colors.white : _muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required RxString selectedValue,
    required List<Map<String, String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: _fieldBackground,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: Obx(() {
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedValue.value,
            isExpanded: true,
            dropdownColor: _surface,
            borderRadius: BorderRadius.circular(13),
            icon: Icon(Icons.expand_more_rounded, color: _accent, size: 21),
            style: TextStyle(
              color: _text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            items: [
              DropdownMenuItem<String>(
                value: '',
                child: Text(_tr('ALL'), style: TextStyle(color: _text)),
              ),
              ...items.map((item) {
                return DropdownMenuItem<String>(
                  value: item['value'],
                  child: Text(
                    _tr(item['titleKey']!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _text, fontSize: 13),
                  ),
                );
              }),
            ],
            onChanged: onChanged,
          ),
        );
      }),
    );
  }

  Widget _dateBox({
    required Rx<DateTime?> date,
    required String placeholder,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _fieldBackground,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Obx(() {
                  final picked = date.value;
                  return Text(
                    picked == null
                        ? placeholder
                        : DateFormat('dd/MM/yyyy').format(picked),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: picked == null ? _muted : _text,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  );
                }),
              ),
              const SizedBox(width: 3),
              Icon(Icons.calendar_today_outlined, size: 16, color: _accent),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // LIST: small-height rows, not tall multi-section cards
  // ------------------------------------------------------------------
  Widget _buildTransactionList() {
    return Obx(() {
      languagesController.selectedlan.value;

      if (transactionController.isLoading.value) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 250,
              child: Center(child: CircularProgressIndicator(color: _accent)),
            ),
          ],
        );
      }

      final transactions =
          transactionController
              .alltransactionlist
              .value
              .data
              ?.resellerBalanceTransactions ??
          [];

      if (transactions.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _fieldBackground,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: _accent,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _tr('NO_DATA_FOUND'),
                    style: TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }

      return ListView.separated(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: transactions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, index) => _buildTransactionTile(transactions[index]),
      );
    });
  }

  Widget _buildTransactionTile(dynamic data) {
    final bool isDebit = data.status.toString().toLowerCase() == 'debit';
    final accent = isDebit ? AppColors.errorColor : AppColors.successColor;
    final tint = accent.withOpacity(_dark ? 0.14 : 0.09);
    final name = data.reseller?.resellerName?.toString() ?? '';
    final amount = double.tryParse(data.amount.toString()) ?? 0;
    final formattedAmount = amountFormatter.format(amount.abs());
    final dateText = _formatTransactionDate(data.createdAt);

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _showTransactionDetails(data),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 75),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isDebit ? Icons.north_east_rounded : Icons.south_west_rounded,
                  size: 21,
                  color: accent,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name.trim().isEmpty ? '-' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      dateText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${isDebit ? '-' : '+'}$formattedAmount'
                        '${_currencyCode.isEmpty ? '' : ' $_currencyCode'}',
                        maxLines: 1,
                        style: TextStyle(
                          color: accent,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        isDebit ? _tr('DEBIT') : _tr('CREDIT'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTransactionDate(dynamic createdAt) {
    if (createdAt == null || createdAt.toString().isEmpty) return '-';
    try {
      final date = DateTime.parse(createdAt.toString()).toLocal();
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return createdAt.toString();
    }
  }

  String _formatTransactionTime(dynamic createdAt) {
    if (createdAt == null || createdAt.toString().isEmpty) return '-';
    try {
      final date = DateTime.parse(createdAt.toString()).toLocal();
      return DateFormat('hh:mm a').format(date);
    } catch (_) {
      return '-';
    }
  }

  // ------------------------------------------------------------------
  // TRANSACTION DETAILS: modern compact bottom sheet
  // ------------------------------------------------------------------
  void _showTransactionDetails(dynamic data) {
    final bool isDebit = data.status.toString().toLowerCase() == 'debit';
    final accent = isDebit ? AppColors.errorColor : AppColors.successColor;
    final amount = double.tryParse(data.amount.toString()) ?? 0;
    final name = data.reseller?.resellerName?.toString() ?? '';
    final date = _formatTransactionDate(data.createdAt);
    final time = _formatTransactionTime(data.createdAt);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        bottom: false,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(sheetContext).padding.bottom + 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(_dark ? 0.16 : 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDebit
                        ? Icons.north_east_rounded
                        : Icons.south_west_rounded,
                    color: accent,
                    size: 29,
                  ),
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${isDebit ? '-' : '+'}${amountFormatter.format(amount.abs())}'
                    '${_currencyCode.isEmpty ? '' : ' $_currencyCode'}',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 25,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(_dark ? 0.15 : 0.09),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isDebit ? _tr('DEBIT') : _tr('CREDIT'),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _fieldBackground,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      _detailRow(
                        icon: Icons.person_outline_rounded,
                        label: _tr('NAME'),
                        value: name.trim().isEmpty ? '-' : name,
                      ),
                      Divider(color: _border, height: 1),
                      _detailRow(
                        icon: Icons.calendar_today_outlined,
                        label: _tr('DATE'),
                        value: date,
                      ),
                      Divider(color: _border, height: 1),
                      _detailRow(
                        icon: Icons.access_time_rounded,
                        label: _tr('TIME'),
                        value: time,
                      ),
                      Divider(color: _border, height: 1),
                      _detailRow(
                        icon: Icons.swap_horiz_rounded,
                        label: _tr('TRANSACTION_TYPE'),
                        value: isDebit ? _tr('DEBIT') : _tr('CREDIT'),
                        valueColor: accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      _tr('CLOSE'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _muted),
          const SizedBox(width: 11),
          Expanded(
            child: Text(label, style: TextStyle(color: _muted, fontSize: 12)),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? _text,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
