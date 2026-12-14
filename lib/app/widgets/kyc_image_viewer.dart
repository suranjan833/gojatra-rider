import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/config/app_typography.dart';
import '../data/config/appcolor.dart';
import '../data/services/rider_api_service.dart';

/// Full-screen, zoomable preview for a locally picked or server-hosted KYC image.
class KycImageViewer extends StatelessWidget {
  final String imagePath;
  final String? title;

  const KycImageViewer({
    super.key,
    required this.imagePath,
    this.title,
  });

  static Future<void> show({
    required String imagePath,
    String? title,
  }) {
    return Get.dialog(
      KycImageViewer(imagePath: imagePath, title: title),
      barrierColor: Colors.black.withValues(alpha: 0.94),
      useSafeArea: false,
    );
  }

  bool get _isRemoteUrl =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  bool get _hasLocalFile => !_isRemoteUrl && File(imagePath).existsSync();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 10.w, 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? 'Preview'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 15.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      width: 34.r,
                      height: 34.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 20.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(child: _buildImage()),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 14.h),
              child: Text(
                'Pinch to zoom • Tap close to return'.tr,
                style: TextStyle(fontSize: 11.sp, color: AppColors.stone),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_hasLocalFile) {
      return Image.file(File(imagePath), fit: BoxFit.contain);
    }
    final resolved = RiderApiService.instance.resolveMediaUrl(imagePath);
    if (resolved.isNotEmpty) {
      return Image.network(
        resolved,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Iconsax.image, size: 56.sp, color: AppColors.stone),
        SizedBox(height: 10.h),
        Text(
          'Preview not available'.tr,
          style: TextStyle(fontSize: 12.5.sp, color: AppColors.stone),
        ),
      ],
    );
  }
}
