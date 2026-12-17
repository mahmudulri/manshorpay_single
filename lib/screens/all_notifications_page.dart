import 'package:afrapay/controllers/notifications_controller.dart';
import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/models/notifications_model.dart';
import 'package:afrapay/pages/notification_details_page.dart';
import 'package:afrapay/utils/colors.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Redesigned ManshorPay notification inbox.
/// Keeps the existing notification API and details-page navigation.
class AllNotificationsPage extends StatefulWidget {
  const AllNotificationsPage({super.key});

  @override
  State<AllNotificationsPage> createState() => _AllNotificationsPageState();
}

class _AllNotificationsPageState extends State<AllNotificationsPage> {
  final NotificationController notificationController =
      Get.find<NotificationController>();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final ThemeController themeController = Get.find<ThemeController>();

  bool _unreadOnly = false;

  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _background =>
      _dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get _text => _dark ? AppColors.darkText : AppColors.lightText;
  Color get _secondary =>
      _dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get _accent => _dark ? AppColors.primaryLight : AppColors.primaryColor;
  Color get _softBlue =>
      _dark ? AppColors.primaryColor.withOpacity(0.17) : AppColors.primarySoft;

  String _tr(String key) => languagesController.tr(key);

  String _trOrDefault(String key, String fallback) {
    final value = _tr(key);
    return value.isEmpty || value == key ? fallback : value;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notificationController.fetchData();
      }
    });
  }

  Future<void> _refreshNotifications() async {
    await notificationController.fetchData();
  }

  Future<void> _openNotificationDetails(Notification notification) async {
    await Get.to(() => NotificationDetailsPage(notification: notification));
    if (!mounted) return;
    await _refreshNotifications();
  }

  String _formatNotificationDate(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Rebuild when the app language or shared dark-mode preference changes.
      languagesController.selectedlan.value;
      themeController.isDarkMode.value;

      final bool loading = notificationController.isLoading.value;
      final List<Notification> notifications =
          notificationController
              .allnotificationlist
              .value
              .data
              ?.notifications ??
          <Notification>[];
      final int unreadCount = notifications
          .where((notification) => notification.isRead == false)
          .length;
      final List<Notification> visible = _unreadOnly
          ? notifications
                .where((notification) => notification.isRead == false)
                .toList()
          : notifications;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: _dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: _background,
          systemNavigationBarIconBrightness: _dark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(loading),
                const SizedBox(height: 13),
                _buildFilters(notifications.length, unreadCount),
                const SizedBox(height: 12),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshNotifications,
                    color: AppColors.primaryColor,
                    child: loading && notifications.isEmpty
                        ? _loadingList()
                        : visible.isEmpty
                        ? _emptyList(_unreadOnly && notifications.isNotEmpty)
                        : _notificationList(visible),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader(bool loading) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          _headerIcon(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: () => Get.back(),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              _tr('NOTIFICATIONS'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: -0.3,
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
            onTap: () => themeController.toggleTheme(),
          ),
          const SizedBox(width: 8),
          _headerIcon(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh',
            onTap: loading ? null : () => _refreshNotifications(),
            loading: loading,
          ),
        ],
      ),
    );
  }

  Widget _headerIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
    bool loading = false,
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
            child: loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _accent,
                    ),
                  )
                : Icon(icon, size: 21, color: _accent),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(int totalCount, int unreadCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _filterOption(
              label: _trOrDefault('ALL', 'All'),
              count: totalCount,
              selected: !_unreadOnly,
              onTap: () => setState(() => _unreadOnly = false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _filterOption(
              label: _trOrDefault('UNREAD', 'Unread'),
              count: unreadCount,
              selected: _unreadOnly,
              onTap: () => setState(() => _unreadOnly = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterOption({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _softBlue : _surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 43,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? _accent.withOpacity(0.32) : _border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? _accent : _secondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 23),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: selected ? _accent.withOpacity(0.12) : _background,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? _accent : _secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationList(List<Notification> notifications) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      itemCount: notifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _notificationItem(notifications[index]),
    );
  }

  Widget _notificationItem(Notification notification) {
    final bool unread = notification.isRead == false;
    final String dateText = _formatNotificationDate(notification.createdAt);

    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _openNotificationDetails(notification),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.fromLTRB(11, 11, 10, 11),
          decoration: BoxDecoration(
            color: unread
                ? _softBlue.withOpacity(_dark ? 0.68 : 0.42)
                : _surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: unread ? _accent.withOpacity(0.28) : _border,
            ),
            boxShadow: _dark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.035),
                      blurRadius: 13,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 41,
                    width: 41,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: unread
                          ? _accent.withOpacity(0.13)
                          : (_dark
                                ? AppColors.darkBackground
                                : AppColors.primaryExtraLight),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      unread
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      color: unread ? _accent : _secondary,
                      size: 21,
                    ),
                  ),
                  if (unread)
                    Positioned(
                      top: -3,
                      right: -3,
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: _surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      notification.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: 13,
                        fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _secondary,
                        fontSize: 11.5,
                        height: 1.3,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (dateText.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        dateText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _secondary.withOpacity(0.82),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                color: unread ? _accent : _secondary.withOpacity(0.72),
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingList() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          ),
        ),
      ],
    );
  }

  Widget _emptyList(bool onlyUnread) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _softBlue,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Icon(
                  onlyUnread
                      ? Icons.mark_email_read_outlined
                      : Icons.notifications_none_rounded,
                  color: _accent,
                  size: 32,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                onlyUnread
                    ? _trOrDefault(
                        'NO_UNREAD_NOTIFICATIONS',
                        'No unread notifications',
                      )
                    : _tr('NO_NOTIFICATIONS'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _trOrDefault('PULL_TO_REFRESH', 'Pull down to refresh'),
                textAlign: TextAlign.center,
                style: TextStyle(color: _secondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
