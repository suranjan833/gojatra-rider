import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/app_config.dart';
import '../config/app_typography.dart';
import '../config/appcolor.dart';

/// Shared media helper for Camera / Gallery permission checks (Android 11-15+),
/// cropping via UCrop, and pre-upload preview confirmation.
class MediaPickerService {
  MediaPickerService._();
  static final MediaPickerService instance = MediaPickerService._();

  final ImagePicker _picker = ImagePicker();

  /// Checks & requests runtime camera permission; gallery uses Android Photo
  /// Picker / GET_CONTENT which requires no storage/READ_MEDIA_IMAGES permission
  /// (Google Play Store Photo & Video Policy compliant).
  Future<bool> ensurePermission(ImageSource source) async {
    if (source == ImageSource.gallery) {
      return true;
    }
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return true;
    }

    try {
      final status = await Permission.camera.status;
      if (status.isGranted) return true;

      final result = await Permission.camera.request();
      if (result.isGranted) return true;

      if (result.isPermanentlyDenied) {
        _showSettingsDialog(
          title: 'Camera Permission Required'.tr,
          message:
              'Please enable Camera permission in App Settings to take a photo.'
                  .tr,
        );
      } else {
        AppConfig.showWarning(
          title: 'Permission Denied'.tr,
          message: 'Camera access is needed to capture your photo.'.tr,
        );
      }
      return false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return true;
    }
  }

  void _showSettingsDialog({required String title, required String message}) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        title: Text(
          title,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 16.sp,
            color: AppColors.nearBlack,
          ),
        ),
        content: Text(
          message,
          style: AppTypography.cardDetails.copyWith(
            fontSize: 13.sp,
            color: AppColors.softSlate,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel'.tr,
              style: TextStyle(color: AppColors.softSlate),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForestGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: Text('Open Settings'.tr),
          ),
        ],
      ),
    );
  }

  /// Opens the native UCrop screen so the user can crop/rotate the image.
  Future<String?> cropImage(
    String sourcePath, {
    String title = 'Crop Document',
  }) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: sourcePath,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: AppColors.deepForestGreen,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.deepForestGreen,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            aspectRatioPresets: const [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
              CropAspectRatioPreset.square,
            ],
          ),
          IOSUiSettings(
            title: title,
            aspectRatioLockEnabled: false,
          ),
        ],
      );
      return cropped?.path;
    } on MissingPluginException {
      return sourcePath;
    } catch (_) {
      return sourcePath;
    }
  }

  /// Shows a zoomable preview dialog with Crop, Retake, and Confirm actions.
  Future<String?> showPreviewDialog({
    required String initialPath,
    required String title,
    required ImageSource source,
    bool enableCrop = true,
  }) async {
    String currentPath = initialPath;

    while (true) {
      final action = await Get.dialog<String>(
        Dialog(
          backgroundColor: AppColors.softWhite,
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headingLarge.copyWith(
                          fontSize: 15.5.sp,
                          color: AppColors.nearBlack,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Get.back(result: 'cancel'),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    width: double.infinity,
                    height: 300.h,
                    color: AppColors.nearBlack,
                    child: InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Image.file(
                        File(currentPath),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Center(
                  child: Text(
                    'Pinch to zoom • Check clarity before uploading'.tr,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    if (enableCrop)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Get.back(result: 'crop'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.deepForestGreen,
                            side: BorderSide(color: AppColors.deepForestGreen),
                            padding: EdgeInsets.symmetric(vertical: 11.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          icon: Icon(Iconsax.crop, size: 16.sp),
                          label: Text(
                            'Crop'.tr,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (enableCrop) SizedBox(width: 8.w),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Get.back(result: 'retake'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.nearBlack,
                          side: BorderSide(color: AppColors.warmBeige),
                          padding: EdgeInsets.symmetric(vertical: 11.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        icon: Icon(Iconsax.refresh, size: 16.sp),
                        label: Text(
                          source == ImageSource.camera
                              ? 'Retake'.tr
                              : 'Re-pick'.tr,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Get.back(result: 'confirm'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForestGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 11.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        icon: Icon(Icons.check_rounded, size: 17.sp),
                        label: Text(
                          'Use Photo'.tr,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );

      if (action == 'confirm') {
        return currentPath;
      }
      if (action == 'crop') {
        final cropped = await cropImage(currentPath, title: title);
        if (cropped != null && cropped.isNotEmpty) {
          currentPath = cropped;
        }
        continue;
      }
      if (action == 'retake') {
        return '__RETAKE__';
      }
      return null;
    }
  }

  /// Full flow: Permission check -> Pick image -> Crop -> Preview & Confirm.
  Future<String?> pickCropAndPreview({
    required ImageSource source,
    String title = 'Document',
    bool enableCrop = true,
    bool showPreview = true,
    Future<String?> Function(ImageSource)? override,
  }) async {
    if (override != null) {
      return override(source);
    }

    final permitted = await ensurePermission(source);
    if (!permitted) return null;

    while (true) {
      String? pickedPath;
      try {
        final XFile? picked = await _picker.pickImage(
          source: source,
          imageQuality: 85,
        );
        pickedPath = picked?.path;
      } on MissingPluginException {
        return 'simulated_capture.jpg';
      } on PlatformException catch (e) {
        AppConfig.showError(
          title: 'Media Access Error'.tr,
          message: e.message ?? 'Unable to open camera or gallery.'.tr,
        );
        return null;
      } catch (_) {
        AppConfig.showError(
          title: 'Image Picker Error'.tr,
          message: 'Could not pick image. Please try again.'.tr,
        );
        return null;
      }

      if (pickedPath == null || pickedPath.isEmpty) {
        return null;
      }

      String workingPath = pickedPath;
      if (enableCrop) {
        final cropped = await cropImage(workingPath, title: title);
        if (cropped == null || cropped.isEmpty) {
          return null;
        }
        workingPath = cropped;
      }

      if (!showPreview) {
        return workingPath;
      }

      final previewResult = await showPreviewDialog(
        initialPath: workingPath,
        title: title,
        source: source,
        enableCrop: enableCrop,
      );

      if (previewResult == '__RETAKE__') {
        continue;
      }
      return previewResult;
    }
  }
}
