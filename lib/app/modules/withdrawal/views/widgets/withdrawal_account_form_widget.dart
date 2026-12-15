import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/withdrawal_controller.dart';

class WithdrawalAccountFormWidget extends GetView<WithdrawalController> {
  const WithdrawalAccountFormWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isBankTab = controller.activeFormTab.value == 'bank';
      final busy = controller.isSavingPayout.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildFormTabButton(
                  label: 'Bank Account'.tr,
                  icon: Iconsax.bank,
                  active: isBankTab,
                  onTap: () => controller.openFormTab('bank'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildFormTabButton(
                  label: 'UPI ID'.tr,
                  icon: Iconsax.flash_1,
                  active: !isBankTab,
                  onTap: () => controller.openFormTab('upi'),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (isBankTab) ...[
            _buildInputField(
              textController: controller.holderNameController,
              hint: 'Account Holder Name'.tr,
              icon: Iconsax.user_octagon,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 9.h),
            _buildInputField(
              textController: controller.bankNameController,
              hint: 'Bank Name'.tr,
              icon: Iconsax.bank,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 9.h),
            _buildInputField(
              textController: controller.accountNumberController,
              hint: 'Account Number'.tr,
              icon: Iconsax.card,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 9.h),
            _buildInputField(
              textController: controller.ifscController,
              hint: 'IFSC Code'.tr,
              icon: Iconsax.code_1,
              textCapitalization: TextCapitalization.characters,
            ),
            SizedBox(height: 12.h),
            _buildSaveButton(
              label: 'Save Bank Account'.tr,
              busy: busy,
              onTap: controller.saveBankAccount,
            ),
          ] else ...[
            _buildInputField(
              textController: controller.upiController,
              hint: 'UPI ID (e.g., captain@okicici)'.tr,
              icon: Iconsax.flash_1,
            ),
            SizedBox(height: 12.h),
            _buildSaveButton(
              label: 'Save UPI ID'.tr,
              busy: busy,
              onTap: controller.saveUpiId,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildFormTabButton({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 11.h),
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGradient : null,
          color: active ? null : const Color(0xFFF3EBDC),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: active
                ? AppColors.deepForestGreen
                : AppColors.champagneGold.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: active ? Colors.white : AppColors.champagneGold,
            ),
            SizedBox(width: 7.w),
            Text(
              label,
              style: AppTypography.locationTitle.copyWith(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.nearBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController textController,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: textController,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: AppTypography.locationTitle.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.nearBlack,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.cardDetails.copyWith(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.softSlate,
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: 12.w, right: 8.w),
          child: Icon(
            icon,
            size: 17.sp,
            color: AppColors.softSlate,
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 38.w, minHeight: 38.h),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF6F1E6),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: BorderSide(
            color: AppColors.champagneGold.withValues(alpha: 0.35),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: BorderSide(
            color: AppColors.champagneGold.withValues(alpha: 0.35),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: const BorderSide(
            color: AppColors.deepForestGreen,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton({
    required String label,
    required bool busy,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: busy ? null : onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        height: 46.h,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepForestGreen.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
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
                      Iconsax.shield_tick,
                      size: 17.sp,
                      color: const Color(0xFFF6E7BE),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      label,
                      style: AppTypography.primaryButton.copyWith(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
