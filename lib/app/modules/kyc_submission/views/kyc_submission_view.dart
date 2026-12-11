import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/data/config/appcolor.dart';
import '../../../data/config/app_typography.dart';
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
          'KYC & Selfie Verification',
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
                                    'Application Rejected — Action Needed',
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
                      'Submit your selfie & all 4 required documents to activate your Captain account.',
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
                      'Required KYC Documents',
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
                        final isUploading = controller.uploadingDocId.value == doc.id;
                        return Container(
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
                          child: Row(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                      rejected && doc.rejectionReason.value.isNotEmpty
                                          ? 'Rejected: ${doc.rejectionReason.value}'
                                          : doc.subtitle,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: rejected ? AppColors.error : AppColors.softSlate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              InkWell(
                                onTap: isUploading ? null : () => controller.uploadDocument(doc.id),
                                borderRadius: BorderRadius.circular(10.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                                  decoration: BoxDecoration(
                                    color: rejected
                                        ? AppColors.error
                                        : uploaded
                                            ? AppColors.primaryLight
                                            : AppColors.deepForestGreen,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    isUploading
                                        ? '...'
                                        : rejected
                                            ? 'Re-upload'
                                            : uploaded
                                                ? 'Uploaded'
                                                : 'Upload',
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
                              'Submit KYC & Continue',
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
}
