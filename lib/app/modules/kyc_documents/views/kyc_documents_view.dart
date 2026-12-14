import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../../../data/models/document_compliance_model.dart';
import '../controllers/kyc_documents_controller.dart';
import 'widgets/document_item_card_widget.dart';
import 'widgets/learning_module_card_widget.dart';

class KycDocumentsView extends GetView<KycDocumentsController> {
  const KycDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Documents & Compliance'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compliance Status Summary Card
              Obx(() {
                final kyc = controller.kycStatus.value;
                final actionCount = controller.documentsList
                    .where((d) => d.status == DocumentStatus.actionRequired)
                    .length;
                final pendingCount = controller.documentsList
                    .where((d) => d.status == DocumentStatus.underReview)
                    .length;

                final statusTitle = kyc == 'approved'
                    ? 'Duty Eligible Status: Active'.tr
                    : kyc == 'rejected'
                        ? 'Action Required: Re-upload Documents'.tr
                        : 'KYC Status: Under Review'.tr;

                final statusSubtitle = actionCount > 0
                    ? '@count document(s) need attention. Add or re-upload to proceed.'
                        .trParams({'count': '$actionCount'})
                    : pendingCount > 0
                        ? '@count document(s) pending admin verification.'
                            .trParams({'count': '$pendingCount'})
                        : 'All required documents are verified and up to date.'.tr;

                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    gradient: AppColors.forestCharcoalGradient,
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42.r,
                        height: 42.r,
                        decoration: BoxDecoration(
                          color: AppColors.champagneGold.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Iconsax.shield_security,
                            color: AppColors.champagneGold,
                            size: 22.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              statusTitle,
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              statusSubtitle,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppColors.stone,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 20.h),

              // Required Documents List
              Text(
                'Required Documents (4)'.tr,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 15.sp,
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(height: 10.h),
              Obx(
                () => Column(
                  children: [
                    ...controller.documentsList
                        .map((doc) => DocumentItemCardWidget(document: doc)),
                    if (controller.needsResubmission &&
                        controller.allRequiredUploaded)
                      Padding(
                        padding: EdgeInsets.only(top: 6.h, bottom: 10.h),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: controller.isUploading.value
                                ? null
                                : controller.submitForReview,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForestGreen,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            child: Text(
                              'Submit Documents for Review'.tr,
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 18.h),

              // Operational Training Modules
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Operational Learning Modules'.tr,
                    style: AppTypography.headingLarge.copyWith(
                      fontSize: 15.sp,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  Text(
                    '3 of 4 Passed'.tr,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.deepForestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Obx(
                () => Column(
                  children: controller.learningModulesList
                      .map((module) => LearningModuleCardWidget(module: module))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
