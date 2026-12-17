import 'package:afrapay/controllers/payments_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/screens/create_payments_screen.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  final PaymentsController paymentsController = Get.put(PaymentsController());
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : Colors.white;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _blueSoft =>
      _dark ? const Color(0xFF1B3154) : AppColors.primaryExtraLight;

  @override
  void initState() {
    super.initState();
    paymentsController.fetchpayments();
  }

  Future<void> _refreshPayments() async {
    paymentsController.fetchpayments();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  @override
  Widget build(BuildContext context) {
    final overlay = SystemUiOverlayStyle(
      statusBarColor: _background,
      statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: _dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: _background,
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
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 18),
              _buildCreateReceiptAction(),
              const SizedBox(height: 15),
              Expanded(child: _buildReceiptList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 0),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              languagesController.tr('PAYMENT_RECEIPT_REQUEST'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _headerButton(
            icon: Icons.menu_rounded,
            tooltip: 'Menu',
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: _border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 22, color: _blue),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateReceiptAction() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            mypagecontroller.changePage(
              const CreatePaymentsScreen(),
              isMainPage: false,
            );
          },
          child: SizedBox(
            width: double.infinity,
            height: 49,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, size: 20, color: Colors.white),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    languagesController.tr('ADD_NEW_RECEIPT'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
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

  Widget _buildReceiptList() {
    return Obx(() {
      final payments =
          paymentsController.allpaymentslist.value.data?.payments ?? [];

      if (paymentsController.isLoading.value && payments.isEmpty) {
        return Center(
          child: CircularProgressIndicator(color: _blue, strokeWidth: 2.4),
        );
      }

      if (payments.isEmpty) {
        return RefreshIndicator(
          color: _blue,
          onRefresh: _refreshPayments,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 66, 16, 30),
            children: [
              Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: _blueSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: 29,
                      color: _blue,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    languagesController.tr('NO_DATA_FOUND'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: _blue,
        onRefresh: _refreshPayments,
        child: ListView.separated(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          itemCount: payments.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _buildReceiptRow(payments[index]),
        ),
      );
    });
  }

  Widget _buildReceiptRow(dynamic data) {
    final String status = data.status?.toString() ?? '';
    final String method = data.paymentMethod?.methodName?.toString() ?? '';
    final String performedBy = data.performedByName?.toString() ?? '';
    final String amount = data.amount?.toString() ?? '';
    final String currency = data.currency?.symbol?.toString() ?? '';
    final String date = _formatDate(data.paymentDate?.toString());
    final Color statusColor = _receiptStatusColor(status);

    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showPaymentDialog(data),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 21,
                  color: _blue,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      method.isEmpty
                          ? languagesController.tr('PAYMENT_METHOD')
                          : method,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (performedBy.isNotEmpty &&
                        performedBy.toLowerCase() != 'null') ...[
                      const SizedBox(height: 3),
                      Text(
                        performedBy,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: _muted),
                      ),
                    ],
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: _muted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 116),
                    child: Text(
                      '$amount $currency'.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  _StatusPill(
                    label: _statusText(status),
                    color: statusColor,
                    dark: _dark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentDialog(dynamic data) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: PaymentDialog(
          status: data.status,
          paymentMethod: data.paymentMethod?.methodName,
          amount: data.amount,
          performedByName: data.performedByName,
          currency: data.currency?.code,
          notes: data.notes,
          date: data.paymentDate,
          image1: data.paymentImageUrl,
          image2: data.extraImage1Url,
          image3: data.extraImage2Url,
        ),
      ),
    );
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return languagesController.tr('PENDING');
      case 'completed':
        return languagesController.tr('COMPLETED');
      default:
        return languagesController.tr('REJECTED');
    }
  }
}

class PaymentDialog extends StatelessWidget {
  const PaymentDialog({
    super.key,
    this.status,
    this.paymentMethod,
    this.amount,
    this.performedByName,
    this.notes,
    this.currency,
    this.date,
    this.image1,
    this.image2,
    this.image3,
  });

  final dynamic status;
  final dynamic paymentMethod;
  final dynamic amount;
  final dynamic performedByName;
  final dynamic notes;
  final dynamic currency;
  final dynamic date;
  final dynamic image1;
  final dynamic image2;
  final dynamic image3;

  LanguagesController get _languages => Get.find<LanguagesController>();

  String _clean(dynamic value) {
    final result = value?.toString().trim() ?? '';
    return result.toLowerCase() == 'null' ? '' : result;
  }

  String _statusText(String statusValue) {
    switch (statusValue.toLowerCase()) {
      case 'pending':
        return _languages.tr('PENDING');
      case 'completed':
        return _languages.tr('COMPLETED');
      default:
        return _languages.tr('REJECTED');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = isDark ? AppColors.primaryLight : AppColors.primaryColor;
    final statusValue = _clean(status);
    final statusColor = _receiptStatusColor(statusValue);
    final amountText = '${_clean(amount)} ${_clean(currency)}'.trim();
    final availableImages = [
      _clean(image1),
      _clean(image2),
      _clean(image3),
    ].where((image) => image.isNotEmpty).toList();

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  height: 39,
                  width: 39,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(isDark ? 0.15 : 0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _receiptStatusIcon(statusValue),
                    color: statusColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _languages.tr('PAYMENT_RECEIPT_REQUEST'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: muted),
                  tooltip: _languages.tr('CLOSE'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    amountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: text,
                      fontWeight: FontWeight.w800,
                      fontSize: 21,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusPill(
                  label: _statusText(statusValue),
                  color: statusColor,
                  dark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF192A45)
                    : AppColors.primaryExtraLight,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _detailsRow(
                    _languages.tr('PAYMENT_METHOD'),
                    _clean(paymentMethod),
                    muted: muted,
                    text: text,
                  ),
                  const SizedBox(height: 10),
                  _detailsRow(
                    _languages.tr('PERFORMED_BY'),
                    _clean(performedByName),
                    muted: muted,
                    text: text,
                  ),
                  if (_clean(notes).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _detailsRow(
                      _languages.tr('NOTES'),
                      _clean(notes),
                      muted: muted,
                      text: text,
                    ),
                  ],
                  const SizedBox(height: 10),
                  _detailsRow(
                    _languages.tr('DATE'),
                    _formatDate(_clean(date)),
                    muted: muted,
                    text: text,
                  ),
                ],
              ),
            ),
            if (availableImages.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(
                _languages.tr('UPLOAD_IMAGES'),
                style: TextStyle(
                  color: text,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 94,
                child: Row(
                  children: [
                    for (var i = 0; i < availableImages.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _ReceiptThumb(
                          url: availableImages[i],
                          background: surface,
                          border: border,
                          accent: accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  _languages.tr('CLOSE'),
                  style: TextStyle(
                    color: accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsRow(
    String label,
    String value, {
    required Color muted,
    required Color text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: TextStyle(fontSize: 11, color: muted)),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: text,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptThumb extends StatelessWidget {
  const _ReceiptThumb({
    required this.url,
    required this.background,
    required this.border,
    required this.accent,
  });

  final String url;
  final Color background;
  final Color border;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: border),
      ),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: accent,
            size: 25,
          ),
        ),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: accent),
            ),
          );
        },
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.dark,
  });

  final String label;
  final Color color;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(dark ? 0.16 : 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Color _receiptStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return const Color(0xFFE0A51B);
    case 'completed':
      return const Color(0xFF16A374);
    default:
      return const Color(0xFFE45454);
  }
}

IconData _receiptStatusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Icons.schedule_rounded;
    case 'completed':
      return Icons.check_circle_outline_rounded;
    default:
      return Icons.cancel_outlined;
  }
}

String _formatDate(String? raw) {
  if (raw == null || raw.trim().isEmpty || raw.toLowerCase() == 'null') {
    return '';
  }
  final parsed = DateTime.tryParse(raw);
  return parsed == null ? raw : DateFormat('dd MMM yyyy').format(parsed);
}
