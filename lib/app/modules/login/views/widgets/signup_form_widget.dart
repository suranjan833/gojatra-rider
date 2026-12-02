import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../../../data/models/captain_profile_model.dart';
import '../../controllers/login_controller.dart';

class SignupFormWidget extends GetView<LoginController> {
  const SignupFormWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phone Badge
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.deepForestGreen.withValues(alpha: 0.25),
              width: 1.w,
            ),
          ),
          child: Row(
            children: [
              Icon(Iconsax.mobile, size: 16.sp, color: AppColors.deepForestGreen),
              SizedBox(width: 8.w),
              Expanded(
                child: Obx(
                  () => Text(
                    'Registering +91 ${controller.phoneNumber.value}',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: controller.goBackToPhoneEntry,
                child: Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForestGreen,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),

        _buildLabel('Full Name (as per Driving Licence)'),
        _buildInputField(
          controller: controller.fullNameController,
          hint: 'e.g. Subhashish Das',
          icon: Iconsax.user,
        ),
        SizedBox(height: 14.h),

        _buildLabel('Date of Birth (Optional)'),
        _buildInputField(
          controller: controller.dobController,
          hint: 'DD/MM/YYYY',
          icon: Iconsax.calendar_1,
        ),
        SizedBox(height: 14.h),

        _buildLabel('Emergency Contact Number'),
        _buildInputField(
          controller: controller.emergencyPhoneController,
          hint: '10-digit family or friend number',
          icon: Iconsax.call,
          keyboardType: TextInputType.phone,
        ),
        SizedBox(height: 16.h),

        _buildLabel('Select Vehicle Category'),
        SizedBox(height: 6.h),
        Obx(() {
          final selected = controller.selectedVehicleType.value;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: VehicleServiceType.values.map((type) {
              final isSelected = selected == type;
              return InkWell(
                onTap: () => controller.selectVehicleType(type),
                borderRadius: BorderRadius.circular(12.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.deepForestGreen
                        : AppColors.softWhite,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.deepForestGreen
                          : AppColors.warmBeige,
                      width: 1.w,
                    ),
                  ),
                  child: Text(
                    type.label,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.nearBlack,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }),
        SizedBox(height: 16.h),

        _buildLabel('Vehicle Registration Number'),
        _buildInputField(
          controller: controller.vehicleRegController,
          hint: 'e.g. WB 02 AJ 4492',
          icon: Iconsax.car,
          textCapitalization: TextCapitalization.characters,
        ),
        SizedBox(height: 24.h),

        // Submit Sign Up CTA
        InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            controller.submitSignUp();
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            width: double.infinity,
            height: 54.h,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepForestGreen.withValues(alpha: 0.3),
                  blurRadius: 16.r,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'Continue to KYC & Selfie',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.primaryButton.copyWith(fontSize: 15.5.sp),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(Icons.arrow_forward_rounded, size: 18.sp, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.nearBlack,
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.nearBlack,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
        prefixIcon: Icon(icon, size: 18.sp, color: AppColors.deepForestGreen),
        filled: true,
        fillColor: AppColors.softWhite,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.warmBeige, width: 1.w),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.deepForestGreen, width: 1.5.w),
        ),
      ),
    );
  }
}
