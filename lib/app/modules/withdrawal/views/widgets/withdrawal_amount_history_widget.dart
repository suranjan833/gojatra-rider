import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/withdrawal_controller.dart';
import '../../models/withdrawal_models.dart';

class WithdrawalAmountHistoryWidget extends GetView<WithdrawalController> {
  const WithdrawalAmountHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final busy = controller.isSubmitting.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.r),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.warmBeige),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Iconsax.gift,
                      size: 18.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Withdraw Amount'.tr,
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                TextField(
                  controller: controller.amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.fare.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle: AppTypography.fare.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                    hintText: '0.00',
                    hintStyle: AppTypography.fare.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack.withValues(alpha: 0.65),
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF6F1E6),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.champagneGold.withValues(alpha: 0.35),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.champagneGold.withValues(alpha: 0.35),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(
                        color: AppColors.deepForestGreen,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    _quickChip('₹200', () => controller.setQuickAmount(200)),
                    SizedBox(width: 8.w),
                    _quickChip('₹500', () => controller.setQuickAmount(500)),
                    SizedBox(width: 8.w),
                    _quickChip('₹1000', () => controller.setQuickAmount(1000)),
                    SizedBox(width: 8.w),
                    _quickChip(
                      'Max'.tr,
                      () => controller.setQuickAmount(
                        controller.withdrawableBalance.value,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                InkWell(
                  onTap: busy ? null : controller.submitWithdrawal,
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    width: double.infinity,
                    height: 46.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: busy
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Iconsax.send_2,
                                  size: 16.sp,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'Withdraw Now'.tr,
                                  style: AppTypography.primaryButton.copyWith(
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (controller.withdrawals.isNotEmpty) ...[
            SizedBox(height: 18.h),
            Text(
              'Recent Withdrawals'.tr,
              style: AppTypography.headingLarge.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 8.h),
            ...controller.withdrawals.map(_buildWithdrawalTile),
          ],
        ],
      );
    });
  }

  Widget _quickChip(String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 7.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(999.r),
          ),
          child: Text(
            label,
            style: AppTypography.recommendedBadge.copyWith(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.deepForestGreen,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWithdrawalTile(WithdrawalRecord item) {
    final isDone = item.status == 'completed';
    final isRejected = item.status == 'rejected';
    final badgeBg = isDone
        ? AppColors.primaryLight
        : isRejected
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFFEF3C7);
    final badgeFg = isDone
        ? AppColors.deepForestGreen
        : isRejected
            ? AppColors.error
            : const Color(0xFFB45309);

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              item.payoutMode == 'bank' ? Iconsax.bank : Iconsax.flash_circle,
              size: 17.sp,
              color: AppColors.deepForestGreen,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹${item.amount.toStringAsFixed(2)} • ${item.withdrawalCode}',
                  style: AppTypography.locationTitle.copyWith(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                Text(
                  '${item.accountSnapshot} • ${item.createdAt}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardDetails.copyWith(
                    fontSize: 10.sp,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              item.status.toUpperCase(),
              style: AppTypography.recommendedBadge.copyWith(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w800,
                color: badgeFg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
