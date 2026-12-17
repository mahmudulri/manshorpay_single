import 'dart:async';

import 'package:afrapay/controllers/dashboard_controller.dart';
import 'package:afrapay/controllers/drawer_controller.dart';
import 'package:afrapay/controllers/order_list_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/helpers/capture_image_helper.dart';
import 'package:afrapay/helpers/localtime_helper.dart';
import 'package:afrapay/helpers/share_image_helper.dart';
import 'package:afrapay/screens/order_details_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/contact_dialogbox.dart';
import 'package:afrapay/widgets/logoutbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../widgets/drawer.dart';

/// ManshorPay Orders — compact, theme-aware order list.
/// Keeps the existing API, GetStorage filter keys, pagination and detail route.
class Orders extends StatefulWidget {
  const Orders({super.key});

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  final OrderlistController orderlistController =
      Get.find<OrderlistController>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final MyDrawerController drawerController = Get.put(MyDrawerController());
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  final ScrollController scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Timer? _debounce;
  String _selectedStatus = '';
  DateTime? _selectedDate;

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _field =>
      _dark ? AppColors.darkBackground : AppColors.primaryExtraLight;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);
  String get _currency => box.read('currency_code')?.toString() ?? '';

  static final NumberFormat _amountFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    // Preserve the original filter storage contract used by the API service.
    box.write('date', '');
    box.write('orderstatus', '');
    box.write('search_target', '');
    orderlistController.finalList.clear();
    orderlistController.initialpage = 1;
    orderlistController.fetchOrderlistdata();
    scrollController.addListener(_loadMore);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    scrollController.removeListener(_loadMore);
    scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reloadOrders() async {
    orderlistController.finalList.clear();
    orderlistController.initialpage = 1;
    orderlistController.fetchOrderlistdata();
    // The original controller exposes its loading state rather than a
    // guaranteed Future; keep the pull-to-refresh behavior compatible.
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  void _loadMore() {
    if (!scrollController.hasClients || orderlistController.isLoading.value) {
      return;
    }
    final totalItems =
        orderlistController.allorderlist.value.payload?.pagination.totalItems ??
        0;
    if (orderlistController.finalList.length >= totalItems) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 120) {
      orderlistController.initialpage++;
      orderlistController.fetchOrderlistdata();
    }
  }

  void _onSearchChanged(String input) {
    setState(() {}); // Show/hide the inline search clear button.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      box.write('search_target', input.trim());
      _reloadOrders();
    });
  }

  Future<void> _clearFilters() async {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedStatus = '';
      _selectedDate = null;
    });
    box.write('date', '');
    box.write('orderstatus', '');
    box.write('search_target', '');
    await _reloadOrders();
  }

  int get _filterCount =>
      (_selectedStatus.isEmpty ? 0 : 1) + (_selectedDate == null ? 0 : 1);

  Future<void> _openFilters() async {
    String draftStatus = _selectedStatus;
    DateTime? draftDate = _selectedDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            final surface = dark
                ? AppColors.darkSurface
                : AppColors.lightSurface;
            final foreground = dark ? AppColors.darkText : AppColors.lightText;
            final muted = dark
                ? AppColors.darkSecondaryText
                : AppColors.lightSecondaryText;
            final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
            final field = dark
                ? AppColors.darkBackground
                : AppColors.primaryExtraLight;

            Future<void> chooseDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: draftDate ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setSheetState(() => draftDate = picked);
            }

            Widget statusChip(String value, String label) {
              final selected = draftStatus == value;
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => setSheetState(() => draftStatus = value),
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
                backgroundColor: field,
                selectedColor: AppColors.primaryColor,
                side: BorderSide(
                  color: selected ? AppColors.primaryColor : border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(context).viewInsets.bottom +
                    MediaQuery.of(context).padding.bottom +
                    20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            _tr('ORDERS'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: foreground,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close_rounded, color: muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      _tr('ORDER_STATUS'),
                      style: TextStyle(
                        color: foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        statusChip('', _tr('ALL')),
                        statusChip('order_status=0', _tr('PENDING')),
                        statusChip('order_status=1', _tr('CONFIRMED')),
                        statusChip('order_status=2', _tr('REJECTED')),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _tr('DATE'),
                      style: TextStyle(
                        color: foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: field,
                      borderRadius: BorderRadius.circular(13),
                      child: InkWell(
                        onTap: chooseDate,
                        borderRadius: BorderRadius.circular(13),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                color: AppColors.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  draftDate == null
                                      ? _tr('DATE')
                                      : DateFormat(
                                          'dd MMM yyyy',
                                        ).format(draftDate!),
                                  style: TextStyle(
                                    color: draftDate == null
                                        ? muted
                                        : foreground,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              if (draftDate != null)
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      setSheetState(() => draftDate = null),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: muted,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _clearFilters();
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              side: BorderSide(color: border),
                            ),
                            child: Text(_tr('REMOVE_FILTER')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedStatus = draftStatus;
                                _selectedDate = draftDate;
                              });
                              box.write('orderstatus', draftStatus);
                              box.write(
                                'date',
                                draftDate == null
                                    ? ''
                                    : 'selected_date=${DateFormat('yyyy-MM-dd').format(draftDate!)}',
                              );
                              Navigator.pop(context);
                              _reloadOrders();
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(_tr('APPLY_FILTER')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark;
    final background = _bg;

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
      child: Obx(() {
        languagesController.selectedlan.value;
        final deactivated =
            dashboardController.deactiveStatus.value.trim().toLowerCase() ==
            'deactivated';
        if (deactivated) return _buildDeactivatedScreen();

        return Scaffold(
          key: _scaffoldKey,
          drawer: DrawerWidget(),
          resizeToAvoidBottomInset: true,
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
                  child: _buildHeader(),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSearchBar(),
                ),
                if (_filterCount > 0) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _activeFiltersRow(),
                  ),
                ],
                const SizedBox(height: 12),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primaryColor,
                    onRefresh: _reloadOrders,
                    child: _buildOrdersList(),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Obx(() {
          final imageUrl = dashboardController
              .alldashboardData
              .value
              .data
              ?.userInfo
              ?.profileImageUrl;
          final hasImage = imageUrl != null && imageUrl.isNotEmpty;
          return Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _border, width: 1.5),
              color: _surface,
            ),
            clipBehavior: Clip.antiAlias,
            child: hasImage
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.person_rounded, color: _accent),
                  )
                : Icon(Icons.person_rounded, color: _accent),
          );
        }),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            _tr('ORDERS'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.35,
            ),
          ),
        ),
        _headerIcon(
          icon: themeController.isDarkMode.value
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          tooltip: themeController.isDarkMode.value
              ? 'Light Mode'
              : 'Dark Mode',
          onTap: themeController.toggleTheme,
        ),
        const SizedBox(width: 8),
        _headerIcon(
          icon: Icons.menu_rounded,
          tooltip: 'Menu',
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ],
    );
  }

  Widget _headerIcon({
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
            height: 42,
            width: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 21),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                const SizedBox(width: 13),
                Icon(Icons.search_rounded, color: _muted, size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.search,
                    cursorColor: AppColors.primaryColor,
                    style: TextStyle(color: _text, fontSize: 13.5),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: _tr('SEARCH_BY_PHOENUMBER'),
                      hintStyle: TextStyle(color: _muted, fontSize: 12.5),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _debounce?.cancel();
                      _searchController.clear();
                      setState(() {});
                      box.write('search_target', '');
                      _reloadOrders();
                    },
                    icon: Icon(Icons.close_rounded, color: _muted, size: 18),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 9),
        Material(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _openFilters,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 48,
              width: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                  if (_filterCount > 0)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.warningColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _activeFiltersRow() {
    final chips = <Widget>[];
    if (_selectedStatus.isNotEmpty) {
      final key = _selectedStatus == 'order_status=0'
          ? 'PENDING'
          : _selectedStatus == 'order_status=1'
          ? 'CONFIRMED'
          : 'REJECTED';
      chips.add(_activeFilterChip(_tr(key)));
    }
    if (_selectedDate != null) {
      chips.add(
        _activeFilterChip(DateFormat('dd MMM yyyy').format(_selectedDate!)),
      );
    }
    chips.add(
      InkWell(
        onTap: _clearFilters,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Text(
            _tr('REMOVE_FILTER'),
            style: const TextStyle(
              color: AppColors.primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: chips),
    );
  }

  Widget _activeFilterChip(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _dark ? AppColors.darkSurface : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _accent,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    return Obx(() {
      // Reads the reactive loading flag and any observable list internals.
      final loading = orderlistController.isLoading.value;
      final orders = orderlistController.finalList;
      if (loading && orders.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 270,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            ),
          ],
        );
      }
      if (orders.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: _field,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      size: 30,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    _tr('NO_DATA_FOUND'),
                    textAlign: TextAlign.center,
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
        controller: scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
        itemCount: orders.length + (loading ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index >= orders.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            );
          }
          return _buildOrderItem(orders[index]);
        },
      );
    });
  }

  // Compact item: order id/status, target/date, and buy/sell in only three rows.
  Widget _buildOrderItem(dynamic data) {
    final status = data.status?.toString() ?? '';
    final pending = status == '0';
    final confirmed = status == '1';
    final Color statusColor = pending
        ? AppColors.warningColor
        : confirmed
        ? AppColors.successColor
        : AppColors.errorColor;
    final String statusLabel = pending
        ? _tr('PENDING')
        : confirmed
        ? _tr('CONFIRMED')
        : _tr('REJECTED');
    final IconData statusIcon = pending
        ? Icons.schedule_rounded
        : confirmed
        ? Icons.check_rounded
        : Icons.close_rounded;
    final buying =
        double.tryParse(data.bundle?.buyingPrice?.toString() ?? '') ?? 0;
    final selling =
        double.tryParse(data.bundle?.sellingPrice?.toString() ?? '') ?? 0;
    final target = data.rechargebleAccount?.toString() ?? '';
    final date = _formatDate(data.createdAt);

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _openOrderDetails(data),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_dark ? 0.06 : 0.025),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(_dark ? 0.16 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusIcon, color: statusColor, size: 20),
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
                            '${_tr('ORDER_ID')} #${data.id ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _text,
                              fontSize: 12.8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(_dark ? 0.15 : 0.09),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_iphone_rounded,
                          color: _muted,
                          size: 12.5,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            target.isEmpty ? '-' : target,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w500,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          date,
                          maxLines: 1,
                          style: TextStyle(color: _muted, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${_tr('BUY')}: ${_amountFormat.format(buying)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: _muted, fontSize: 10.5),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          flex: 2,
                          child: Text(
                            '${_tr('SELL')}: ${_amountFormat.format(selling)} $_currency',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              Icon(Icons.chevron_right_rounded, color: _muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return '-';
    try {
      return DateFormat(
        'dd MMM yy',
      ).format(DateTime.parse(value.toString()).toLocal());
    } catch (_) {
      return value.toString();
    }
  }

  void _openOrderDetails(dynamic data) {
    // Keep all original route inputs and the detail-screen behavior.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          createDate: data.createdAt.toString(),
          status: data.status.toString(),
          rejectReason: data.rejectReason.toString(),
          companyName:
              data.bundle?.service?.company?.companyName?.toString() ?? '',
          bundleTitle: data.bundle?.bundleTitle?.toString() ?? '',
          rechargebleAccount: data.rechargebleAccount?.toString() ?? '',
          validityType: data.bundle?.validityType?.toString() ?? '',
          sellingPrice: data.bundle?.sellingPrice?.toString() ?? '',
          buyingPrice: data.bundle?.buyingPrice?.toString() ?? '',
          orderID: data.id?.toString() ?? '',
          resellerName:
              dashboardController
                  .alldashboardData
                  .value
                  .data
                  ?.userInfo
                  ?.contactName
                  ?.toString() ??
              '',
          resellerPhone:
              dashboardController.alldashboardData.value.data?.userInfo?.phone
                  ?.toString() ??
              '',
          companyLogo:
              data.bundle?.service?.company?.companyLogo?.toString() ?? '',
        ),
      ),
    );
  }

  Widget _buildDeactivatedScreen() {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.lock_person_outlined,
                    color: AppColors.errorColor,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  dashboardController.deactiveStatus.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _text,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  dashboardController.deactivateMessage.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 13.5, height: 1.5),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: ElevatedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        contentPadding: EdgeInsets.zero,
                        content: ContactDialogBox(),
                      ),
                    ),
                    icon: const Icon(Icons.support_agent_rounded),
                    label: Text(_tr('CONTACTUS')),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      contentPadding: EdgeInsets.zero,
                      content: LogoutDialogBox(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.errorColor,
                  ),
                  label: Text(
                    _tr('LOGOUT'),
                    style: const TextStyle(color: AppColors.errorColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Public dialog retained for all existing usages elsewhere in the project.
/// Its screenshot/share boundaries and constructor parameters are unchanged.
class DetailsDialog extends StatelessWidget {
  DetailsDialog({
    super.key,
    this.status,
    this.bundletitle,
    this.phoneNumber,
    this.sellingPrice,
    this.orderId,
    this.imagelink,
    this.date,
  });

  final String? status;
  final String? bundletitle;
  final String? phoneNumber;
  final String? sellingPrice;
  final String? orderId;
  final String? imagelink;
  final String? date;

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final GetStorage box = GetStorage();
  final GlobalKey catpureKey = GlobalKey();
  final GlobalKey shareKey = GlobalKey();

  String _tr(String key) => languagesController.tr(key);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final statusValue = status ?? '';
    final pending = statusValue == '0';
    final confirmed = statusValue == '1';
    final statusColor = pending
        ? AppColors.warningColor
        : confirmed
        ? AppColors.successColor
        : AppColors.errorColor;
    final statusText = pending
        ? _tr('PENDING')
        : confirmed
        ? _tr('CONFIRMED')
        : _tr('REJECTED');

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 615),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: RepaintBoundary(
                key: catpureKey,
                child: RepaintBoundary(
                  key: shareKey,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 62,
                          width: 62,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Icon(
                            pending
                                ? Icons.schedule_rounded
                                : confirmed
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: statusColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 17),
                        _receiptRow(
                          _tr('BUNDLE_TITLE'),
                          bundletitle ?? '-',
                          text,
                          muted,
                        ),
                        _receiptDivider(border),
                        _receiptRow(
                          _tr('PHONENUMBER'),
                          phoneNumber ?? '-',
                          text,
                          muted,
                        ),
                        _receiptDivider(border),
                        _receiptRow(
                          _tr('SELLING_PRICE'),
                          '${sellingPrice ?? '-'} ${box.read('currency_code')?.toString() ?? ''}',
                          text,
                          muted,
                        ),
                        _receiptDivider(border),
                        _receiptRow(
                          _tr('ORDER_ID'),
                          orderId ?? '-',
                          text,
                          muted,
                        ),
                        _receiptDivider(border),
                        if (imagelink != null &&
                            imagelink!.trim().isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imagelink!,
                              height: 52,
                              width: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(height: 9),
                        ],
                        _receiptRow(
                          _tr('DATE'),
                          convertToDate(date.toString()),
                          text,
                          muted,
                        ),
                        _receiptDivider(border),
                        _receiptRow(
                          _tr('TIME'),
                          convertToLocalTime(date.toString()),
                          text,
                          muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => capturePng(catpureKey),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    _tr('SAVE_TO_GALLERY'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => captureImageFromWidgetAsFile(shareKey),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(
                    _tr('SHARE'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              _tr('CLOSE'),
              style: const TextStyle(color: AppColors.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptDivider(Color border) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: border),
  );

  Widget _receiptRow(String label, String value, Color text, Color muted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 11.5, color: muted)),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
