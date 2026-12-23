import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../../subscription/models/subscription_models.dart';
import '../../controllers/home_controller.dart';

class HomeDutyHeaderWidget extends GetView<HomeController> {
  const HomeDutyHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Pre-flight check pill bar
        Obx(() {
          final isOnline = controller.isOnline.value;
          if (isOnline) {
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: AppColors.deepForestGreen.withValues(alpha: 0.18),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.gps, size: 14.sp, color: AppColors.deepForestGreen),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      'GPS Heartbeat Active • Battery-friendly tracking'.tr,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: AppColors.stone.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.warmBeige, width: 1.w),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _buildPreflightItem(
                      'GPS'.tr,
                      controller.isGpsEnabled.value,
                    ),
                  ),
                  Flexible(
                    child: _buildPreflightItem(
                      'Network'.tr,
                      controller.isNetworkConnected.value,
                    ),
                  ),
                  Flexible(
                    child: _buildPreflightItem(
                      'Docs'.tr,
                      controller.isDocumentsValid.value,
                    ),
                  ),
                  Flexible(
                    child: _buildPreflightItem(
                      'Vehicle'.tr,
                      controller.isVehicleSelected.value,
                    ),
                  ),
                ],
              ),
            );
          }
        }),

        // Captain Online / Offline Duty Card
        Obx(() {
          final isOnline = controller.isOnline.value;
          final statusColor =
              isOnline ? AppColors.freshGreen : AppColors.errorRed;
          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              gradient: isOnline
                  ? AppColors.forestCharcoalGradient
                  : const LinearGradient(
                      colors: [Color(0xFF28191B), Color(0xFF1A1112)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.45),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 16.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 11.r,
                  height: 11.r,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.55),
                        blurRadius: 8.r,
                        spreadRadius: 1.r,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOnline ? 'YOU ARE ONLINE'.tr : 'YOU ARE OFFLINE'.tr,
                        style: AppTypography.welcomeLabel.copyWith(
                          color: isOnline
                              ? AppColors.champagneGold
                              : const Color(0xFFFCA5A5),
                          fontSize: 10.sp,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        isOnline
                            ? 'Ready for Incoming Rides'.tr
                            : 'Go Online to Receive Rides'.tr,
                        maxLines: 2,
                        style: AppTypography.headingLarge.copyWith(
                          color: Colors.white,
                          fontSize: 14.5.sp,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Switch(
                  value: isOnline,
                  activeColor: Colors.white,
                  activeTrackColor: AppColors.freshGreen,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.errorRed.withValues(alpha: 0.8),
                  trackOutlineColor: WidgetStateProperty.all(
                    statusColor.withValues(alpha: 0.6),
                  ),
                  onChanged: controller.isTogglingDuty.value
                      ? null
                      : (_) => controller.toggleDuty(),
                ),
              ],
            ),
          );
        }),

        // Captain Subscription Status Strip
        Obx(() {
          final hasSub = controller.hasActiveSubscription.value;
          final isTrial = controller.isFreeTrialActive.value;
          final isExpired = controller.subscriptionStatus.value == 'expired';
          final totalSecs = controller.totalRemainingSeconds.value;
          final queued = controller.queuedCount.value;
          final isSoon = controller.expiringSoon.value;
          final timeLeft = totalSecs > 0
              ? RiderSubscriptionRecord.formatDurationSeconds(totalSecs)
              : '${controller.remainingSubscriptionDays.value}d';
          return GestureDetector(
            onTap: controller.openSubscriptionPage,
            child: Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 12.h),
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.circular(999.r),
                border: Border.all(
                  color: AppColors.champagneGold,
                  width: 1.2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14.r,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999.r),
                child: Stack(
                  children: [
                    // Subtle mint gradient wave on the right side
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: [
                              const Color(0xFFD0EAD9).withValues(alpha: 0.85),
                              AppColors.primaryLight.withValues(alpha: 0.55),
                              AppColors.warmIvory.withValues(alpha: 0.0),
                            ],
                            stops: const [0.0, 0.28, 0.54],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36.r,
                            height: 36.r,
                            decoration: BoxDecoration(
                              color: hasSub
                                  ? AppColors.primaryLight
                                  : const Color(0xFFFEF3C7),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              hasSub ? Iconsax.crown_1 : Iconsax.warning_2,
                              size: 18.sp,
                              color: hasSub
                                  ? AppColors.deepForestGreen
                                  : const Color(0xFFB45309),
                            ),
                          ),
                          Container(
                            width: 1.w,
                            height: 28.h,
                            margin: EdgeInsets.symmetric(horizontal: 10.w),
                            color: AppColors.warmBeige,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hasSub
                                      ? (isTrial
                                          ? (controller.isOnline.value
                                              ? (queued > 0
                                                  ? 'Duty On • Trial Ongoing (+@q queued)'
                                                      .trParams({'q': '$queued'})
                                                  : 'Duty On • Trial Ongoing'.tr)
                                              : (queued > 0
                                                  ? 'Duty Off • Trial Ongoing (+@q queued)'
                                                      .trParams({'q': '$queued'})
                                                  : 'Duty Off • Trial Ongoing'.tr))
                                          : (queued > 0
                                              ? 'Captain Pass Active • @time (+@q queued)'
                                                  .trParams({
                                                  'time': timeLeft,
                                                  'q': '$queued',
                                                })
                                              : (isSoon
                                                  ? 'Expiring Soon • @time left'
                                                      .trParams({'time': timeLeft})
                                                  : 'Captain Pass Active • @time left'
                                                      .trParams(
                                                          {'time': timeLeft}))))
                                      : (isExpired
                                          ? 'Subscription Expired • Duty Locked'
                                              .tr
                                          : 'No Active Pass • Duty Locked'.tr),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.locationTitle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w800,
                                    color: isSoon
                                        ? const Color(0xFFB45309)
                                        : AppColors.deepForestGreen,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  hasSub
                                      ? (isTrial
                                          ? 'Tap to view active trial, queued or buy passes'
                                              .tr
                                          : (isSoon
                                              ? 'Less than 2h left — tap to renew & add time'
                                                  .tr
                                              : 'Tap to view pass or renew (add-on)'
                                                  .tr))
                                      : 'Tap to recharge via Cashfree & go online'
                                          .tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardDetails.copyWith(
                                    fontSize: 10.5.sp,
                                    color: AppColors.softSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 13.w,
                              vertical: 7.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(999.r),
                              border: Border.all(
                                color: AppColors.champagneGold
                                    .withValues(alpha: 0.75),
                                width: 1.w,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepForestGreen
                                      .withValues(alpha: 0.22),
                                  blurRadius: 8.r,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hasSub ? 'Explore'.tr : 'Recharge'.tr,
                                  style: AppTypography.primaryButton.copyWith(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 15.sp,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPreflightItem(String label, bool isOk) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isOk ? Icons.check_circle_rounded : Icons.cancel_rounded,
          size: 13.sp,
          color: isOk ? AppColors.freshGreen : AppColors.error,
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.nearBlack,
            ),
          ),
        ),
      ],
    );
  }
}
