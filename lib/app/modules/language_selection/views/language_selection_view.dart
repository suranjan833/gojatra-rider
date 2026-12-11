import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/language_selection_controller.dart';

class LanguageSelectionView extends GetView<LanguageSelectionController> {
  const LanguageSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),
              // Brand Pill
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: AppColors.deepForestGreen.withValues(alpha: 0.25),
                    width: 1.w,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.language_square,
                      size: 16.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'GO JATRA CAPTAIN',
                      style: AppTypography.welcomeLabel.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.deepForestGreen,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              Text(
                'Choose your\npreferred language'.tr,
                style: AppTypography.destinationQuestion.copyWith(
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Select a language to continue setting up your Captain account.'.tr,
                style: AppTypography.supportingCopy.copyWith(
                  fontSize: 14.5.sp,
                  color: AppColors.softSlate,
                ),
              ),
              SizedBox(height: 24.h),

              // Language List
              Expanded(
                child: ListView.separated(
                  itemCount: controller.languages.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final lang = controller.languages[index];
                    return Obx(() {
                      final isSelected =
                          controller.selectedLanguageCode.value == lang.code;
                      return InkWell(
                        onTap: () => controller.selectLanguage(lang),
                        borderRadius: BorderRadius.circular(18.r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.all(16.r),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryLight
                                : AppColors.softWhite,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.deepForestGreen
                                  : AppColors.warmBeige,
                              width: isSelected ? 1.8.w : 1.w,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10.r,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.deepForestGreen
                                      : AppColors.surfaceWarm,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    lang.code.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.nearBlack,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          lang.nativeName,
                                          style: AppTypography.rideName.copyWith(
                                            fontSize: 16.sp,
                                            color: AppColors.nearBlack,
                                          ),
                                        ),
                                        if (lang.code != 'en') ...[
                                          SizedBox(width: 8.w),
                                          Text(
                                            '(${lang.name})',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: AppColors.softSlate,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      lang.subtitle.tr,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.softSlate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 22.sp,
                                color: isSelected
                                    ? AppColors.deepForestGreen
                                    : AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),

              // Notice banner when non-English language is selected
              Obx(() {
                final banner = controller.statusBanner.value;
                if (banner.isEmpty) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColors.champagneGold,
                      width: 1.w,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.info_circle,
                        size: 18.sp,
                        color: const Color(0xFFB45309),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          banner,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Continue CTA
              InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  controller.continueToLogin();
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Continue'.tr,
                          style: AppTypography.primaryButton.copyWith(
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20.sp,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
