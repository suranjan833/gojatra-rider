import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/kyc_submission_controller.dart';

class OtherKycImagesWidget extends GetView<KycSubmissionController> {
  const OtherKycImagesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 6.h, bottom: 16.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Others'.tr,
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 14.5.sp,
                        color: AppColors.nearBlack,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Add supporting images (Permit, Police Verification, etc.)'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.softSlate,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Obx(() {
                final count = controller.otherImages.length;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: count > 0 ? AppColors.primaryLight : AppColors.stone,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    count > 0 ? '$count added' : 'Optional'.tr,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: count > 0
                          ? AppColors.deepForestGreen
                          : AppColors.softSlate,
                    ),
                  ),
                );
              }),
            ],
          ),
          SizedBox(height: 12.h),

          // Grid of added images + Add Image tile
          Obx(() {
            final items = controller.otherImages;
            return Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                ...items.map((item) => _buildImageTile(item)),
                _buildAddImageTile(context),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildImageTile(OtherKycImageItem item) {
    return Container(
      width: 92.w,
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(13.r)),
                child: item.imagePath != null &&
                        File(item.imagePath!).existsSync()
                    ? Image.file(
                        File(item.imagePath!),
                        width: 92.w,
                        height: 76.h,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 92.w,
                        height: 76.h,
                        color: AppColors.primaryLight,
                        child: Center(
                          child: Icon(
                            Iconsax.image,
                            size: 26.sp,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ),
              ),
              Positioned(
                top: 4.h,
                right: 4.w,
                child: InkWell(
                  onTap: () => controller.removeOtherImage(item.id),
                  child: Container(
                    width: 22.r,
                    height: 22.r,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 5.h),
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.nearBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddImageTile(BuildContext context) {
    return InkWell(
      onTap: () => _showAddImageSheet(),
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 92.w,
        height: 102.h,
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: AppColors.deepForestGreen.withValues(alpha: 0.45),
            width: 1.2.w,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34.r,
              height: 34.r,
              decoration: const BoxDecoration(
                color: AppColors.deepForestGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.gallery_add,
                size: 18.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Add Image'.tr,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.deepForestGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddImageSheet() {
    final labelController = TextEditingController();
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Other Document Image'.tr,
                  style: AppTypography.headingLarge.copyWith(
                    fontSize: 16.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: labelController,
              decoration: InputDecoration(
                hintText: 'Document label (e.g. Commercial Permit)'.tr,
                hintStyle: TextStyle(fontSize: 12.5.sp, color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.stone,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      side: BorderSide(color: AppColors.deepForestGreen, width: 1.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () {
                      final label = labelController.text;
                      Get.back();
                      controller.pickOtherImage(
                        source: ImageSource.camera,
                        label: label,
                      );
                    },
                    icon: Icon(Iconsax.camera,
                        size: 18.sp, color: AppColors.deepForestGreen),
                    label: Text(
                      'Camera'.tr,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () {
                      final label = labelController.text;
                      Get.back();
                      controller.pickOtherImage(
                        source: ImageSource.gallery,
                        label: label,
                      );
                    },
                    icon: Icon(Iconsax.gallery, size: 18.sp, color: Colors.white),
                    label: Text(
                      'Gallery'.tr,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
