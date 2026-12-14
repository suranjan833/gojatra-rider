import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/withdrawal_controller.dart';
import '../models/withdrawal_models.dart';

class WithdrawalView extends GetView<WithdrawalController> {
  const WithdrawalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Withdraw & Payout Accounts'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 17.sp,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.deepForestGreen),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadWithdrawalData,
            color: AppColors.deepForestGreen,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBalanceHero(),
                  SizedBox(height: 14.h),
                  _buildLinkedMethodsSection(),
                  if (controller.showEditForm.value) ...[
                    SizedBox(height: 12.h),
                    _buildAddEditAccountCard(),
                  ],
                  SizedBox(height: 14.h),
                  _buildWithdrawAmountCard(),
                  if (controller.withdrawals.isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    _buildHistorySection(),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBalanceHero() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppColors.champagneGold.withValues(alpha: 0.35),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.16),
            blurRadius: 14.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WITHDRAWABLE BALANCE'.tr,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: AppColors.champagneGold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '₹${controller.withdrawableBalance.value.toStringAsFixed(2)}',
                  style: AppTypography.brandTitle.copyWith(
                    fontSize: 28.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.champagneGold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.flash_1,
                    size: 14.sp, color: AppColors.champagneGold),
                SizedBox(width: 4.w),
                Text(
                  'Instant / IMPS'.tr,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.champagneGold,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Select Payout Destination'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 14.5.sp,
                  color: AppColors.nearBlack,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            TextButton.icon(
              onPressed: () {
                controller.showEditForm.value = !controller.showEditForm.value;
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                controller.showEditForm.value
                    ? Icons.close_rounded
                    : Iconsax.edit_2,
                size: 14.sp,
                color: AppColors.deepForestGreen,
              ),
              label: Text(
                controller.showEditForm.value
                    ? 'Close'.tr
                    : 'Add / Edit'.tr,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForestGreen,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: _buildMethodTile(
                mode: 'upi',
                icon: Iconsax.flash_circle,
                title: 'UPI ID'.tr,
                subtitle: acc.hasUpi ? acc.upiId : 'Not Linked'.tr,
                linked: acc.hasUpi,
                selected: selected == 'upi',
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _buildMethodTile(
                mode: 'bank',
                icon: Iconsax.bank,
                title: 'Bank Account'.tr,
                subtitle: acc.hasBank ? acc.accountNumberMasked : 'Not Linked'.tr,
                linked: acc.hasBank,
                selected: selected == 'bank',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMethodTile({
    required String mode,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool linked,
    required bool selected,
  }) {
    return GestureDetector(
      onTap: () {
        controller.selectPayoutMode(mode);
        if (!linked) {
          controller.openFormTab(mode);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF3F8F5) : AppColors.softWhite,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selected ? AppColors.deepForestGreen : AppColors.warmBeige,
            width: selected ? 1.6.w : 1.w,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 18.sp, color: AppColors.deepForestGreen),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: linked
                        ? AppColors.primaryLight
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    linked ? 'Linked'.tr : 'Add'.tr,
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w800,
                      color: linked
                          ? AppColors.deepForestGreen
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp,
                color: AppColors.softSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddEditAccountCard() {
    final tab = controller.activeFormTab.value;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildFormTabButton(
                  label: 'Bank Account'.tr,
                  active: tab == 'bank',
                  onTap: () => controller.activeFormTab.value = 'bank',
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _buildFormTabButton(
                  label: 'UPI ID'.tr,
                  active: tab == 'upi',
                  onTap: () => controller.activeFormTab.value = 'upi',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (tab == 'bank') ...[
            _buildInputField(
              controller: controller.holderNameController,
              label: 'Account Holder Name'.tr,
              hint: 'As per bank passbook'.tr,
            ),
            SizedBox(height: 8.h),
            _buildInputField(
              controller: controller.bankNameController,
              label: 'Bank Name'.tr,
              hint: 'e.g. State Bank of India'.tr,
            ),
            SizedBox(height: 8.h),
            _buildInputField(
              controller: controller.accountNumberController,
              label: 'Account Number'.tr,
              hint: '9 - 18 digits'.tr,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 8.h),
            _buildInputField(
              controller: controller.ifscController,
              label: 'IFSC Code'.tr,
              hint: 'e.g. SBIN0001234'.tr,
              textCapitalization: TextCapitalization.characters,
            ),
            SizedBox(height: 12.h),
            _buildSaveButton(
              label: 'Save Bank Account'.tr,
              busy: controller.isSavingPayout.value,
              onTap: controller.saveBankAccount,
            ),
          ] else ...[
            _buildInputField(
              controller: controller.upiController,
              label: 'UPI ID'.tr,
              hint: 'e.g. name@okicici / phone@ybl'.tr,
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 12.h),
            _buildSaveButton(
              label: 'Save UPI ID'.tr,
              busy: controller.isSavingPayout.value,
              onTap: controller.saveUpiId,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormTabButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: active ? AppColors.deepForestGreen : AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.softSlate,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: AppColors.surfaceWarm,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.warmBeige),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.warmBeige),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: AppColors.deepForestGreen),
        ),
      ),
    );
  }

  Widget _buildSaveButton({
    required String label,
    required bool busy,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 42.h,
      child: ElevatedButton(
        onPressed: busy ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepForestGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: busy
            ? SizedBox(
                width: 18.r,
                height: 18.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildWithdrawAmountCard() {
    final busy = controller.isSubmitting.value;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Withdraw Amount'.tr,
            style: AppTypography.headingLarge.copyWith(
              fontSize: 14.sp,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 10.h),
          TextField(
            controller: controller.amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
            ),
            decoration: InputDecoration(
              prefixText: '₹ ',
              prefixStyle: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForestGreen,
              ),
              hintText: '0.00',
              isDense: true,
              filled: true,
              fillColor: AppColors.surfaceWarm,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.warmBeige),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.warmBeige),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.deepForestGreen),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            children: [
              _quickChip('₹200', () => controller.setQuickAmount(200)),
              _quickChip('₹500', () => controller.setQuickAmount(500)),
              _quickChip('₹1000', () => controller.setQuickAmount(1000)),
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
              height: 48.h,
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
                          Icon(Iconsax.send_2, size: 16.sp, color: Colors.white),
                          SizedBox(width: 8.w),
                          Text(
                            'Withdraw Now'.tr,
                            style: AppTypography.primaryButton.copyWith(
                              fontSize: 14.5.sp,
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
  }

  Widget _quickChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForestGreen,
        ),
      ),
      backgroundColor: AppColors.primaryLight,
      side: BorderSide.none,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      onPressed: onTap,
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Withdrawals'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 14.5.sp,
            color: AppColors.nearBlack,
          ),
        ),
        SizedBox(height: 8.h),
        ...controller.withdrawals.map(_buildWithdrawalTile),
      ],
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
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                Text(
                  '${item.accountSnapshot} • ${item.createdAt}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              item.status.toUpperCase(),
              style: TextStyle(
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
