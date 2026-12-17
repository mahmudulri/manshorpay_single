import 'package:afrapay/controllers/add_commsion_group_controller.dart';
import 'package:afrapay/controllers/commission_group_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:afrapay/widgets/custom_text.dart';
import 'package:afrapay/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Commission groups — compact, theme-aware ManshorPay design.
/// Keeps the existing model/controller API and the public CreateGroupBox widget.
class CommissionGroupScreen extends StatefulWidget {
  const CommissionGroupScreen({super.key});

  @override
  State<CommissionGroupScreen> createState() => _CommissionGroupScreenState();
}

class _CommissionGroupScreenState extends State<CommissionGroupScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final CommissionGroupController commissionlistController =
      Get.find<CommissionGroupController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _foreground => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _secondary =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _inputSurface =>
      _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _softBlue =>
      _dark ? AppColors.primaryColor.withOpacity(0.18) : AppColors.primarySoft;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  @override
  void initState() {
    super.initState();
    commissionlistController.fetchGrouplist();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshGroups() async {
    commissionlistController.fetchGrouplist();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  void _showCreateGroup() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.48),
      builder: (sheetContext) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: const CreateGroupBox(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
        key: _scaffoldKey,
        drawer: const DrawerWidget(),
        resizeToAvoidBottomInset: true,
        backgroundColor: _background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildToolbar(),
              const SizedBox(height: 13),
              Expanded(child: _buildGroupList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: mypagecontroller.goBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NText(
              text: languagesController.tr('COMMISSION_GROUP'),
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _foreground,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 7),
          Obx(() {
            final controller = Get.find<ThemeController>();
            final isDark = controller.isDarkMode.value;
            return _headerButton(
              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              tooltip: 'Change theme',
              onTap: controller.toggleTheme,
            );
          }),
          const SizedBox(width: 7),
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
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _border),
            ),
            child: Icon(icon, color: _blue, size: 21),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                cursorColor: _blue,
                scrollPadding: const EdgeInsets.only(bottom: 20),
                style: TextStyle(
                  color: _foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: _inputSurface,
                  hintText: languagesController.tr('SEARCH'),
                  hintStyle: TextStyle(color: _secondary, fontSize: 13),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: _blue,
                    size: 20,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: Icon(
                            Icons.close_rounded,
                            color: _secondary,
                            size: 17,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  border: _outline(_border),
                  enabledBorder: _outline(_border),
                  focusedBorder: _outline(_blue, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Material(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: _showCreateGroup,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 3),
                    NText(
                      text: languagesController.tr('CREATE_NEW'),
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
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

  OutlineInputBorder _outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildGroupList() {
    return Obx(() {
      final loading = commissionlistController.isLoading.value;
      final groups =
          commissionlistController.allgrouplist.value.data?.groups ?? [];
      final results = groups.where((group) {
        final name = group.groupName?.toString().toLowerCase() ?? '';
        final amount = group.amount?.toString().toLowerCase() ?? '';
        final type = group.commissionType?.toString().toLowerCase() ?? '';
        final search = _query.toLowerCase();
        return name.contains(search) ||
            amount.contains(search) ||
            type.contains(search);
      }).toList();

      if (loading && groups.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        );
      }

      if (results.isEmpty) {
        return RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: _refreshGroups,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.15),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _softBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.search_off_rounded, color: _blue, size: 31),
                ),
              ),
              const SizedBox(height: 12),
              NText(
                text: languagesController.tr('NO_DATA_FOUND'),
                textAlign: TextAlign.center,
                fontSize: 13,
                color: _secondary,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: _refreshGroups,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          itemCount: results.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _buildGroupCard(results[index]),
        ),
      );
    });
  }

  Widget _buildGroupCard(dynamic data) {
    final type = data.commissionType?.toString() ?? '';
    final isPercentage = type.toLowerCase() == 'percentage';
    final amount = data.amount?.toString() ?? '';
    final displayAmount = isPercentage && amount.isNotEmpty
        ? '$amount%'
        : amount;
    final typeLabel = isPercentage
        ? languagesController.tr('PERCENTAGE')
        : type;

    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_dark ? 0.09 : 0.024),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(
            width: 3,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              isPercentage ? Icons.percent_rounded : Icons.group_outlined,
              size: 21,
              color: _blue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  NText(
                    text: data.groupName?.toString() ?? '',
                    fontSize: 13,
                    color: _foreground,
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  NText(
                    text: typeLabel,
                    color: _secondary,
                    fontSize: 11,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            constraints: const BoxConstraints(maxWidth: 110),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: NText(
              text: displayAmount,
              color: _blue,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

/// Keep this public class: other pages may use CreateGroupBox directly.
class CreateGroupBox extends StatefulWidget {
  const CreateGroupBox({super.key});

  @override
  State<CreateGroupBox> createState() => _CreateGroupBoxState();
}

class _CreateGroupBoxState extends State<CreateGroupBox> {
  final AddCommsionGroupController addCommsionGroupController = Get.put(
    AddCommsionGroupController(),
  );
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _foreground => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _muted =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _blue => _dark ? AppColors.primaryLight : AppColors.primaryColor;

  void _setPercentage() {
    addCommsionGroupController.commitype.value = languagesController.tr(
      'PERCENTAGE',
    );
    addCommsionGroupController.commissiontype.value = 'percentage';
  }

  void _createGroup() {
    final hasName = addCommsionGroupController.nameController.text
        .trim()
        .isNotEmpty;
    final hasAmount = addCommsionGroupController.amountController.text
        .trim()
        .isNotEmpty;
    final hasType = addCommsionGroupController.commissiontype.value.isNotEmpty;

    if (!hasName || !hasAmount || !hasType) {
      Get.snackbar(
        languagesController.tr('COMMISSION_GROUP'),
        languagesController.tr('FILL_DATA_CORRECTLY'),
        backgroundColor: AppColors.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    // Same controller/API call as the original screen.
    addCommsionGroupController.createnow();
  }

  void _close() {
    addCommsionGroupController.amountController.clear();
    addCommsionGroupController.nameController.clear();
    addCommsionGroupController.commissiontype.value = '';
    addCommsionGroupController.commitype.value = '';
    Navigator.of(context).pop();
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: _background,
      prefixIcon: Icon(icon, color: _blue, size: 20),
      hintText: hint,
      hintStyle: TextStyle(color: _muted, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: border(_border),
      enabledBorder: border(_border),
      focusedBorder: border(_blue, width: 1.5),
    );
  }

  Widget _fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: NText(
        text: title,
        color: _foreground,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 41,
                    height: 41,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.percent_rounded, color: _blue, size: 23),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: NText(
                      text: languagesController.tr('CREATE_NEW'),
                      color: _foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: _close,
                    tooltip: 'Close',
                    icon: Icon(Icons.close_rounded, color: _muted, size: 21),
                  ),
                ],
              ),
              const SizedBox(height: 19),
              _fieldLabel(languagesController.tr('GROUP_NAME')),
              TextField(
                controller: addCommsionGroupController.nameController,
                cursorColor: _blue,
                scrollPadding: const EdgeInsets.only(bottom: 20),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                style: TextStyle(color: _foreground, fontSize: 13.5),
                decoration: _inputDecoration(
                  languagesController.tr('ENTER_GROUP_NAME'),
                  Icons.groups_2_outlined,
                ),
              ),
              const SizedBox(height: 15),
              _fieldLabel(languagesController.tr('COMMISSION_TYPE')),
              Obx(() {
                final selected =
                    addCommsionGroupController.commissiontype.value ==
                    'percentage';
                return Material(
                  color: selected
                      ? AppColors.primaryColor.withOpacity(0.10)
                      : _background,
                  borderRadius: BorderRadius.circular(13),
                  child: InkWell(
                    onTap: _setPercentage,
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      height: 49,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: selected ? _blue : _border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.percent_rounded, color: _blue, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: NText(
                              text: languagesController.tr('PERCENTAGE'),
                              color: _foreground,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: selected ? _blue : _muted,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 15),
              _fieldLabel(languagesController.tr('AMOUNT')),
              TextField(
                controller: addCommsionGroupController.amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                cursorColor: _blue,
                scrollPadding: const EdgeInsets.only(bottom: 20),
                style: TextStyle(color: _foreground, fontSize: 13.5),
                decoration: _inputDecoration(
                  languagesController.tr('ENTER_AMOUNT_OR_VALUE'),
                  Icons.payments_outlined,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _close,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _foreground,
                        side: BorderSide(color: _border),
                        minimumSize: const Size.fromHeight(47),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: NText(
                        text: languagesController.tr('CANCEL'),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _foreground,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Obx(() {
                      final loading =
                          addCommsionGroupController.isLoading.value;
                      return ElevatedButton(
                        onPressed: loading ? null : _createGroup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          disabledBackgroundColor: AppColors.primaryColor
                              .withOpacity(0.50),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size.fromHeight(47),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : NText(
                                text: languagesController.tr('CREATE_NOW'),
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
