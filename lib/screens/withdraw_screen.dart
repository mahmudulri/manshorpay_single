import 'package:afrapay/controllers/withdrawlist_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'create_withdraw_screen.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final WithdrawlistController withdrawlistController = Get.put(
    WithdrawlistController(),
  );
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Expansion is UI-only and does not change the API data or controller state.
  final Set<int> _expandedRows = <int>{};

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _isDark ? const Color(0xFF0B1426) : const Color(0xFFF5F8FE);
  Color get _surface => _isDark ? const Color(0xFF14213A) : Colors.white;
  Color get _textColor =>
      _isDark ? const Color(0xFFEAF1FC) : const Color(0xFF172B4D);
  Color get _secondaryText =>
      _isDark ? const Color(0xFFA1B1CB) : const Color(0xFF71829B);
  Color get _border =>
      _isDark ? const Color(0xFF2B3C58) : const Color(0xFFE1E9F5);
  Color get _subtleSurface =>
      _isDark ? const Color(0xFF192C48) : const Color(0xFFF3F7FF);
  Color get _accent => AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    withdrawlistController.fetchlist();
  }

  Future<void> _refreshWithdrawals() async {
    if (mounted) {
      setState(_expandedRows.clear);
    }
    // Keep the existing controller API (fetchlist is not assumed to return a
    // Future). The delay matches the original pull-to-refresh behaviour.
    withdrawlistController.fetchlist();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: _background,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildCreateWithdrawButton(),
              const SizedBox(height: 12),
              Expanded(child: _buildWithdrawList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: NText(
              text: languagesController.tr('WITHDRAW'),
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          width: 40,
          child: Icon(icon, color: _textColor, size: 21),
        ),
      ),
    );
  }

  Widget _buildCreateWithdrawButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Material(
        color: _accent,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            mypagecontroller.changePage(
              CreateWithdrawScreen(),
              isMainPage: false,
            );
          },
          child: SizedBox(
            height: 48,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_card_rounded,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: NText(
                    text: languagesController.tr('NEW_WITHDRAW_REQUEST'),
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWithdrawList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Obx(() {
        if (withdrawlistController.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: _accent));
        }

        final requests =
            withdrawlistController
                .allwithdrawlist
                .value
                .data
                ?.withdrawRequests ??
            [];

        if (requests.isEmpty) {
          return RefreshIndicator(
            color: _accent,
            onRefresh: _refreshWithdrawals,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(0, 75, 0, 24),
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        height: 64,
                        width: 64,
                        decoration: BoxDecoration(
                          color: _subtleSurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: _accent,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 14),
                      NText(
                        text: languagesController.tr('NO_DATA_FOUND'),
                        color: _secondaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: _accent,
          onRefresh: _refreshWithdrawals,
          child: ListView.separated(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) =>
                _buildWithdrawRow(requests[index], index),
          ),
        );
      }),
    );
  }

  Widget _buildWithdrawRow(dynamic request, int index) {
    final status = _safeValue(request.status);
    final statusColor = _statusColor(status);
    final expanded = _expandedRows.contains(index);
    final amount = _safeValue(request.amount, fallback: '0');
    final commission = _safeValue(request.commissionAmount, fallback: '0');
    final netAmount = _safeValue(request.netAmount, fallback: '0');

    return Material(
      color: _surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: expanded ? _accent.withOpacity(0.35) : _border),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (expanded) {
              _expandedRows.remove(index);
            } else {
              _expandedRows.add(index);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 39,
                    width: 39,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(_isDark ? 0.16 : 0.09),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      _statusIcon(status),
                      size: 20,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NText(
                          text: languagesController.tr('NET_AMOUNT'),
                          color: _secondaryText,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        const SizedBox(height: 3),
                        NText(
                          text: netAmount,
                          color: _textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: _statusBadge(status, statusColor)),
                  const SizedBox(width: 5),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _secondaryText,
                      size: 21,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: _subtleSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryAmount(
                        label: languagesController.tr('AMOUNT'),
                        value: amount,
                        color: _textColor,
                      ),
                    ),
                    Container(height: 29, width: 1, color: _border),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryAmount(
                        label: languagesController.tr('COMMISSION'),
                        value: commission,
                        color: const Color(0xFFE0A51B),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: expanded
                    ? _buildExpandedDetails(request)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryAmount({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NText(
          text: label,
          color: _secondaryText,
          fontSize: 9.5,
          fontWeight: FontWeight.w500,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        NText(
          text: value,
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _statusBadge(String status, Color statusColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(_isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: NText(
        text: _statusText(status),
        color: statusColor,
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildExpandedDetails(dynamic request) {
    final bank = request.bankDetails;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Divider(color: _border, height: 1),
        if (bank != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.account_balance_outlined, size: 17, color: _accent),
              const SizedBox(width: 8),
              Expanded(
                child: NText(
                  text: languagesController.tr('BANK_DETAILS'),
                  color: _textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          _detailRow(
            languagesController.tr('BANK_NAME'),
            _safeValue(bank.bankName, fallback: 'N/A'),
          ),
          const SizedBox(height: 9),
          _detailRow(
            languagesController.tr('ACCOUNT_HOLDER'),
            _safeValue(bank.accountHolderName, fallback: 'N/A'),
          ),
          const SizedBox(height: 9),
          _detailRow(
            languagesController.tr('ACCOUNT_NUMBER'),
            _safeValue(bank.accountNumber, fallback: 'N/A'),
          ),
          if (_safeValue(bank.iban).isNotEmpty) ...[
            const SizedBox(height: 9),
            _detailRow(languagesController.tr('IBAN'), _safeValue(bank.iban)),
          ],
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _subtleSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _detailRow(
                languagesController.tr('CREATED'),
                _formatDate(request.createdAt),
              ),
              const SizedBox(height: 9),
              _detailRow(
                languagesController.tr('UPDATED'),
                _formatDate(request.updatedAt),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: NText(
            text: label,
            color: _secondaryText,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: NText(
            text: value,
            color: _textColor,
            fontSize: 10.8,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.end,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _safeValue(dynamic value, {String fallback = ''}) {
    final result = value?.toString().trim() ?? '';
    if (result.isEmpty || result.toLowerCase() == 'null') {
      return fallback;
    }
    return result;
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'N/A';
    if (value is DateTime) return DateFormat('dd MMM yyyy').format(value);
    final text = _safeValue(value);
    if (text.isEmpty) return 'N/A';
    final parsed = DateTime.tryParse(text);
    return parsed == null ? text : DateFormat('dd MMM yyyy').format(parsed);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
        return const Color(0xFF16A374);
      case 'pending':
        return const Color(0xFFE0A51B);
      case 'rejected':
      case 'cancelled':
      case 'canceled':
        return const Color(0xFFE45454);
      default:
        return _isDark ? const Color(0xFF91B9F5) : AppColors.primaryColor;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
        return Icons.check_circle_outline_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      case 'rejected':
      case 'cancelled':
      case 'canceled':
        return Icons.cancel_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  String _statusText(String status) {
    if (status.isEmpty) return '';
    switch (status.toLowerCase()) {
      case 'pending':
        return languagesController.tr('PENDING');
      case 'completed':
        return languagesController.tr('COMPLETED');
      case 'rejected':
        return languagesController.tr('REJECTED');
      default:
        return status.toUpperCase();
    }
  }
}
