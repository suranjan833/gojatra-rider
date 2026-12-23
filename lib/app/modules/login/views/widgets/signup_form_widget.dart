import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/login_controller.dart';
import 'dob_calendar_sheet_widget.dart';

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
                    'Registering +91 @phone'.trParams({
                      'phone': controller.phoneNumber.value,
                    }),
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
                  'Change'.tr,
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

        _buildLabel('Full Name (as per Driving Licence) *'.tr),
        _buildInputField(
          controller: controller.fullNameController,
          hint: 'e.g. SBS'.tr,
          icon: Iconsax.user,
        ),
        SizedBox(height: 14.h),

        _buildLabel('Date of Birth *'.tr),
        _buildInputField(
          controller: controller.dobController,
          hint: 'Tap to select DD/MM/YYYY'.tr,
          icon: Iconsax.calendar_1,
          readOnly: true,
          onTap: () {
            HapticFeedback.selectionClick();
            controller.initCalendarFromText();
            Get.bottomSheet(
              const DobCalendarSheetWidget(),
              isScrollControlled: true,
            );
          },
        ),
        SizedBox(height: 14.h),

        _buildLabel('Emergency Contact Number *'.tr),
        _buildInputField(
          controller: controller.emergencyPhoneController,
          hint: '10-digit family or friend number'.tr,
          icon: Iconsax.call,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
        SizedBox(height: 16.h),

        _buildLabel('Select Vehicle Category *'.tr),
        SizedBox(height: 6.h),
        Obx(() {
          if (controller.isLoadingCategories.value) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final categories = controller.vehicleCategories;
          if (categories.isEmpty) {
            return Row(
              children: [
                Expanded(
                  child: Text(
                    'Could not load vehicle categories from server.'.tr,
                    style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                  ),
                ),
                TextButton(
                  onPressed: controller.loadVehicleCategories,
                  child: Text('Retry'.tr),
                ),
              ],
            );
          }

          final selectedSlug = controller.selectedVehicleSlug.value;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: categories.map((cat) {
              final isSelected = selectedSlug == cat.slug && !cat.isComingSoon;
              return InkWell(
                onTap: () => controller.selectVehicleCategory(cat),
                borderRadius: BorderRadius.circular(12.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: cat.isComingSoon
                        ? AppColors.stone
                        : isSelected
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cat.name,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: cat.isComingSoon
                              ? AppColors.softSlate
                              : isSelected
                                  ? Colors.white
                                  : AppColors.nearBlack,
                        ),
                      ),
                      if (cat.isComingSoon) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Text(
                            'Coming Soon'.tr,
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
        SizedBox(height: 16.h),

        Obx(() {
          final subOptions = controller.availableSubTypes;
          if (subOptions.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel(
                controller.isBikeCategorySelected
                    ? 'Two-Wheeler Type *'.tr
                    : 'Cab AC / Variant *'.tr,
              ),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: subOptions.map((opt) {
                  final isSelected = controller.selectedVehicleSubType.value == opt;
                  return InkWell(
                    onTap: () => controller.selectVehicleSubType(opt),
                    borderRadius: BorderRadius.circular(12.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.deepForestGreen : AppColors.softWhite,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected ? AppColors.deepForestGreen : AppColors.warmBeige,
                        ),
                      ),
                      child: Text(
                        opt.tr,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.nearBlack,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),
            ],
          );
        }),

        _buildLabel('Vehicle Name / Model *'.tr),
        _buildInputField(
          controller: controller.vehicleModelController,
          hint: 'e.g. Honda Activa / Maruti Dzire'.tr,
          icon: Iconsax.car,
          textCapitalization: TextCapitalization.words,
        ),
        SizedBox(height: 16.h),

        _buildLabel('Vehicle Registration Number *'.tr),
        _buildInputField(
          controller: controller.vehicleRegController,
          hint: 'e.g. WB 02 AJ 4492'.tr,
          icon: Iconsax.car,
          textCapitalization: TextCapitalization.characters,
        ),
        SizedBox(height: 24.h),

        // Submit Sign Up CTA
        Obx(
          () => InkWell(
            onTap: controller.isLoading.value
                ? null
                : () {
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
                child: controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Continue to KYC & Selfie'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.primaryButton
                                    .copyWith(fontSize: 15.5.sp),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(Icons.arrow_forward_rounded,
                                size: 18.sp, color: Colors.white),
                          ],
                        ),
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
    bool readOnly = false,
    VoidCallback? onTap,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      readOnly: readOnly,
      enableInteractiveSelection: !readOnly,
      onTap: onTap,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.nearBlack,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
        prefixIcon: Icon(icon, size: 18.sp, color: AppColors.deepForestGreen),
        suffixIcon: readOnly
            ? Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20.sp,
                color: AppColors.deepForestGreen,
              )
            : null,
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
