import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Column(
          children: [
            // Top Skip Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'GO JATRA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.logoWordmark.copyWith(
                        color: AppColors.deepForestGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Obx(() {
                      final status = controller.kycStatus.value;
                      final isApproved = status == 'approved';
                      return TextButton(
                        onPressed: controller.isCheckingStatus.value
                            ? null
                            : controller.finishOnboarding,
                        child: Text(
                          isApproved ? 'Skip' : 'Check Status',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.secondaryAction.copyWith(
                            fontSize: 13.5.sp,
                            color: AppColors.deepForestGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // Onboarding Slides
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                itemCount: controller.slides.length,
                itemBuilder: (context, index) {
                  final slide = controller.slides[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Visual Hero Card
                        Container(
                          width: double.infinity,
                          height: 210.h,
                          padding: EdgeInsets.all(22.r),
                          decoration: BoxDecoration(
                            gradient: AppColors.forestCharcoalGradient,
                            borderRadius: BorderRadius.circular(26.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 20.r,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: AppColors.champagneGold
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  slide.badge,
                                  style: TextStyle(
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.champagneGold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              Center(
                                child: Icon(
                                  index == 0
                                      ? Iconsax.shield_tick
                                      : index == 1
                                          ? Iconsax.wallet_3
                                          : Iconsax.routing_2,
                                  size: 64.sp,
                                  color: AppColors.champagneGold,
                                ),
                              ),
                              Text(
                                slide.highlight,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.stone,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 28.h),

                        Text(
                          slide.title,
                          style: AppTypography.destinationQuestion.copyWith(
                            color: AppColors.nearBlack,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          slide.description,
                          style: AppTypography.supportingCopy.copyWith(
                            fontSize: 14.5.sp,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Dots + Action Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 20.h),
              child: Column(
                children: [
                  Obx(() {
                    final active = controller.currentPage.value;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(controller.slides.length, (i) {
                        final isCurrent = i == active;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: isCurrent ? 24.w : 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.deepForestGreen
                                : AppColors.warmBeige,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        );
                      }),
                    );
                  }),
                  SizedBox(height: 20.h),

                  Obx(() {
                    final isLast = controller.currentPage.value ==
                        controller.slides.length - 1;
                    return InkWell(
                      onTap: controller.nextOrFinish,
                      borderRadius: BorderRadius.circular(18.r),
                      child: Container(
                        width: double.infinity,
                        height: 54.h,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(18.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.deepForestGreen
                                  .withValues(alpha: 0.3),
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
                                    isLast ? 'Go to Captain Dashboard' : 'Next',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.primaryButton
                                        .copyWith(fontSize: 15.5.sp),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19.sp,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
