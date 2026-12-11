import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/data/config/appcolor.dart';
import '../../../data/config/app_typography.dart';
import '../../../widgets/kyc_image_viewer.dart';
import '../controllers/kyc_submission_controller.dart';
import 'widgets/other_kyc_images_widget.dart';
import 'widgets/selfie_capture_card_widget.dart';

class KycSubmissionView extends GetView<KycSubmissionController> {
  const KycSubmissionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'KYC & Selfie Verification'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final reason = controller.rejectionReason.value;
                      if (reason.isEmpty) return const SizedBox.shrink();
                      return Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: 14.h),
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: AppColors.error, width: 1.w),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Iconsax.warning_2, size: 18.sp, color: AppColors.error),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Application Rejected — Action Needed'.tr,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    reason,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: AppColors.nearBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    Text(
                      'Submit your selfie & all 4 required documents to activate your Captain account.'.tr,
                      style: AppTypography.supportingCopy.copyWith(
                        fontSize: 13.5.sp,
                        color: AppColors.softSlate,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // 1. Live Selfie Card (Required)
                    const SelfieCaptureCardWidget(),
                    SizedBox(height: 20.h),

                    // 2. Required Documents
                    Text(
                      'Required KYC Documents'.tr,
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 15.5.sp,
                        color: AppColors.nearBlack,
                      ),
                    ),
                    SizedBox(height: 10.h),

                    ...controller.requiredDocs.map((doc) {
                      return Obx(() {
                        final uploaded = doc.isUploaded.value;
                        final rejected = doc.isRejected.value;
                        final isUploading =
                            controller.uploadingDocId.value == doc.id;
                        final needsBothSides =
                            doc.id == 'dl' || doc.id == 'rc';

                        void open() {
                          if (isUploading) return;
                          if (needsBothSides) {
                            controller.openDocumentUpload(doc.id);
                          } else {
                            controller.uploadDocument(doc.id);
                          }
                        }

                        return GestureDetector(
                          onTap: needsBothSides ? open : null,
                          child: Container(
                            width: double.infinity,
                            margin: EdgeInsets.only(bottom: 10.h),
                            padding: EdgeInsets.all(14.r),
                            decoration: BoxDecoration(
                              color: AppColors.softWhite,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: rejected
                                    ? AppColors.error
                                    : uploaded
                                        ? AppColors.freshGreen
                                        : AppColors.warmBeige,
                                width: 1.w,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40.r,
                                      height: 40.r,
                                      decoration: BoxDecoration(
                                        color: rejected
                                            ? const Color(0xFFFEE2E2)
                                            : uploaded
                                                ? AppColors.primaryLight
                                                : AppColors.surfaceWarm,
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                      child: Icon(
                                        rejected
                                            ? Iconsax.close_circle
                                            : uploaded
                                                ? Iconsax.tick_circle
                                                : Iconsax.document_upload,
                                        size: 20.sp,
                                        color: rejected
                                            ? AppColors.error
                                            : uploaded
                                                ? AppColors.freshGreen
                                                : AppColors.deepForestGreen,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${doc.title} *',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.nearBlack,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            rejected &&
                                                    doc.rejectionReason.value
                                                        .isNotEmpty
                                                ? 'Rejected: @reason'
                                                    .trParams({
                                                    'reason': doc
                                                        .rejectionReason.value,
                                                  })
                                                : needsBothSides
                                                    ? 'Front & back required • Tap to upload'.tr
                                                    : doc.subtitle,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              color: rejected
                                                  ? AppColors.error
                                                  : AppColors.softSlate,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    InkWell(
                                      onTap: open,
                                      borderRadius: BorderRadius.circular(10.r),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 7.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: rejected
                                              ? AppColors.error
                                              : uploaded
                                                  ? AppColors.primaryLight
                                                  : AppColors.deepForestGreen,
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                        ),
                                        child: Text(
                                          isUploading
                                              ? '...'
                                              : rejected
                                                  ? 'Re-upload'.tr
                                                  : uploaded
                                                      ? needsBothSides
                                                          ? 'Update'.tr
                                                          : 'Uploaded'.tr
                                                      : 'Upload'.tr,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: (rejected || !uploaded)
                                                ? Colors.white
                                                : AppColors.deepForestGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (needsBothSides && doc.hasBothSides) ...[
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildSideThumb(
                                          doc: doc,
                                          side: 'front',
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: _buildSideThumb(
                                          doc: doc,
                                          side: 'back',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      });
                    }),

                    // 3. Others Section (Optional)
                    const OtherKycImagesWidget(),
                  ],
                ),
              ),
            ),

            // Bottom Submit Button
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.softWhite,
                border: Border(top: BorderSide(color: AppColors.warmBeige, width: 1.w)),
              ),
              child: Obx(() {
                final ready = controller.canSubmitKyc;
                return InkWell(
                  onTap: controller.isSubmitting.value ? null : controller.submitKycAndContinue,
                  borderRadius: BorderRadius.circular(18.r),
                  child: Container(
                    width: double.infinity,
                    height: 54.h,
                    decoration: BoxDecoration(
                      gradient: ready ? AppColors.primaryGradient : null,
                      color: ready ? null : AppColors.stone,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Center(
                      child: controller.isSubmitting.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              'Submit KYC & Continue'.tr,
                              style: AppTypography.primaryButton.copyWith(
                                fontSize: 15.5.sp,
                                color: ready ? Colors.white : AppColors.softSlate,
                              ),
                            ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSideThumb({
    required KycDocRequirement doc,
    required String side,
  }) {
    final path = side == 'front' ? doc.frontPath.value : doc.backPath.value;
    final isFile =
        path.isNotEmpty && !path.startsWith('http') && File(path).existsSync();

    return InkWell(
      onTap: () => KycImageViewer.show(
        imagePath: path,
        title: '${doc.title} — ${side == 'front' ? 'Front'.tr : 'Back'.tr}',
      ),
      borderRadius: BorderRadius.circular(10.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: isFile
                ? Image.file(
                    File(path),
                    width: double.infinity,
                    height: 74.h,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    path,
                    width: double.infinity,
                    height: 74.h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 74.h,
                      color: AppColors.surfaceWarm,
                      child: Center(
                        child: Icon(
                          Iconsax.image,
                          size: 20.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ),
                  ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(
                Iconsax.eye,
                size: 11.sp,
                color: AppColors.deepForestGreen,
              ),
              SizedBox(width: 3.w),
              Text(
                side == 'front' ? 'Front'.tr : 'Back'.tr,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForestGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
