import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gojatrarider/app/data/config/app_typography.dart';
import 'package:gojatrarider/app/data/config/appcolor.dart';
import '../../controllers/earnings_controller.dart';

class PayoutSheetWidget extends GetView<EarningsController> {
  const PayoutSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasAccount = controller.hasLinkedAccount.value;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.warmBeige, width: 1.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.wallet_2,
                        size: 16.sp,
                        color: AppColors.deepForestGreen,
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          'Payout & Withdrawal'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headingLarge.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.nearBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: hasAccount
                        ? AppColors.primaryLight
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    hasAccount
                        ? controller.payoutStatus.value.tr
                        : 'Setup Required'.tr,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w700,
                      color: hasAccount
                          ? AppColors.deepForestGreen
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Iconsax.bank,
                    size: 18.sp,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.bankAccountMasked.value.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.locationTitle.copyWith(
                          fontSize: 12.5.sp,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        'UPI: @upi'.trParams({
                          'upi': controller.upiId.value.tr,
                        }),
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
                InkWell(
                  onTap: controller.openWithdrawalPage,
                  borderRadius: BorderRadius.circular(999.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hasAccount ? 'Edit'.tr : 'Add Bank / UPI'.tr,
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14.sp,
                          color: AppColors.deepForestGreen,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            InkWell(
              onTap: () {
                HapticFeedback.mediumImpact();
                controller.openWithdrawalPage();
              },
              borderRadius: BorderRadius.circular(999.r),
              child: Container(
                width: double.infinity,
                height: 46.h,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.send_2, size: 15.sp, color: Colors.white),
                      SizedBox(width: 8.w),
                      Text(
                        'Withdraw ₹@amount'.trParams({
                          'amount': controller.netBalance.value.toStringAsFixed(2),
                        }),
                        style: AppTypography.primaryButton.copyWith(
                          fontSize: 13.5.sp,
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
    });
  }
}
