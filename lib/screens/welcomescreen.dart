import 'dart:async';
import 'dart:math' as math;

import 'package:afrapay/global_controller/languages_controller.dart';
import 'package:afrapay/global_controller/page_controller.dart';
import 'package:afrapay/global_controller/theme_controller.dart';
import 'package:afrapay/routes/routes.dart';
import 'package:afrapay/screens/sign_up_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../utils/colors.dart';

class Welcomescreen extends StatefulWidget {
  const Welcomescreen({super.key});

  @override
  State<Welcomescreen> createState() => _WelcomescreenState();
}

class _WelcomescreenState extends State<Welcomescreen>
    with SingleTickerProviderStateMixin {
  // Change only this value if your white-label app uses another brand name.
  static const String _brandName = 'ManshorPay';

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final Mypagecontroller mypagecontroller = Get.find<Mypagecontroller>();
  final ThemeController themeController = Get.find<ThemeController>();

  final PageController titlePageController = PageController();
  late final AnimationController logoAnimationController;
  late final Animation<double> logoFloatAnimation;

  Timer? sliderTimer;
  int currentTitlePage = 0;

  List<Map<String, String>> get titleSlides => [
    {
      'title': languagesController.tr('ALL_YOUR_FINANCIAL_SERVICES_IN_ONE_APP'),
      'subtitle': languagesController.tr(
        'RECHARGE_PAY_TRANSFER_AND_MANAGE_YOUR_EVERYDAY_PAYMENTS_EASILY',
      ),
    },
    {
      'title': languagesController.tr('FAST_AND_SECURE_MOBILE_RECHARGE'),
      'subtitle': languagesController.tr(
        'RECHARGE_AFGHANISTAN_TURKEY_AND_MORE_NETWORKS_QUICKLY_AND_SECURELY',
      ),
    },
    {
      'title': languagesController.tr('SIMPLE_PAYMENTS_ANYWHERE_ANYTIME'),
      'subtitle': languagesController.tr(
        'EVERYTHING_YOU_NEED_FOR_TELECOM_AND_DIGITAL_PAYMENTS_IN_ONE_PLACE',
      ),
    },
  ];

  @override
  void initState() {
    super.initState();

    logoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    logoFloatAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: logoAnimationController, curve: Curves.easeInOut),
    );
    logoAnimationController.repeat(reverse: true);
    startAutoSlider();
  }

  void startAutoSlider() {
    sliderTimer?.cancel();
    sliderTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !titlePageController.hasClients) return;
      final nextPage = (currentTitlePage + 1) % titleSlides.length;
      titlePageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    sliderTimer?.cancel();
    titlePageController.dispose();
    logoAnimationController.dispose();
    super.dispose();
  }

  Future<bool> showExitPopup() async {
    if (mypagecontroller.pageStack.length > 1) {
      mypagecontroller.goBack();
      return false;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(languagesController.tr('EXIT_APP')),
        content: Text(languagesController.tr('DO_YOU_WANT_TO_EXIT_APP')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(languagesController.tr('NO')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(languagesController.tr('YES')),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  void showContinueOptions() {
    final isDark = themeController.isDarkMode.value;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedText = isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        bottom: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            24,
            14,
            24,
            math.max(28.0, MediaQuery.of(sheetContext).padding.bottom + 18),
          ),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 26),
              Container(
                height: 62,
                width: 62,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.primaryColor,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Welcome to $_brandName',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose how you want to continue',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedText, fontSize: 13),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    Get.to(() => const SignUpScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    languagesController.tr('REGISTER'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    Get.offAllNamed(signinscreen);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.primaryLight
                        : AppColors.primaryColor,
                    side: BorderSide(color: border, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    languagesController.tr('LOGIN'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool isDark = themeController.isDarkMode.value;
      final Color background = isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground;
      final Color textColor = isDark ? AppColors.darkText : AppColors.lightText;
      final Color secondaryText = isDark
          ? AppColors.darkSecondaryText
          : AppColors.lightSecondaryText;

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
        child: WillPopScope(
          onWillPop: showExitPopup,
          child: Scaffold(
            backgroundColor: background,
            body: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double availableHeight = constraints.maxHeight;
                  final double heroHeight = math.max(
                    230.0,
                    math.min(330.0, availableHeight * 0.43),
                  );
                  final double sidePadding = constraints.maxWidth < 360
                      ? 20
                      : 26;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: availableHeight),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          sidePadding.toDouble(),
                          12,
                          sidePadding.toDouble(),
                          math.max(
                            24.0,
                            MediaQuery.of(context).padding.bottom + 16,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildHeader(isDark: isDark, textColor: textColor),
                            const SizedBox(height: 22),
                            _buildHero(isDark: isDark, height: heroHeight),
                            const SizedBox(height: 20),
                            _buildBottomContent(
                              isDark: isDark,
                              textColor: textColor,
                              secondaryText: secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader({required bool isDark, required Color textColor}) {
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Image.asset(
            'assets/icons/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.primaryColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _brandName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _buildThemeButton(),
      ],
    );
  }

  // Identical compact theme toggle style used on Sign In Screen.
  Widget _buildThemeButton() {
    return Obx(() {
      final bool isDarkMode = themeController.isDarkMode.value;
      final Color surface = isDarkMode
          ? AppColors.darkSurface
          : AppColors.lightSurface;
      final Color border = isDarkMode
          ? AppColors.darkBorder
          : AppColors.lightBorder;

      return Material(
        color: surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: () => themeController.toggleTheme(),
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 43,
            width: 43,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Tooltip(
              message: isDarkMode ? 'Light Mode' : 'Dark Mode',
              child: Icon(
                isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: AppColors.primaryColor,
                size: 21,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHero({required bool isDark, required double height}) {
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 350,
            height: 320,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft, brand-colored orbit. No operator images.
                Container(
                  width: 286,
                  height: 286,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor.withOpacity(
                      isDark ? 0.13 : 0.055,
                    ),
                    border: Border.all(
                      color: AppColors.primaryColor.withOpacity(0.09),
                    ),
                  ),
                ),
                Container(
                  width: 232,
                  height: 232,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor.withOpacity(0.13),
                    ),
                  ),
                ),
                Positioned(
                  top: 30,
                  left: 8,
                  child: _featureIcon(
                    icon: Icons.phone_iphone_rounded,
                    surface: surface,
                    border: border,
                    angle: -0.12,
                  ),
                ),
                Positioned(
                  top: 18,
                  right: 14,
                  child: _featureIcon(
                    icon: Icons.swap_horiz_rounded,
                    surface: surface,
                    border: border,
                    angle: 0.10,
                  ),
                ),
                Positioned(
                  bottom: 28,
                  left: 8,
                  child: _featureIcon(
                    icon: Icons.verified_user_rounded,
                    surface: surface,
                    border: border,
                    angle: 0.08,
                  ),
                ),
                Positioned(
                  bottom: 29,
                  right: 5,
                  child: _featureIcon(
                    icon: Icons.payment_rounded,
                    surface: surface,
                    border: border,
                    angle: -0.10,
                  ),
                ),
                AnimatedBuilder(
                  animation: logoFloatAnimation,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, logoFloatAnimation.value),
                    child: child,
                  ),
                  child: Container(
                    height: 184,
                    width: 184,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(46),
                      border: Border.all(color: border, width: 1.3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(
                            isDark ? 0.18 : 0.13,
                          ),
                          blurRadius: 48,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 90,
                          height: 90,
                          child: Image.asset(
                            'assets/icons/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppColors.primaryColor,
                              size: 64,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _brandName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 19,
                            letterSpacing: -0.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 82,
                  right: 35,
                  child: _smallDot(size: 8, opacity: 0.35),
                ),
                Positioned(
                  bottom: 83,
                  left: 39,
                  child: _smallDot(size: 6, opacity: 0.23),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureIcon({
    required IconData icon,
    required Color surface,
    required Color border,
    required double angle,
  }) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 67,
        height: 67,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 17,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Icon(icon, size: 30, color: AppColors.primaryColor),
      ),
    );
  }

  Widget _smallDot({required double size, required double opacity}) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryColor.withOpacity(opacity),
      ),
    );
  }

  Widget _buildBottomContent({
    required bool isDark,
    required Color textColor,
    required Color secondaryText,
  }) {
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 168,
          child: PageView.builder(
            controller: titlePageController,
            itemCount: titleSlides.length,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              if (!mounted) return;
              setState(() => currentTitlePage = index);
            },
            itemBuilder: (context, index) {
              final slide = titleSlides[index];
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    slide['title'] ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: MediaQuery.of(context).size.width < 360
                          ? 23
                          : 26,
                      height: 1.17,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      slide['subtitle'] ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 13,
                        height: 1.52,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(titleSlides.length, (index) {
            final selected = index == currentTitlePage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 7,
              width: selected ? 29 : 7,
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryColor : border,
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
        const SizedBox(height: 27),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: showContinueOptions,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  languagesController.tr('CONTINUE'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
