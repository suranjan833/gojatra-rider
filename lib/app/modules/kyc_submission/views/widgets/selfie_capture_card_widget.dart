import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../../../data/services/rider_api_service.dart';
import '../../controllers/kyc_submission_controller.dart';

class SelfieCaptureCardWidget extends GetView<KycSubmissionController> {
  const SelfieCaptureCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final captured = controller.isSelfieCaptured.value;
      final selfiePath = controller.selfiePath.value;
      final hasPreview = selfiePath.isNotEmpty;
      final isLocalFile = hasPreview &&
          !selfiePath.startsWith('http') &&
          File(selfiePath).existsSync();

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: captured ? AppColors.primaryLight : AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: captured
                ? AppColors.deepForestGreen
                : AppColors.champagneGold,
            width: 1.5.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56.r,
                  height: 56.r,
                  decoration: BoxDecoration(
                    color: captured
                        ? AppColors.deepForestGreen
                        : AppColors.surfaceWarm,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      captured ? Iconsax.verify : Iconsax.camera,
                      size: 26.sp,
                      color: captured ? Colors.white : AppColors.deepForestGreen,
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
                          Flexible(
                            child: Text(
                              'Live Captain Selfie'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingLarge.copyWith(
                                fontSize: 15.5.sp,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: captured
                                  ? AppColors.freshGreen.withValues(alpha: 0.15)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              captured ? 'Captured'.tr : 'Required'.tr,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w800,
                                color: captured
                                    ? AppColors.deepForestGreen
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        captured
                            ? 'Face matched & ready for KYC submission.'.tr
                            : 'Remove helmet/sunglasses and take a clear selfie in good lighting.'.tr,
                        style: AppTypography.cardDetails.copyWith(
                          fontSize: 11.5.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (captured && hasPreview) ...[
              SizedBox(height: 12.h),
              GestureDetector(
                onTap: controller.previewSelfie,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: isLocalFile
                          ? Image.file(
                              File(selfiePath),
                              width: double.infinity,
                              height: 150.h,
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              RiderApiService.instance
                                  .resolveMediaUrl(selfiePath),
                              width: double.infinity,
                              height: 150.h,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                height: 150.h,
                                color: AppColors.surfaceWarm,
                                child: Center(
                                  child: Icon(
                                    Iconsax.image,
                                    size: 30.sp,
                                    color: AppColors.softSlate,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Iconsax.eye, size: 12.sp, color: Colors.white),
                            SizedBox(width: 4.w),
                            Text(
                              'Tap to preview'.tr,
                              style: TextStyle(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 14.h),
            InkWell(
              onTap: captured
                  ? controller.retakeSelfie
                  : controller.captureSelfie,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                width: double.infinity,
                height: 44.h,
                decoration: BoxDecoration(
                  color: captured ? AppColors.softWhite : AppColors.deepForestGreen,
                  borderRadius: BorderRadius.circular(14.r),
                  border: captured
                      ? Border.all(color: AppColors.deepForestGreen, width: 1.w)
                      : null,
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        captured ? Iconsax.refresh : Iconsax.camera,
                        size: 16.sp,
                        color: captured ? AppColors.deepForestGreen : Colors.white,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        captured ? 'Retake Selfie'.tr : 'Take Live Selfie'.tr,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color:
                              captured ? AppColors.deepForestGreen : Colors.white,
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
    });
  }
}
