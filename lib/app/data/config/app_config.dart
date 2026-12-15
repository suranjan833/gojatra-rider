import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'appcolor.dart';
import 'app_typography.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'Go Jatra Rider';
  static const String appVersion = '1.0.0';

  static void showSuccess({
    required String title,
    required String message,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      iconData: Iconsax.tick_circle,
      accentColor: AppColors.freshGreen,
    );
  }

  static void showError({
    required String title,
    required String message,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      iconData: Iconsax.close_circle,
      accentColor: AppColors.error,
    );
  }

  static void showWarning({
    required String title,
    required String message,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      iconData: Iconsax.info_circle,
      accentColor: AppColors.champagneGold,
    );
  }

  static void showInfo({
    required String title,
    required String message,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      iconData: Iconsax.information,
      accentColor: AppColors.info,
    );
  }

  /// Bank-style top alert snackbar for expired / missing captain subscription.
  static void showSubscriptionAlert({
    required bool isExpired,
    String? message,
    VoidCallback? onRechargeTap,
  }) {
    if (Get.context == null) return;

    double horizontalMargin = 16;
    double verticalMargin = 10;
    double horizontalPadding = 14;
    double verticalPadding = 12;
    double radius = 16;

    try {
      horizontalMargin = 16.w;
      verticalMargin = 10.h;
      horizontalPadding = 14.w;
      verticalPadding = 12.h;
      radius = 16.r;
    } catch (_) {}

    final title = isExpired
        ? 'Subscription Expired'.tr
        : 'Subscription Required'.tr;
    final body = message?.isNotEmpty == true
        ? message!
        : (isExpired
            ? 'Your Captain pass has expired. Recharge to go online & receive bookings.'
                .tr
            : 'Activate a Captain subscription pass to go online & receive bookings.'
                .tr);

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      margin: EdgeInsets.symmetric(
        horizontal: horizontalMargin,
        vertical: verticalMargin,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      backgroundColor: const Color(0xFF1A2420),
      borderRadius: radius,
      borderColor: AppColors.champagneGold.withValues(alpha: 0.45),
      borderWidth: 1.2,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.22),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      icon: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: (isExpired ? AppColors.error : AppColors.champagneGold)
              .withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            isExpired ? Iconsax.warning_2 : Iconsax.crown_1,
            size: 19,
            color: isExpired ? const Color(0xFFFCA5A5) : AppColors.champagneGold,
          ),
        ),
      ),
      titleText: Text(
        title,
        style: AppTypography.locationTitle.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 13.5,
        ),
      ),
      messageText: Text(
        body,
        style: AppTypography.legalCopy.copyWith(
          color: const Color(0xFFD6DDD9),
          fontSize: 11.5,
        ),
      ),
      mainButton: onRechargeTap == null
          ? null
          : TextButton(
              onPressed: () {
                if (Get.isSnackbarOpen) {
                  Get.closeCurrentSnackbar();
                }
                onRechargeTap();
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.champagneGold,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Recharge'.tr,
                style: const TextStyle(
                  color: Color(0xFF14211B),
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ),
      duration: const Duration(seconds: 5),
    );
  }

  static void _showCustomSnackbar({
    required String title,
    required String message,
    required IconData iconData,
    required Color accentColor,
  }) {
    if (Get.context == null) return;

    double horizontalMargin = 24;
    double verticalMargin = 16;
    double horizontalPadding = 16;
    double verticalPadding = 14;
    double radius = 16;
    double iconBoxSize = 36;
    double iconSize = 20;

    try {
      horizontalMargin = 24.w;
      verticalMargin = 16.h;
      horizontalPadding = 16.w;
      verticalPadding = 14.h;
      radius = 16.r;
      iconBoxSize = 36.r;
      iconSize = 20.sp;
    } catch (_) {}

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      margin: EdgeInsets.symmetric(
        horizontal: horizontalMargin,
        vertical: verticalMargin,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      backgroundColor: AppColors.forestCharcoal,
      borderRadius: radius,
      borderColor: accentColor.withValues(alpha: 0.45),
      borderWidth: 1.2,
      barBlur: 8.0,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      animationDuration: const Duration(milliseconds: 280),
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.24),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: accentColor.withValues(alpha: 0.12),
          blurRadius: 14,
          offset: const Offset(0, 2),
        ),
      ],
      icon: Container(
        width: iconBoxSize,
        height: iconBoxSize,
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.18),
          shape: BoxShape.circle,
          border: Border.all(
            color: accentColor.withValues(alpha: 0.45),
            width: 1.0,
          ),
        ),
        child: Center(
          child: Icon(
            iconData,
            size: iconSize,
            color: accentColor,
          ),
        ),
      ),
      titleText: Text(
        title,
        style: AppTypography.locationTitle.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      messageText: Text(
        message,
        style: AppTypography.legalCopy.copyWith(
          color: AppColors.stone,
        ),
      ),
      duration: const Duration(seconds: 3),
    );
  }

  /// Wraps a page so the system back button never pops the route directly;
  /// it shows the leave-app confirmation dialog instead.
  static Widget backGuard({required Widget child}) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        showExitConfirmDialog();
      },
      child: child,
    );
  }

  static void showExitConfirmDialog() {
    if (Get.context == null) return;
    HapticFeedback.mediumImpact();
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
          side: BorderSide(color: AppColors.warmBeige, width: 1.w),
        ),
        child: Padding(
          padding: EdgeInsets.all(22.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52.r,
                height: 52.r,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.deepForestGreen.withValues(alpha: 0.25),
                    width: 1.w,
                  ),
                ),
                child: Icon(
                  Iconsax.logout,
                  size: 24.sp,
                  color: AppColors.deepForestGreen,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Leave GO JATRA Captain?'.tr,
                textAlign: TextAlign.center,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 17.sp,
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Are you sure you want to exit the app?'.tr,
                textAlign: TextAlign.center,
                style: AppTypography.cardDetails.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.softSlate,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, 44.h),
                        side: BorderSide(color: AppColors.error, width: 1.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      onPressed: () {
                        Get.back();
                        SystemNavigator.pop();
                      },
                      child: Text(
                        'Exit App'.tr,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: InkWell(
                      onTap: () => Get.back(),
                      borderRadius: BorderRadius.circular(14.r),
                      child: Container(
                        height: 44.h,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: Text(
                            'Stay'.tr,
                            style: AppTypography.primaryButton.copyWith(
                              fontSize: 13.5.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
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
