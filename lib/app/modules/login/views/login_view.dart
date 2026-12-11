import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/login_controller.dart';
import 'widgets/signup_form_widget.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        title: Obx(() {
          final step = controller.currentStep.value;
          String title = 'Captain Login / Sign Up'.tr;
          if (step == AuthStep.otpVerify) title = 'Verify OTP'.tr;
          if (step == AuthStep.signUpForm) title = 'Captain Sign Up'.tr;
          return Text(
            title,
            style: AppTypography.headingLarge.copyWith(
              fontSize: 18.sp,
              color: AppColors.nearBlack,
            ),
          );
        }),
        leading: Obx(() {
          if (controller.currentStep.value == AuthStep.phoneEntry) {
            return const SizedBox.shrink();
          }
          return IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: controller.goBackToPhoneEntry,
          );
        }),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Obx(() {
            final step = controller.currentStep.value;
            if (step == AuthStep.signUpForm) {
              return const SignupFormWidget();
            }
            if (step == AuthStep.otpVerify) {
              return _buildOtpStep();
            }
            return _buildPhoneStep();
          }),
        ),
      ),
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          'Enter your\nmobile number'.tr,
          style: AppTypography.destinationQuestion.copyWith(
            color: AppColors.nearBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Registered Captains will receive a login OTP. New numbers will open Captain Sign Up.'.tr,
          style: AppTypography.supportingCopy.copyWith(
            fontSize: 14.sp,
            color: AppColors.softSlate,
          ),
        ),
        SizedBox(height: 24.h),

        // Phone Input Card
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.softWhite,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.warmBeige, width: 1.2.w),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '+91',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: controller.phoneTextController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: AppTypography.inputText.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    hintText: '9876543210',
                    hintStyle: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // Helper hint chip for demo
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Icon(Iconsax.info_circle, size: 16.sp, color: AppColors.deepForestGreen),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Enter your 10-digit mobile number to receive an OTP. New Captains will be guided through Sign Up & KYC.'.tr,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 28.h),

        // Continue CTA
        Obx(
          () => InkWell(
            onTap: controller.isLoading.value ? null : controller.submitPhoneNumber,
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
                    : Text(
                        'Continue'.tr,
                        style: AppTypography.primaryButton.copyWith(fontSize: 16.sp),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          'Enter 4-digit OTP'.tr,
          style: AppTypography.destinationQuestion.copyWith(
            color: AppColors.nearBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Obx(
          () => Text(
            'Sent to +91 @phone'.trParams({
              'phone': controller.phoneNumber.value,
            }),
            style: AppTypography.supportingCopy.copyWith(
              fontSize: 14.5.sp,
              color: AppColors.softSlate,
            ),
          ),
        ),
        SizedBox(height: 24.h),
        TextField(
          controller: controller.otpTextController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 12,
            color: AppColors.deepForestGreen,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '••••',
            filled: true,
            fillColor: AppColors.primaryLight,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide(
                color: AppColors.deepForestGreen.withValues(alpha: 0.35),
                width: 1.5.w,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide(color: AppColors.deepForestGreen, width: 2.w),
            ),
          ),
        ),
        SizedBox(height: 16.h),

        // 30-second Resend OTP Timer / Button
        Obx(() {
          final secs = controller.resendSeconds.value;
          final formatted = '00:${secs.toString().padLeft(2, '0')}';
          return Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (secs > 0) ...[
                  Icon(
                    Iconsax.timer_1,
                    size: 15.sp,
                    color: AppColors.softSlate,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'Resend OTP in $formatted',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softSlate,
                    ),
                  ),
                ] else ...[
                  Text(
                    'Didn\'t receive OTP? '.tr,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  InkWell(
                    onTap: controller.isLoading.value
                        ? null
                        : controller.resendOtp,
                    borderRadius: BorderRadius.circular(8.r),
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                      child: Text(
                        'Resend OTP'.tr,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepForestGreen,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }),

        SizedBox(height: 22.h),
        InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            controller.verifyOtpAndLogin();
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            width: double.infinity,
            height: 54.h,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Center(
              child: Obx(
                () => controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Verify & Go Online'.tr,
                        style: AppTypography.primaryButton.copyWith(fontSize: 16.sp),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
