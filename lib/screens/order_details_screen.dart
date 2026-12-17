import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/helpers/capture_image_helper.dart';
import 'package:afrapay/helpers/localtime_helper.dart';
import 'package:afrapay/helpers/share_image_helper.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

/// Compact pay-slip style order receipt.
///
/// Existing constructor arguments, price visibility, receipt capture,
/// image sharing and date/time helpers are retained.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    this.createDate,
    this.status,
    this.rejectReason,
    this.companyName,
    this.bundleTitle,
    this.rechargebleAccount,
    this.validityType,
    this.sellingPrice,
    this.buyingPrice,
    this.orderID,
    this.resellerName,
    this.resellerPhone,
    this.companyLogo,
    this.amount,
  });

  final String? createDate;
  final String? status;
  final String? rejectReason;
  final String? companyName;
  final String? bundleTitle;
  final String? rechargebleAccount;
  final String? validityType;
  final String? sellingPrice;
  final String? buyingPrice;
  final String? orderID;
  final String? resellerName;
  final String? resellerPhone;
  final String? companyLogo;
  final String? amount;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GetStorage box = GetStorage();

  final GlobalKey _captureKey = GlobalKey();
  final GlobalKey shareKey = GlobalKey();

  bool showPrice = false;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? AppColors.darkBackground : AppColors.lightBackground;

  Color get _surface =>
      _isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get _foreground => _isDark ? AppColors.darkText : AppColors.lightText;

  Color get _secondary =>
      _isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

  Color get _border => _isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get _softBlue => _isDark
      ? AppColors.primaryColor.withOpacity(0.18)
      : AppColors.primarySoft;

  Color get _blueText =>
      _isDark ? AppColors.primaryLight : AppColors.primaryColor;

  String _tr(String key) => languagesController.tr(key);

  String _clean(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || text.toLowerCase() == 'null' ? '-' : text;
  }

  bool get isPending => widget.status == '0';
  bool get isConfirmed => widget.status == '1';

  Color get statusColor {
    if (isPending) return AppColors.warningColor;
    if (isConfirmed) return AppColors.successColor;
    return AppColors.errorColor;
  }

  Color get statusSoftColor => statusColor.withOpacity(_isDark ? 0.16 : 0.10);

  IconData get statusIcon {
    if (isPending) return Icons.schedule_rounded;
    if (isConfirmed) return Icons.check_circle_rounded;
    return Icons.cancel_rounded;
  }

  String get statusText {
    if (isPending) return _tr('PENDING');
    if (isConfirmed) return _tr('CONFIRMED');
    return _tr('REJECTED');
  }

  String get validityText {
    switch (widget.validityType?.toLowerCase().trim()) {
      case 'yearly':
        return _tr('YEARLY');
      case 'unlimited':
        return _tr('UNLIMITED');
      case 'monthly':
        return _tr('MONTHLY');
      case 'weekly':
        return _tr('WEEKLY');
      case 'daily':
        return _tr('DAILY');
      case 'hourly':
        return _tr('HOURLY');
      case 'nightly':
        return _tr('NIGHTLY');
      default:
        return '';
    }
  }

  String get currencyCode => box.read('currency_code')?.toString() ?? '';

  String get formattedSellingPrice {
    final value = double.tryParse(widget.sellingPrice ?? '') ?? 0;
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: '',
      decimalDigits: 2,
    ).format(value);
  }

  String get _dateText {
    final value = widget.createDate;
    if (value == null || value.isEmpty || value == 'null') return '-';
    try {
      return convertToDate(value);
    } catch (_) {
      return value;
    }
  }

  String get _timeText {
    final value = widget.createDate;
    if (value == null || value.isEmpty || value == 'null') return '-';
    try {
      return convertToLocalTime(value);
    } catch (_) {
      return '-';
    }
  }

  String get _companyLogo {
    final value = widget.companyLogo?.trim() ?? '';
    return value.toLowerCase() == 'null' ? '' : value;
  }

  bool get _hasRejectedReason {
    final reason = widget.rejectReason?.trim() ?? '';
    return !isPending &&
        !isConfirmed &&
        reason.isNotEmpty &&
        reason.toLowerCase() != 'null';
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Read both observables so localized text and theme changes rebuild.
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;

      final dark = _isDark;
      final background = _background;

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
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: RepaintBoundary(
                          key: _captureKey,
                          child: RepaintBoundary(
                            key: shareKey,
                            child: _buildReceiptCard(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _buildBottomActions(),
              ],
            ),
          ),
        ),
      );
    });
  }

  // -----------------------------------------------------------
  // Header: back, title, theme and price visibility
  // -----------------------------------------------------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          _headerButton(
            tooltip: 'Back',
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _tr('ORDER_DETAILS'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _foreground,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _headerButton(
            tooltip: themeController.isDarkMode.value
                ? 'Light Mode'
                : 'Dark Mode',
            icon: themeController.isDarkMode.value
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            onTap: () => themeController.toggleTheme(),
          ),
          const SizedBox(width: 8),
          _headerButton(
            tooltip: showPrice ? 'Hide price' : 'Show price',
            icon: showPrice
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            onTap: () => setState(() => showPrice = !showPrice),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required String tooltip,
    required IconData icon,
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
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Icon(icon, color: _blueText, size: 21),
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // Compact pay-slip paper. No duplicate order ID or brand headline.
  // -----------------------------------------------------------

  Widget _buildReceiptCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.12 : 0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A slim blue rule instead of a tall promotional header.
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryDark,
                  AppColors.primaryColor,
                  AppColors.primaryLight,
                ],
              ),
            ),
          ),
          _buildStatusStrip(),
          _buildProductSection(),
          _buildPerforation(),
          _buildSlipInformation(),
          if (showPrice) _buildVisiblePrice(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildStatusStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 9),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: statusSoftColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 18),
              ),
              const SizedBox(width: 9),
              Text(
                statusText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: statusColor,
                ),
              ),
            ],
          ),
          if (_hasRejectedReason) ...[
            const SizedBox(height: 9),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: statusSoftColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.rejectReason!.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11.5,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 40,
            width: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: _companyLogo.isEmpty
                  ? Icon(Icons.sim_card_outlined, color: _blueText, size: 20)
                  : Image.network(
                      _companyLogo,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.sim_card_outlined,
                        color: _blueText,
                        size: 20,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _clean(widget.bundleTitle),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _foreground,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _clean(widget.companyName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _secondary, fontSize: 11.5),
                ),
              ],
            ),
          ),
          if (validityText.isNotEmpty) ...[
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: _softBlue,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                validityText,
                maxLines: 1,
                style: TextStyle(
                  color: _blueText,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Receipt-style punched edges and a dotted tearing line.
  Widget _buildPerforation() {
    return SizedBox(
      height: 20,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 16,
            right: 16,
            top: 9,
            child: SizedBox(
              height: 1,
              child: CustomPaint(painter: _ReceiptDashPainter(color: _border)),
            ),
          ),
          Positioned(
            left: -9,
            top: 1,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: _background,
                shape: BoxShape.circle,
                border: Border.all(color: _border, width: 0.5),
              ),
            ),
          ),
          Positioned(
            right: -9,
            top: 1,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: _background,
                shape: BoxShape.circle,
                border: Border.all(color: _border, width: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlipInformation() {
    final senderPhone = _clean(widget.resellerPhone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 7, 17, 3),
      child: Column(
        children: [
          // Order ID is shown here once only, never under the status.
          _informationRow(
            _tr('ORDER_ID'),
            'MP#-${_clean(widget.orderID)}',
            emphasized: true,
          ),
          const SizedBox(height: 10),
          _informationRow(_tr('DATE'), _dateText),
          const SizedBox(height: 10),
          _informationRow(_tr('TIME'), _timeText),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Container(height: 1, color: _border),
          ),
          _informationRow(
            _tr('PHONE_NUMBER'),
            _clean(widget.rechargebleAccount),
            emphasized: true,
          ),
          const SizedBox(height: 10),
          _informationRow(_tr('SENDER'), _clean(widget.resellerName)),
          if (senderPhone != '-') ...[
            const SizedBox(height: 10),
            _informationRow(_tr('PHONE_NUMBER'), senderPhone),
          ],
        ],
      ),
    );
  }

  Widget _buildVisiblePrice() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 12, 17, 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: _softBlue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.payments_outlined, color: _blueText, size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _tr('PRICE'),
                style: TextStyle(
                  color: _secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: Text(
                '$formattedSellingPrice $currencyCode',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: _blueText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _informationRow(
    String title,
    String value, {
    bool emphasized = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            title,
            style: TextStyle(
              color: _secondary,
              fontSize: 11.5,
              height: 1.25,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          flex: 6,
          child: Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: emphasized ? _blueText : _foreground,
              fontSize: emphasized ? 12.5 : 12,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }

  // -----------------------------------------------------------
  // Save / Share / Close (original callbacks remain intact)
  // -----------------------------------------------------------

  Widget _buildBottomActions() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding + 8),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.10 : 0.035),
            blurRadius: 17,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: () => capturePng(_captureKey),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: _border),
                          foregroundColor: _blueText,
                          backgroundColor: _isDark
                              ? AppColors.darkBackground
                              : AppColors.primaryExtraLight,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 19),
                        label: Text(
                          _tr('SAVE_TO_GALLERY'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => captureImageFromWidgetAsFile(shareKey),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(Icons.ios_share_rounded, size: 19),
                        label: Text(
                          _tr('SHARE'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 33,
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: _secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _tr('CLOSE'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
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

class _ReceiptDashPainter extends CustomPainter {
  final Color color;

  const _ReceiptDashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    var x = 0.0;
    while (x < size.width) {
      final end = (x + dashWidth) < size.width ? (x + dashWidth) : size.width;
      canvas.drawLine(Offset(x, 0), Offset(end, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _ReceiptDashPainter oldDelegate) =>
      oldDelegate.color != color;
}
