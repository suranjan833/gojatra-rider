import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../../../data/config/appimages.dart';
import '../../../routes/app_pages.dart';
import '../controllers/earnings_controller.dart';
import 'widgets/earnings_metric_cards_widget.dart';
import 'widgets/incentive_card_widget.dart';
import 'widgets/payout_sheet_widget.dart';

class EarningsView extends GetView<EarningsController> {
  const EarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.homeBackground,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (_, _, _) => Container(color: AppColors.warmIvory),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.warmIvory.withValues(alpha: 0.18),
                    AppColors.warmIvory.withValues(alpha: 0.30),
                    AppColors.warmIvory.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Editorial Header
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 10.h, 16.w, 4.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GoJatra',
                              style: AppTypography.logoWordmark.copyWith(
                                color: AppColors.deepForestGreen,
                                fontSize: 21.sp,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Earnings & Payouts'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingLarge.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Get.toNamed(Routes.NOTIFICATIONS),
                        borderRadius: BorderRadius.circular(14.r),
                        child: Padding(
                          padding: EdgeInsets.all(6.r),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Iconsax.notification,
                                size: 22.sp,
                                color: AppColors.nearBlack,
                              ),
                              Positioned(
                                top: -1,
                                right: 0,
                                child: Container(
                                  width: 8.r,
                                  height: 8.r,
                                  decoration: BoxDecoration(
                                    color: AppColors.champagneGold,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.warmIvory,
                                      width: 1.2,
                                    ),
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

                Obx(
                  () => controller.isLoading.value
                      ? const LinearProgressIndicator(
                          minHeight: 2,
                          color: AppColors.deepForestGreen,
                          backgroundColor: Colors.transparent,
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.fetchEarnings,
                    color: AppColors.deepForestGreen,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 16.w,
                        right: 16.w,
                        top: 8.h,
                        bottom: 120.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTimeframeSelector(),
                          SizedBox(height: 14.h),
                          const EarningsMetricCardsWidget(),
                          SizedBox(height: 14.h),
                          const PayoutSheetWidget(),
                          SizedBox(height: 16.h),
                          Obx(() {
                            final list = controller.incentivesList;
                            return Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.r),
                              decoration: BoxDecoration(
                                color: AppColors.softWhite,
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: AppColors.warmBeige,
                                  width: 1.w,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 10.r,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Icon(
                                              Iconsax.gift,
                                              size: 16.sp,
                                              color: AppColors.deepForestGreen,
                                            ),
                                            SizedBox(width: 6.w),
                                            Flexible(
                                              child: Text(
                                                'Active Incentives & Quests'.tr,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography
                                                    .headingLarge
                                                    .copyWith(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.nearBlack,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '@count Available'.trParams({
                                              'count': '${list.length}',
                                            }),
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: AppColors.deepForestGreen,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            size: 16.sp,
                                            color: AppColors.deepForestGreen,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  if (list.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 14.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceWarm,
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        border: Border.all(
                                          color: AppColors.warmBeige,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 34.r,
                                            height: 34.r,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryLight,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Iconsax.award,
                                              size: 17.sp,
                                              color: AppColors.deepForestGreen,
                                            ),
                                          ),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'No active quests right now'
                                                      .tr,
                                                  style: AppTypography
                                                      .locationTitle
                                                      .copyWith(
                                                    fontSize: 12.5.sp,
                                                    color: AppColors.nearBlack,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  'New ride bonus tasks will appear here automatically.'
                                                      .tr,
                                                  style: AppTypography
                                                      .cardDetails
                                                      .copyWith(
                                                    fontSize: 11.sp,
                                                    color: AppColors.softSlate,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    ...list.map(
                                      (target) =>
                                          IncentiveCardWidget(target: target),
                                    ),
                                ],
                              ),
                            );
                          }),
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

  Widget _buildTimeframeSelector() {
    return Obx(() {
      final selected = controller.selectedTimeframe.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip(
              'Today'.tr,
              EarningsTimeframe.today,
              selected == EarningsTimeframe.today,
            ),
            SizedBox(width: 8.w),
            _buildChip(
              'This Week'.tr,
              EarningsTimeframe.thisWeek,
              selected == EarningsTimeframe.thisWeek,
            ),
            SizedBox(width: 8.w),
            _buildChip(
              'This Month'.tr,
              EarningsTimeframe.thisMonth,
              selected == EarningsTimeframe.thisMonth,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildChip(
    String label,
    EarningsTimeframe timeframe,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        controller.setTimeframe(timeframe);
      },
      borderRadius: BorderRadius.circular(999.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForestGreen : AppColors.softWhite,
          borderRadius: BorderRadius.circular(999.r),
          border: Border.all(
            color: isSelected ? AppColors.deepForestGreen : AppColors.warmBeige,
            width: 1.w,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.calendar_1,
              size: 14.sp,
              color: isSelected ? Colors.white : AppColors.softSlate,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.nearBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
