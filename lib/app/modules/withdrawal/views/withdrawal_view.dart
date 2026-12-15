import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../../../data/config/appimages.dart';
import '../../../routes/app_pages.dart';
import '../controllers/withdrawal_controller.dart';
import 'widgets/withdrawal_account_form_widget.dart';
import 'widgets/withdrawal_amount_history_widget.dart';

class WithdrawalView extends GetView<WithdrawalController> {
  const WithdrawalView({super.key});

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
                    AppColors.warmIvory.withValues(alpha: 0.96),
                    AppColors.warmIvory.withValues(alpha: 0.88),
                    AppColors.warmIvory.withValues(alpha: 0.65),
                    AppColors.warmIvory.withValues(alpha: 0.16),
                  ],
                  stops: const [0.0, 0.42, 0.74, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEditorialHeader(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.deepForestGreen,
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: controller.loadWithdrawalData,
                      color: AppColors.deepForestGreen,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 64.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBalanceHero(),
                            SizedBox(height: 16.h),
                            _buildLinkedMethodsSection(),
                            if (controller.showEditForm.value) ...[
                              SizedBox(height: 12.h),
                              const WithdrawalAccountFormWidget(),
                            ],
                            SizedBox(height: 14.h),
                            const WithdrawalAmountHistoryWidget(),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorialHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 16.w, 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.all(6.r),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 22.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'GoJatra',
                style: AppTypography.logoWordmark.copyWith(
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: AppColors.deepForestGreen,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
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
                        right: 0,
                        top: -1,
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
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              'Withdraw & Payout Accounts'.tr,
              style: AppTypography.headingLarge.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceHero() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.champagneGold.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WITHDRAWABLE BALANCE'.tr,
                  style: AppTypography.welcomeLabel.copyWith(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: const Color(0xFFE7D39C),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '₹${controller.withdrawableBalance.value.toStringAsFixed(2)}',
                  style: AppTypography.fare.copyWith(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999.r),
              border: Border.all(
                color: AppColors.champagneGold.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.flash_1,
                  size: 13.sp,
                  color: const Color(0xFFF6D77B),
                ),
                SizedBox(width: 5.w),
                Text(
                  'Instant / IMPS'.tr,
                  style: AppTypography.recommendedBadge.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedMethodsSection() {
    final acc = controller.payoutAccount.value;
    final selected = controller.selectedPayoutMode.value;
    final formOpen = controller.showEditForm.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Select Payout Destination'.tr,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
              ),
            ),
            InkWell(
              onTap: () => controller.showEditForm.toggle(),
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      formOpen ? Icons.close_rounded : Iconsax.edit_2,
                      size: 15.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      formOpen ? 'Close'.tr : 'Add / Edit'.tr,
                      style: AppTypography.recommendedBadge.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: _buildMethodTile(
                title: 'UPI ID'.tr,
                subtitle: acc.hasUpi ? acc.upiId : 'Not Linked'.tr,
                linked: acc.hasUpi,
                selected: selected == 'upi',
                icon: Iconsax.arrow_up_1,
                onTap: () => acc.hasUpi
                    ? controller.selectPayoutMode('upi')
                    : controller.openFormTab('upi'),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _buildMethodTile(
                title: 'Bank Account'.tr,
                subtitle: acc.hasBank
                    ? '${acc.bankName} ${acc.accountNumberMasked}'
                    : 'Not Linked'.tr,
                linked: acc.hasBank,
                selected: selected == 'bank',
                icon: Iconsax.bank,
                onTap: () => acc.hasBank
                    ? controller.selectPayoutMode('bank')
                    : controller.openFormTab('bank'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMethodTile({
    required String title,
    required String subtitle,
    required bool linked,
    required bool selected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(13.r),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryLight.withValues(alpha: 0.72)
              : AppColors.softWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.deepForestGreen : AppColors.warmBeige,
            width: selected ? 1.5 : 1.0,
          ),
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
                Container(
                  width: 28.r,
                  height: 28.r,
                  decoration: BoxDecoration(
                    color: linked
                        ? AppColors.deepForestGreen
                        : AppColors.deepForestGreen.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 14.sp,
                    color: linked ? Colors.white : AppColors.deepForestGreen,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: linked
                        ? AppColors.primaryLight
                        : const Color(0xFFF6E6BA),
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    linked ? 'Linked'.tr : 'Add'.tr,
                    style: AppTypography.recommendedBadge.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: linked
                          ? AppColors.deepForestGreen
                          : const Color(0xFF916C18),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              title,
              style: AppTypography.locationTitle.copyWith(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardDetails.copyWith(
                fontSize: 11.sp,
                color: AppColors.softSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
