import 'package:afrapay/controllers/transferlist_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'create_transfer_screen.dart';

/// Compact commission transfer history.
/// Preserves the existing TransferlistController API and page navigation.
class CommissionTransferScreen extends StatefulWidget {
  const CommissionTransferScreen({super.key});

  @override
  State<CommissionTransferScreen> createState() =>
      _CommissionTransferScreenState();
}

class _CommissionTransferScreenState extends State<CommissionTransferScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final TransferlistController transferlistController = Get.put(
    TransferlistController(),
  );
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  final Set<Object> _expandedRequests = <Object>{};
  String _search = '';

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _bg => _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _blueSoft =>
      _dark ? AppColors.primaryColor.withOpacity(0.18) : AppColors.primarySoft;

  @override
  void initState() {
    super.initState();
    transferlistController.fetchdata();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshTransfers() async {
    transferlistController.fetchdata();
    // Keep compatibility if fetchdata() returns void instead of Future.
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  void _createTransfer() {
    FocusManager.instance.primaryFocus?.unfocus();
    mypagecontroller.changePage(CreateTransferScreen(), isMainPage: false);
  }

  @override
  Widget build(BuildContext context) {
    // BaseScreen keeps its own navigation. Apply the keyboard inset only here,
    // without resizing the nested Scaffold a second time.
    final double keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    return Obx(() {
      // Update translated text and theme button when app settings change.
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;
      final bool dark = _dark;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: _bg,
          systemNavigationBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const DrawerWidget(),
          resizeToAvoidBottomInset: false,
          backgroundColor: _bg,
          body: SafeArea(
            bottom: false,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: keyboardInset),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildSearchAndAction(),
                  const SizedBox(height: 14),
                  Expanded(child: _buildTransferList()),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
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
              languagesController.tr('TRANSFER_COMISSION'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _headerAction(
            icon: themeController.isDarkMode.value
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            tooltip: 'Change theme',
            onTap: themeController.toggleTheme,
          ),
          const SizedBox(width: 7),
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
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: _blue, size: 21),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndAction() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 45,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _search = value.trim()),
                cursorColor: _blue,
                scrollPadding: const EdgeInsets.only(bottom: 18),
                style: TextStyle(color: _text, fontSize: 13),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: _surface,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: _muted,
                    size: 19,
                  ),
                  suffixIcon: _search.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _search = '');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: _muted,
                            size: 17,
                          ),
                        ),
                  hintText: languagesController.tr('SEARCH'),
                  hintStyle: TextStyle(color: _muted, fontSize: 13),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  border: _inputBorder(_border),
                  enabledBorder: _inputBorder(_border),
                  focusedBorder: _inputBorder(_blue, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Material(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: _createTransfer,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                height: 45,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                    const SizedBox(width: 3),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Text(
                        languagesController.tr('CREATE_NEW'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildTransferList() {
    return Obx(() {
      final loading = transferlistController.isLoading.value;
      final requests =
          transferlistController.alltransferlist.value.data?.requests ?? [];
      final query = _search.toLowerCase();

      final filtered = requests.where((data) {
        final amount = data.amount?.toString().toLowerCase() ?? '';
        final status = data.status?.toString().toLowerCase() ?? '';
        final notes = data.adminNotes?.toString().toLowerCase() ?? '';
        return query.isEmpty ||
            amount.contains(query) ||
            status.contains(query) ||
            notes.contains(query);
      }).toList();

      if (loading && requests.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        );
      }

      if (filtered.isEmpty) {
        return RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: _refreshTransfers,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.16),
              Center(
                child: Container(
                  height: 62,
                  width: 62,
                  decoration: BoxDecoration(
                    color: _blueSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    requests.isEmpty
                        ? Icons.receipt_long_outlined
                        : Icons.search_off_rounded,
                    color: _blue,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                languagesController.tr('NO_DATA_FOUND'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: _refreshTransfers,
        child: ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _transferTile(filtered[index]),
        ),
      );
    });
  }

  Widget _transferTile(dynamic data) {
    final String status = data.status?.toString() ?? '';
    final String rawNotes = data.adminNotes?.toString().trim() ?? '';
    final String notes = rawNotes.toLowerCase() == 'null' ? '' : rawNotes;
    final String amount = data.amount?.toString() ?? '';
    final bool hasNotes = notes.isNotEmpty;
    final bool expanded = _expandedRequests.contains(data);
    final Color statusColor = _statusColor(status);

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: hasNotes
            ? () => setState(() {
                if (expanded) {
                  _expandedRequests.remove(data);
                } else {
                  _expandedRequests.add(data);
                }
              })
            : null,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(width: 3, height: 48, color: statusColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 11, 12, 11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(
                                  _dark ? 0.18 : 0.09,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _statusIcon(status),
                                size: 19,
                                color: statusColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    languagesController.tr('AMOUNT'),
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    amount,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 5),
                            _statusBadge(status, statusColor),
                          ],
                        ),
                        if (hasNotes) ...[
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Icon(
                                Icons.sticky_note_2_outlined,
                                size: 14,
                                color: _muted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  notes,
                                  maxLines: expanded ? null : 1,
                                  overflow: expanded
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 11.5,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                expanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 17,
                                color: _muted,
                              ),
                            ],
                          ),
                        ],
                      ],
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

  Widget _statusBadge(String status, Color statusColor) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(_dark ? 0.17 : 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _statusText(status),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: statusColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return AppColors.warningColor;
      case 'completed':
      case 'approved':
      case 'confirmed':
      case 'success':
      case 'successful':
        return AppColors.successColor;
      case 'rejected':
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return AppColors.errorColor;
      default:
        return _blue;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'completed':
      case 'approved':
      case 'confirmed':
      case 'success':
      case 'successful':
        return Icons.check_circle_outline_rounded;
      case 'rejected':
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return Icons.close_rounded;
      default:
        return Icons.swap_horiz_rounded;
    }
  }

  String _statusText(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return languagesController.tr('PENDING');
      case 'completed':
        return languagesController.tr('COMPLETED');
      case 'confirmed':
        return languagesController.tr('CONFIRMED');
      case 'rejected':
        return languagesController.tr('REJECTED');
      default:
        return status;
    }
  }
}
