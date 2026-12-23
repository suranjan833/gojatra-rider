import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/appcolor.dart';
import '../../../data/config/app_typography.dart';
import '../../../data/config/appimages.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';
import 'widgets/captain_stat_item_widget.dart';
import 'widgets/home_duty_header_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: Stack(
        children: [
          // Full-bleed Kolkata Skyline & Hooghly Bridge background artwork
          Positioned.fill(
            child: Image.asset(
              AppImages.homeBackground,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (_, _, _) => Container(color: AppColors.warmIvory),
            ),
          ),
          // Soft Warm Ivory top readability gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.warmIvory.withValues(alpha: 0.96),
                    AppColors.warmIvory.withValues(alpha: 0.85),
                    AppColors.warmIvory.withValues(alpha: 0.15),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Transparent Editorial Header Bar
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 10.h, 16.w, 6.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Go Jatra Captain',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.logoWordmark.copyWith(
                            color: AppColors.deepForestGreen,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      InkWell(
                        onTap: () => controller.openWalletSheet(),
                        borderRadius: BorderRadius.circular(14.r),
                        child: Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(
                            color: AppColors.softWhite.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.warmBeige,
                              width: 1.w,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Iconsax.wallet_3,
                              size: 20.sp,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      InkWell(
                        onTap: () => Get.toNamed(Routes.NOTIFICATIONS),
                        borderRadius: BorderRadius.circular(14.r),
                        child: Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(
                            color: AppColors.softWhite.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.warmBeige,
                              width: 1.w,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Iconsax.notification,
                                size: 20.sp,
                                color: AppColors.nearBlack,
                              ),
                              Positioned(
                                top: 8.r,
                                right: 9.r,
                                child: Container(
                                  width: 7.r,
                                  height: 7.r,
                                  decoration: const BoxDecoration(
                                    color: AppColors.champagneGold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.refreshDashboard,
                    color: AppColors.deepForestGreen,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 18.w,
                        right: 18.w,
                        top: 8.h,
                        bottom: 96.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const HomeDutyHeaderWidget(),
                          SizedBox(height: 16.h),

              // 2. Today's Performance & Earnings Summary Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.warmBeige, width: 1.w),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14.r,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'TODAY\'S EARNINGS'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.welcomeLabel.copyWith(
                              fontSize: 11.sp,
                              color: AppColors.softSlate,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'Captain Tier 1'.tr,
                            style: AppTypography.recommendedBadge.copyWith(
                              fontSize: 10.sp,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Obx(
                      () => Text(
                        '₹${controller.todayEarnings.value.toStringAsFixed(2)}',
                        style: AppTypography.fare.copyWith(
                          color: AppColors.nearBlack,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const Divider(color: AppColors.warmBeige, height: 1),
                    SizedBox(height: 14.h),

                    // Stats Row
                    Obx(
                      () => Row(
                        children: [
                          Expanded(
                            child: CaptainStatItemWidget(
                              label: 'Completed'.tr,
                              value: '@count trips'.trParams({
                                'count': '${controller.completedTrips.value}',
                              }),
                              icon: Iconsax.car,
                            ),
                          ),
                          Container(width: 1.w, height: 32.h, color: AppColors.warmBeige),
                          Expanded(
                            child: CaptainStatItemWidget(
                              label: 'Rating'.tr,
                              value: '${controller.captainRating.value} ★',
                              icon: Icons.star_rounded,
                              iconColor: const Color(0xFFD97706),
                            ),
                          ),
                          Container(width: 1.w, height: 32.h, color: AppColors.warmBeige),
                          Expanded(
                            child: CaptainStatItemWidget(
                              label: 'Acceptance'.tr,
                              value: controller.acceptanceRate.value,
                              icon: Iconsax.tick_circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // 3. High Demand Area Alert
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.warmBeige, width: 1.w),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Iconsax.flash_1,
                          size: 18.sp,
                          color: const Color(0xFFD97706),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    controller.demandArea.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.locationTitle.copyWith(
                                      fontSize: 13.5.sp,
                                      color: AppColors.nearBlack,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    controller.demandBadge.value.tr,
                                    style: TextStyle(
                                      fontSize: 9.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              controller.demandSubtitle.value.tr,
                              style: AppTypography.cardDetails.copyWith(
                                fontSize: 11.sp,
                                color: AppColors.softSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20.sp,
                      color: AppColors.softSlate,
                    ),
                  ],
                ),
              ),
              // 4. Primary CTA to Open Accept Ride View (shown only when there is an active/accepted ride)
              Obx(() {
                if (!controller.hasActiveRide.value) {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: [
                    SizedBox(height: 24.h),
                    InkWell(
                      onTap: controller.openAcceptRideOrSubscription,
                      borderRadius: BorderRadius.circular(18.r),
                      child: Container(
                        width: double.infinity,
                        height: 54.h,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(18.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.deepForestGreen
                                  .withValues(alpha: 0.35),
                              blurRadius: 16.r,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.routing,
                                  size: 19.sp,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8.w),
                                Flexible(
                                  child: Text(
                                    'Open Accept Ride View'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.primaryButton.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
