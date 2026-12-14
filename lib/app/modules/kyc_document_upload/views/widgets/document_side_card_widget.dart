import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/appcolor.dart';
import '../../../../data/services/rider_api_service.dart';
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
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: hasImage
                ? AppColors.deepForestGreen.withValues(alpha: 0.45)
                : AppColors.warmBeige,
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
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
            SizedBox(height: 10.h),
            if (hasImage)
              _buildPreview(path, isFile)
            else
              _buildEmptyState(),
            SizedBox(height: 10.h),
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
                SizedBox(width: 8.w),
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
                if (hasImage) ...[
                  SizedBox(width: 8.w),
                  InkWell(
                    onTap: () => controller.removeSide(side),
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Iconsax.trash,
                        size: 16.sp,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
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
            borderRadius: BorderRadius.circular(12.r),
            child: isFile
                ? Image.file(
                    File(path),
                    width: double.infinity,
                    height: 108.h,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    RiderApiService.instance.resolveMediaUrl(path),
                    width: double.infinity,
                    height: 108.h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildPreviewPlaceholder(),
                  ),
          ),
          Positioned(
            bottom: 8.h,
            right: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.eye, size: 11.sp, color: Colors.white),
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
      height: 76.h,
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.warmBeige,
          width: 1.w,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.image,
            size: 22.sp,
            color: AppColors.deepForestGreen.withValues(alpha: 0.5),
          ),
          SizedBox(width: 8.w),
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
      height: 108.h,
      color: AppColors.surfaceWarm,
      child: Center(
        child: Icon(Iconsax.image, size: 28.sp, color: AppColors.softSlate),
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
        padding: EdgeInsets.symmetric(vertical: 8.h),
        side: BorderSide(
          color: AppColors.deepForestGreen.withValues(alpha: 0.45),
          width: 1.w,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 15.sp, color: AppColors.deepForestGreen),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForestGreen,
        ),
      ),
    );
  }
}
