import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/appcolor.dart';
import '../../controllers/kyc_document_upload_controller.dart';

class DocumentSideCardWidget extends GetView<KycDocumentUploadController> {
  final String side;
  final String label;
  final String hint;

  const DocumentSideCardWidget({
    super.key,
    required this.side,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final path = side == 'front'
          ? controller.frontPath.value
          : controller.backPath.value;
      final hasImage = path.isNotEmpty;
      final isFile = hasImage &&
          !path.startsWith('http') &&
          File(path).existsSync();

      return Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: hasImage ? AppColors.deepForestGreen : AppColors.warmBeige,
            width: hasImage ? 1.4.w : 1.w,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30.r,
                  height: 30.r,
                  decoration: BoxDecoration(
                    color: hasImage
                        ? AppColors.primaryLight
                        : AppColors.surfaceWarm,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      hasImage ? Iconsax.tick_circle : Iconsax.document_upload,
                      size: 16.sp,
                      color: hasImage
                          ? AppColors.freshGreen
                          : AppColors.deepForestGreen,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$label *',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        hasImage ? 'Image selected'.tr : hint,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasImage)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      'Ready'.tr,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            if (hasImage)
              _buildPreview(path, isFile)
            else
              _buildEmptyState(),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildPickButton(
                    icon: Iconsax.camera,
                    label: hasImage ? 'Retake'.tr : 'Camera'.tr,
                    onTap: () => controller.pickSide(
                      side: side,
                      source: ImageSource.camera,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _buildPickButton(
                    icon: Iconsax.gallery,
                    label: hasImage ? 'Replace'.tr : 'Gallery'.tr,
                    onTap: () => controller.pickSide(
                      side: side,
                      source: ImageSource.gallery,
                    ),
                  ),
                ),
              ],
            ),
            if (hasImage) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => controller.previewSide(side),
                      icon: Icon(
                        Iconsax.eye,
                        size: 15.sp,
                        color: AppColors.deepForestGreen,
                      ),
                      label: Text(
                        'Preview'.tr,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForestGreen,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => controller.removeSide(side),
                      icon: Icon(
                        Iconsax.trash,
                        size: 15.sp,
                        color: AppColors.error,
                      ),
                      label: Text(
                        'Remove'.tr,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildPreview(String path, bool isFile) {
    return GestureDetector(
      onTap: () => controller.previewSide(side),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: isFile
                ? Image.file(
                    File(path),
                    width: double.infinity,
                    height: 160.h,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    path,
                    width: double.infinity,
                    height: 160.h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildPreviewPlaceholder(),
                  ),
          ),
          Positioned(
            top: 8.h,
            right: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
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
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      height: 120.h,
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.warmBeige,
          width: 1.w,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.image,
            size: 28.sp,
            color: AppColors.deepForestGreen.withValues(alpha: 0.5),
          ),
          SizedBox(height: 6.h),
          Text(
            'No @label image yet'.trParams({'label': label}),
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.softSlate,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPlaceholder() {
    return Container(
      width: double.infinity,
      height: 160.h,
      color: AppColors.surfaceWarm,
      child: Center(
        child: Icon(Iconsax.image, size: 32.sp, color: AppColors.softSlate),
      ),
    );
  }

  Widget _buildPickButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        side: BorderSide(color: AppColors.deepForestGreen, width: 1.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 16.sp, color: AppColors.deepForestGreen),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForestGreen,
        ),
      ),
    );
  }
}
