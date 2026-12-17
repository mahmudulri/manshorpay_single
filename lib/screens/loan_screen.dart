import 'package:afrapay/controllers/loanlist_controller.dart';
import 'package:afrapay/controllers/request_loan_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

/// Compact loan request history with the existing loan request API and
/// response fields preserved. No extra filters or API calls are introduced.
class RequestLoanScreen extends StatefulWidget {
  const RequestLoanScreen({super.key});

  @override
  State<RequestLoanScreen> createState() => _RequestLoanScreenState();
}

class _RequestLoanScreenState extends State<RequestLoanScreen> {
  final LoanlistController loanlistController = Get.put(LoanlistController());
  final RequestLoanController requestLoanController = Get.put(
    RequestLoanController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int? _expandedIndex;

  String _tr(String key) => languagesController.tr(key);
  bool get _dark => themeController.isDarkMode.value;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _softBlue =>
      _dark ? const Color(0xFF1A3154) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();
    loanlistController.fetchLoan();
  }

  Future<void> _refreshLoans() async {
    if (mounted) setState(() => _expandedIndex = null);
    loanlistController.fetchLoan();
    // Preserve the controller's original refresh behavior.
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Update the current screen if the user changes language or app theme.
      languagesController.selectedlan.value;
      final isDark = themeController.isDarkMode.value;
      final background = _bg;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: background,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          resizeToAvoidBottomInset: true,
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: _buildNewRequestButton(),
                ),
                Expanded(child: _buildLoanList()),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 0),
      child: Row(
        children: [
          _headerAction(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _tr('LOAN_REQUEST'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _headerAction(
            icon: Icons.menu_rounded,
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    const radius = BorderRadius.all(Radius.circular(13));
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: _accent, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildNewRequestButton() {
    return SizedBox(
      width: double.infinity,
      height: 47,
      child: ElevatedButton.icon(
        onPressed: _showLoanRequestDialog,
        icon: const Icon(Icons.add_rounded, size: 19),
        label: Text(
          _tr('ADD_NEW_REQUEST'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _buildLoanList() {
    return Obx(() {
      final loading = loanlistController.isLoading.value;
      final loans =
          loanlistController.allloanlist.value.data?.balances?.data ?? [];

      if (loading && loans.isEmpty) {
        return Center(child: CircularProgressIndicator(color: _accent));
      }

      if (loans.isEmpty) {
        return RefreshIndicator(
          color: _accent,
          onRefresh: _refreshLoans,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 74, 18, 20),
            children: [
              Column(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color: _softBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: _accent,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _tr('NO_DATA_FOUND'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: _accent,
        onRefresh: _refreshLoans,
        child: ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: loans.length,
          separatorBuilder: (context, index) => const SizedBox(height: 9),
          itemBuilder: (context, index) => _buildLoanRow(loans[index], index),
        ),
      );
    });
  }

  Widget _buildLoanRow(dynamic data, int index) {
    final status = data.status?.toString() ?? '';
    final statusColor = _statusColor(status);
    final amount = data.amount?.toString() ?? '';
    final currencySymbol = data.currency?.symbol?.toString() ?? '';
    final currencyCode = data.currency?.code?.toString() ?? '';
    final remaining = data.remainingBalance?.toString() ?? '';
    final type = data.transactionType?.toString() ?? '';
    final notes = data.description?.toString() ?? '';
    final createdAt = _formatDate(data.createdAt?.toString());
    final expanded = _expandedIndex == index;

    const radius = BorderRadius.all(Radius.circular(15));

    // Material is the card's actual painted background; InkWell is its child.
    // This prevents the ListTile / ink-splash invisibility assertion.
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _expandedIndex = expanded ? null : index);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 11, 11),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        height: 38,
                        width: 38,
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(_dark ? 0.16 : 0.09),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _statusIcon(status),
                          color: statusColor,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$amount $currencySymbol'.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(_dark ? 0.15 : 0.09),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _statusText(status),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 14,
                        color: _muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${_tr('REMAINING_BALANCE')}: '
                          '$remaining $currencyCode',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: _accent,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: expanded
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(height: 1, color: _border),
                        const SizedBox(height: 11),
                        _detailRow(_tr('TRANSACTION_TYPE'), type),
                        const SizedBox(height: 10),
                        _detailRow(
                          _tr('REMAINING_BALANCE'),
                          '$remaining $currencyCode'.trim(),
                        ),
                        if (notes.trim().isNotEmpty &&
                            notes.toLowerCase() != 'null') ...[
                          const SizedBox(height: 10),
                          _detailRow(_tr('NOTES'), notes),
                        ],
                        const SizedBox(height: 10),
                        _detailRow(_tr('DATE'), createdAt),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: _text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  void _showLoanRequestDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        // The scrollable Dialog prevents overflow when the keyboard opens.
        return Obx(() {
          languagesController.selectedlan.value;
          themeController.isDarkMode.value;
          final loading = requestLoanController.isLoading.value;

          return Dialog(
            backgroundColor: _surface,
            surfaceTintColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: _border),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _softBlue,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: _accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _tr('ENTER_LOAN_AMOUNT'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: loading
                            ? null
                            : () => Navigator.pop(dialogContext),
                        icon: Icon(Icons.close_rounded, color: _muted),
                        tooltip: 'Close',
                        iconSize: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Text(
                    _tr('AMOUNT'),
                    style: TextStyle(
                      color: _text,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: requestLoanController.amountController,
                    enabled: !loading,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    cursorColor: _accent,
                    style: TextStyle(
                      color: _text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _surface,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      prefixIcon: Icon(
                        Icons.payments_outlined,
                        color: _accent,
                        size: 20,
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            box.read('currency_code')?.toString() ?? '',
                            style: TextStyle(
                              color: _accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      hintText: _tr('ENTER_AMOUNT'),
                      hintStyle: TextStyle(color: _muted, fontSize: 13),
                      border: _inputBorder(),
                      enabledBorder: _inputBorder(),
                      focusedBorder: _inputBorder(color: _accent, width: 1.4),
                      disabledBorder: _inputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: loading
                              ? null
                              : () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _text,
                            side: BorderSide(color: _border),
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _tr('CANCEL'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: loading ? null : _submitLoanRequest,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primaryColor
                                .withOpacity(0.65),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: loading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        _tr('PLEASE_WAIT'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  _tr('SUBMIT'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  OutlineInputBorder _inputBorder({Color? color, double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color ?? _border, width: width),
    );
  }

  void _submitLoanRequest() {
    if (requestLoanController.amountController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: _tr('FILL_DATA_CORRECTLY'),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16,
      );
      return;
    }

    // Existing API flow; the controller still owns the result/navigation.
    requestLoanController.requestloan();
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate == 'null' || rawDate.trim().isEmpty) {
      return '';
    }
    final parsed = DateTime.tryParse(rawDate);
    return parsed == null ? rawDate : DateFormat('dd MMM yyyy').format(parsed);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFD99A24);
      case 'completed':
        return const Color(0xFF16A374);
      default:
        return const Color(0xFFE45454);
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'completed':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.undo_rounded;
    }
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return _tr('PENDING');
      case 'completed':
        return _tr('COMPLETED');
      default:
        return _tr('ROLLBACKED');
    }
  }
}
