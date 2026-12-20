import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/subscription_controller.dart';

class SlideToPayWidget extends GetView<SubscriptionController> {
  const SlideToPayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plan = controller.selectedPlan;
      final busy =
          controller.isProcessingPayment.value ||
          controller.isVerifyingPayment.value;
      final disabled = plan == null || busy;

      if (busy) {
        return Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepForestGreen.withValues(alpha: 0.3),
                blurRadius: 14.r,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  controller.isVerifyingPayment.value
                      ? 'Verifying Payment...'.tr
                      : 'Opening Cashfree...'.tr,
                  style: AppTypography.primaryButton.copyWith(
                    fontSize: 14.5.sp,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (plan == null) {
        return Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            color: AppColors.stone,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Center(
            child: Text(
              'Select a Plan'.tr,
              style: AppTypography.primaryButton.copyWith(
                fontSize: 15.sp,
                color: AppColors.softSlate,
              ),
            ),
          ),
        );
      }

      final label = controller.isSubscribed
          ? 'Slide to Renew (+@dur) • ₹@amount'.trParams({
              'dur': plan.durationLabel,
              'amount': plan.amount.toStringAsFixed(0),
            })
          : 'Slide to Pay ₹@amount'.trParams({
              'amount': plan.amount.toStringAsFixed(0),
            });

      return LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          final thumbSize = 48.r;
          final padding = 4.w;
          final maxDrag = (trackWidth - thumbSize - padding * 2).clamp(
            1.0,
            999.0,
          );

          Future<void> handleDragComplete() async {
            if (controller.slideProgress.value >= 0.70) {
              HapticFeedback.heavyImpact();
              controller.updateSlideProgress(1.0);
              await controller.payWithCashfree();
              controller.resetSlide();
            } else {
              HapticFeedback.lightImpact();
              controller.resetSlide();
            }
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: disabled
                ? null
                : (details) {
                    final next =
                        controller.slideProgress.value +
                        (details.delta.dx / maxDrag);
                    controller.updateSlideProgress(next);
                  },
            onHorizontalDragEnd: disabled ? null : (_) => handleDragComplete(),
            onHorizontalDragCancel: disabled ? null : controller.resetSlide,
            child: Container(
              width: trackWidth,
              height: 56.h,
              decoration: BoxDecoration(
                gradient: AppColors.forestCharcoalGradient,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(
                  color: AppColors.champagneGold.withValues(alpha: 0.55),
                  width: 1.2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.forestCharcoal.withValues(alpha: 0.25),
                    blurRadius: 16.r,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Obx(() {
                final progress = controller.slideProgress.value;
                final thumbLeft = padding + (maxDrag * progress);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Green fill trail
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: (thumbLeft + thumbSize + padding).clamp(
                        0.0,
                        trackWidth,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(28.r),
                        ),
                      ),
                    ),

                    // Centered Prompt Text
                    Opacity(
                      opacity: (1.0 - progress * 1.4).clamp(0.0, 1.0),
                      child: Padding(
                        padding: EdgeInsets.only(left: 36.w, right: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.primaryButton.copyWith(
                                  fontSize: 14.5.sp,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Icon(
                              Iconsax.arrow_right_3,
                              size: 16.sp,
                              color: AppColors.champagneGold,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Draggable Gold Thumb
                    Positioned(
                      left: thumbLeft,
                      child: Container(
                        width: thumbSize,
                        height: thumbSize,
                        decoration: BoxDecoration(
                          color: AppColors.champagneGold,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 8.r,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.double_arrow_rounded,
                            size: 22.sp,
                            color: AppColors.forestCharcoal,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          );
        },
      );
    });
  }
}
