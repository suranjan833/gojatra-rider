import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gojatrarider/app/data/config/app_typography.dart';
import 'package:gojatrarider/app/data/config/appcolor.dart';
import '../../controllers/earnings_controller.dart';

class EarningsMetricCardsWidget extends GetView<EarningsController> {
  const EarningsMetricCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final rangeLabel = controller.dateRangeLabel.value;
      return Column(
        children: [
          // Compact Hero Balance Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              gradient: AppColors.forestCharcoalGradient,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: AppColors.champagneGold.withValues(alpha: 0.25),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 16.r,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.chart_21,
                            size: 14.sp,
                            color: AppColors.champagneGold,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              'GROSS EARNINGS'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.welcomeLabel.copyWith(
                                color: AppColors.stone,
                                fontSize: 10.5.sp,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.champagneGold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        rangeLabel.isNotEmpty
                            ? rangeLabel
                            : 'Live Settlement'.tr,
                        style: TextStyle(
                          fontSize: 9.5.sp,
                          color: AppColors.champagneGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  '₹${controller.grossEarnings.value.toStringAsFixed(2)}',
                  style: AppTypography.brandTitle.copyWith(
                    color: Colors.white,
                    fontSize: 28.sp,
                  ),
                ),
                SizedBox(height: 12.h),
                const Divider(color: Color(0xFF233B2E), height: 1),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: _buildSubStat(
                        label: 'Trips'.tr,
                        value: '${controller.completedTrips.value}',
                        icon: Iconsax.car,
                      ),
                    ),
                    Expanded(
                      child: _buildSubStat(
                        label: 'Online Hrs'.tr,
                        value: '${controller.onlineHours.value}h',
                        icon: Iconsax.clock,
                      ),
                    ),
                    Expanded(
                      child: _buildSubStat(
                        label: 'Cash In Hand'.tr,
                        value: '₹${controller.cashCollected.value.toInt()}',
                        icon: Iconsax.money_tick,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // Compact Breakdown Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.warmBeige, width: 1.w),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Iconsax.chart_2,
                      size: 16.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Earnings Breakdown'.tr,
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 14.5.sp,
                        color: AppColors.nearBlack,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                _buildBreakdownRow(
                  'Digital Payments & UPI'.tr,
                  controller.digitalEarnings.value,
                  AppColors.deepForestGreen,
                  icon: Iconsax.card,
                  iconColor: AppColors.deepForestGreen,
                ),
                SizedBox(height: 9.h),
                _buildBreakdownRow(
                  'Cash Collected by You'.tr,
                  controller.cashCollected.value,
                  const Color(0xFFD97706),
                  icon: Iconsax.money_recive,
                  iconColor: AppColors.deepForestGreen,
                ),
                SizedBox(height: 9.h),
                _buildBreakdownRow(
                  'Incentive & Quests Bonus'.tr,
                  controller.incentiveEarned.value,
                  AppColors.deepForestGreen,
                  icon: Iconsax.gift,
                  iconColor: AppColors.deepForestGreen,
                ),
                SizedBox(height: 9.h),
                _buildBreakdownRow(
                  'Platform Service Fee'.tr,
                  controller.platformFeeTotal.value,
                  controller.platformFeeTotal.value > 0
                      ? AppColors.error
                      : AppColors.softSlate,
                  icon: Iconsax.star_1,
                  iconColor: AppColors.champagneGold,
                  isDeduction: controller.platformFeeTotal.value > 0,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSubStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5.sp, color: AppColors.champagneGold),
        SizedBox(width: 5.w),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5.sp,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(
    String title,
    double amount,
    Color amountColor, {
    required IconData icon,
    required Color iconColor,
    bool isDeduction = false,
  }) {
    final prefix = amount == 0
        ? ''
        : isDeduction
            ? '-'
            : '+';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(icon, size: 15.sp, color: iconColor),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardDetails.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          '$prefix₹${amount.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: amountColor,
          ),
        ),
      ],
    );
  }
}
