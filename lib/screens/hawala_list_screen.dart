import 'package:afrapay/controllers/branch_controller.dart';
import 'package:afrapay/controllers/hawala_cancel_controller.dart';
import 'package:afrapay/controllers/hawala_list_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/helpers/capture_image_helper.dart';
import 'package:afrapay/helpers/share_image_helper.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'create_hawala_screen.dart';

/// Hawala list: compact rows with the existing pagination, details, receipts,
/// share/save actions and cancellation flow preserved.
class HawalaListScreen extends StatefulWidget {
  const HawalaListScreen({super.key});

  @override
  State<HawalaListScreen> createState() => _HawalaListScreenState();
}

class _HawalaListScreenState extends State<HawalaListScreen> {
  final HawalaListController hawalalistController =
      Get.find<HawalaListController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final BranchController branchController = Get.put(BranchController());

  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _tr(String key) => languagesController.tr(key);
  bool get _dark => themeController.isDarkMode.value;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : Colors.white;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    hawalalistController.finalList.clear();
    hawalalistController.initialpage = 1;
    hawalalistController.fetchhawala();
    branchController.fetchallbranch();
    scrollController.addListener(_loadMoreHawala);
  }

  @override
  void dispose() {
    scrollController.removeListener(_loadMoreHawala);
    scrollController.dispose();
    super.dispose();
  }

  void _loadMoreHawala() {
    if (!scrollController.hasClients || hawalalistController.isLoading.value) {
      return;
    }
    final pagination =
        hawalalistController.allhawalalist.value.data?.pagination;
    final totalPages = pagination?.totalPages ?? 0;
    if (totalPages <= 0 || hawalalistController.initialpage >= totalPages) {
      return;
    }
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 80) {
      hawalalistController.initialpage++;
      hawalalistController.fetchhawala();
    }
  }

  Future<void> _refreshHawala() async {
    hawalalistController.finalList.clear();
    hawalalistController.initialpage = 1;
    hawalalistController.fetchhawala();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      languagesController.selectedlan.value;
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
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          backgroundColor: background,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 9, 16, 12),
                  child: _buildNewOrderButton(),
                ),
                Expanded(child: _buildHawalaList()),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _headerAction({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 40,
          width: 40,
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          _headerAction(
            icon: Icons.arrow_back_rounded,
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _tr('HAWALA_ORDER_LIST'),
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
          const SizedBox(width: 9),
          _headerAction(
            icon: _dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            onTap: themeController.toggleTheme,
          ),
          const SizedBox(width: 7),
          _headerAction(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _buildNewOrderButton() {
    return Material(
      color: _accent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => mypagecontroller.changePage(
          const HawalaScreen(),
          isMainPage: false,
        ),
        child: SizedBox(
          height: 47,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 7),
              Text(
                _tr('NEW_ORDER'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHawalaList() {
    return Obx(() {
      final list = hawalalistController.finalList;
      if (hawalalistController.isLoading.value && list.isEmpty) {
        return Center(child: CircularProgressIndicator(color: _accent));
      }
      if (list.isEmpty) {
        return RefreshIndicator(
          onRefresh: _refreshHawala,
          color: _accent,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 75),
              Icon(Icons.receipt_long_outlined, size: 45, color: _muted),
              const SizedBox(height: 12),
              Text(
                _tr('NO_DATA_FOUND'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: _refreshHawala,
        color: _accent,
        child: ListView.separated(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (_, index) => _buildHawalaRow(list[index]),
        ),
      );
    });
  }

  Widget _buildHawalaRow(dynamic data) {
    final status = data.status?.toString() ?? '';
    final statusColor = _hawalaStatusColor(status);
    final hawalaNumber = _displayHawalaNumber(
      data.hawalaCustomNumber?.toString(),
      data.hawalaNumber?.toString(),
    );
    final sender = data.senderName?.toString() ?? '';
    final receiver = data.receiverName?.toString() ?? '';
    final amount = data.hawalaAmount?.toString() ?? '';
    final payable = data.hawalaAmountCurrencyRate?.toString() ?? '';

    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDetailsDialog(data),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 33,
                    width: 33,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(_dark ? .15 : .09),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _hawalaStatusIcon(status),
                      color: statusColor,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      hawalaNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(_dark ? .15 : .09),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _hawalaStatusText(status, languagesController),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sender,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _muted,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: _accent,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      receiver,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _muted,
                      ),
                    ),
                  ),
                ],
              ),
              if (amount.isNotEmpty || payable.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_tr('HAWALA_AMOUNT')}: $amount',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (payable.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${_tr('PAYABLE_AMOUNT')}: $payable',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailsDialog(dynamic data) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 22),
        child: HawalaDetailsDialog(
          id: data.id?.toString(),
          hawalaNumber: data.hawalaNumber?.toString(),
          hawalaCustomNumber: data.hawalaCustomNumber?.toString(),
          status: data.status?.toString(),
          branchID: data.hawalaBranchId?.toString(),
          senderName: data.senderName?.toString(),
          receiverName: data.receiverName?.toString(),
          fatherName: data.receiverFatherName?.toString(),
          idcardnumber: data.receiverIdCardNumber?.toString(),
          amount: data.hawalaAmount?.toString(),
          hawalacurrencyRate: data.hawalaAmountCurrencyRate?.toString(),
          hawalacurrencyCode: data.hawalaAmountCurrencyCode?.toString(),
          resellercurrencyCode: data.resellerPreferedCurrencyCode?.toString(),
          resellCurrencyRate: data.resellerPreferedCurrencyRate?.toString(),
          paidbysender: data.commissionPaidBySender?.toString(),
          paidbyreceiver: data.commissionPaidByReceiver?.toString(),
        ),
      ),
    );
  }
}

/// Kept as a public widget because other screens may use this receipt dialog.
class HawalaDetailsDialog extends StatelessWidget {
  HawalaDetailsDialog({
    super.key,
    this.id,
    this.hawalaNumber,
    this.hawalaCustomNumber,
    this.status,
    this.branchID,
    this.senderName,
    this.receiverName,
    this.fatherName,
    this.idcardnumber,
    this.amount,
    this.hawalacurrencyRate,
    this.hawalacurrencyCode,
    this.resellercurrencyCode,
    this.resellCurrencyRate,
    this.paidbysender,
    this.paidbyreceiver,
  });

  final String? id;
  final String? hawalaNumber;
  final String? hawalaCustomNumber;
  final String? status;
  final String? branchID;
  final String? senderName;
  final String? receiverName;
  final String? fatherName;
  final String? idcardnumber;
  final String? amount;
  final String? hawalacurrencyRate;
  final String? hawalacurrencyCode;
  final String? resellercurrencyCode;
  final String? resellCurrencyRate;
  final String? paidbysender;
  final String? paidbyreceiver;

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final BranchController branchController = Get.put(BranchController());
  final CancelHawalaController cancelHawalaController = Get.put(
    CancelHawalaController(),
  );

  final RxBool isOpen = true.obs;
  final GlobalKey captureKey = GlobalKey();
  final GlobalKey shareKey = GlobalKey();

  String _tr(String key) => languagesController.tr(key);

  dynamic _findBranch() {
    try {
      final branches =
          branchController.allbranch.value.data?.hawalabranches ?? [];
      for (final item in branches) {
        if (item.id.toString() == branchID.toString()) return item;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? AppColors.darkSurface : Colors.white;
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = dark ? AppColors.primaryLight : AppColors.primaryColor;
    final statusValue = status ?? '';
    final statusColor = _hawalaStatusColor(statusValue);
    final displayNumber = _displayHawalaNumber(
      hawalaCustomNumber,
      hawalaNumber,
    );

    return Container(
      constraints: const BoxConstraints(maxHeight: 690),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: border),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(dark ? .16 : .10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    _hawalaStatusIcon(statusValue),
                    color: statusColor,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _hawalaStatusText(statusValue, languagesController),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Material(
                  color: dark
                      ? AppColors.darkBackground
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(Icons.close_rounded, size: 20, color: text),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            // Keep both original keys and helper methods. Captures deliberately
            // stay white, with dark text, in either app theme.
            RepaintBoundary(
              key: captureKey,
              child: RepaintBoundary(
                key: shareKey,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFE3E9F3)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/icons/logo.png', height: 42),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _hawalaStatusIcon(statusValue),
                              color: statusColor,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _hawalaStatusText(
                                statusValue,
                                languagesController,
                              ),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _receiptLine(
                        _tr('HAWALA_NUMBER'),
                        displayNumber,
                        emphasize: true,
                      ),
                      const SizedBox(height: 9),
                      _receiptLine(
                        _tr('HAWALA_AMOUNT'),
                        amount ?? '',
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(height: 9),
                      _receiptLine(_tr('SENDER_NAME'), senderName ?? ''),
                      const SizedBox(height: 9),
                      _receiptLine(_tr('RECEIVER_NAME'), receiverName ?? ''),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F7FF),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Obx(() {
                          final branch = _findBranch();
                          return Column(
                            children: [
                              _receiptLine(
                                _tr('BRANCH'),
                                branch?.name?.toString() ?? '',
                                compact: true,
                              ),
                              const SizedBox(height: 8),
                              _receiptLine(
                                _tr('ADDRESS'),
                                branch?.address?.toString() ?? '',
                                compact: true,
                              ),
                              const SizedBox(height: 8),
                              _receiptLine(
                                _tr('PHONE_NUMBER'),
                                branch?.phoneNumber?.toString() ?? '',
                                compact: true,
                              ),
                            ],
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: _dialogButton(
                    label: _tr('SAVE_TO_GALLERY'),
                    icon: Icons.download_rounded,
                    filled: false,
                    dark: dark,
                    onTap: () => capturePng(captureKey),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _dialogButton(
                    label: _tr('SHARE'),
                    icon: Icons.share_rounded,
                    filled: true,
                    dark: dark,
                    onTap: () => captureImageFromWidgetAsFile(shareKey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Obx(() {
              if (isOpen.value && statusValue.toLowerCase() != 'pending') {
                return const SizedBox.shrink();
              }
              if (isOpen.value) {
                return _dialogButton(
                  label: _tr('CANCEL_ORDER'),
                  icon: Icons.close_rounded,
                  filled: false,
                  dark: dark,
                  danger: true,
                  onTap: () => isOpen.value = false,
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _dialogButton(
                      label: _tr('NO'),
                      filled: false,
                      dark: dark,
                      onTap: () => isOpen.value = true,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _dialogButton(
                      label: _tr('YES'),
                      filled: true,
                      dark: dark,
                      danger: true,
                      onTap: () {
                        cancelHawalaController.cancelnow(id);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 9),
            _dialogButton(
              label: _tr('CLOSE'),
              filled: false,
              dark: dark,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptLine(
    String label,
    String value, {
    bool compact = false,
    bool emphasize = false,
    Color? color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF71829B),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
              color: color ?? const Color(0xFF172B4D),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dialogButton({
    required String label,
    required bool filled,
    required bool dark,
    required VoidCallback onTap,
    IconData? icon,
    bool danger = false,
  }) {
    final foreground = dark ? AppColors.darkText : AppColors.lightText;
    final outline = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final buttonColor = danger
        ? (filled ? AppColors.errorColor : AppColors.errorColor.withOpacity(.1))
        : (filled
              ? (dark ? AppColors.primaryLight : AppColors.primaryColor)
              : (dark ? AppColors.darkBackground : AppColors.lightBackground));
    final labelColor = filled
        ? Colors.white
        : (danger ? AppColors.errorColor : foreground);

    return Material(
      color: buttonColor,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 43,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: filled || danger ? null : Border.all(color: outline),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: labelColor, size: 16),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _displayHawalaNumber(String? customNumber, String? regularNumber) {
  if (customNumber != null &&
      customNumber.trim().isNotEmpty &&
      customNumber.toLowerCase() != 'null') {
    return customNumber;
  }
  return regularNumber ?? '';
}

Color _hawalaStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return const Color(0xFFE0A51B);
    case 'confirmed':
      return const Color(0xFF16A374);
    default:
      return const Color(0xFFE45454);
  }
}

IconData _hawalaStatusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Icons.schedule_rounded;
    case 'confirmed':
      return Icons.check_circle_outline_rounded;
    default:
      return Icons.cancel_outlined;
  }
}

String _hawalaStatusText(String status, LanguagesController controller) {
  switch (status.toLowerCase()) {
    case 'pending':
      return controller.tr('PENDING');
    case 'confirmed':
      return controller.tr('CONFIRMED');
    default:
      return controller.tr('REJECTED');
  }
}
