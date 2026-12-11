import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/kyc_document_upload_controller.dart';
import 'widgets/document_side_card_widget.dart';

class KycDocumentUploadView extends GetView<KycDocumentUploadController> {
  const KycDocumentUploadView({super.key});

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
          'Upload @title'.trParams({'title': controller.docTitle}),
          style: AppTypography.headingLarge.copyWith(
            fontSize: 17.sp,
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
                    _buildHeaderCard(),
                    SizedBox(height: 16.h),

                    DocumentSideCardWidget(
                      side: 'front',
                      label: 'Front Side'.tr,
                      hint: 'Photo page with your details & validity'.tr,
                    ),
                    DocumentSideCardWidget(
                      side: 'back',
                      label: 'Back Side'.tr,
                      hint: 'Address / vehicle details page'.tr,
                    ),
                    SizedBox(height: 4.h),

                    _buildGuidelines(),
                  ],
                ),
              ),
            ),
            _buildSubmitBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: AppColors.champagneGold.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Iconsax.document_text,
                size: 22.sp,
                color: AppColors.champagneGold,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.docTitle.tr,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  controller.docSubtitle.isEmpty
                      ? 'Upload clear photos of both sides of the document.'.tr
                      : controller.docSubtitle,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColors.stone,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.champagneGold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Front & Back both required'.tr,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.champagneGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelines() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Iconsax.info_circle,
                size: 15.sp,
                color: AppColors.deepForestGreen,
              ),
              SizedBox(width: 6.w),
              Text(
                'Photo guidelines'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          _bullet('All four corners visible, no glare, no blur.'.tr),
          _bullet('Original document only — no photocopies or screenshots.'.tr),
          _bullet('Ensure the expiry date is clearly readable.'.tr),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 3.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 5.h),
            child: Container(
              width: 4.r,
              height: 4.r,
              decoration: const BoxDecoration(
                color: AppColors.deepForestGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10.5.sp,
                color: AppColors.softSlate,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBar() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          top: BorderSide(color: AppColors.warmBeige, width: 1.w),
        ),
      ),
      child: Obx(() {
        final busy = controller.isSubmitting.value;
        final ready = controller.canSubmit;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!controller.hasFront || !controller.hasBack) ...[
              Text(
                'Add both front and back images to continue'.tr,
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.softSlate,
                ),
              ),
              SizedBox(height: 8.h),
            ],
            InkWell(
              onTap: ready && !busy ? controller.submitBothSides : null,
              borderRadius: BorderRadius.circular(18.r),
              child: Container(
                width: double.infinity,
                height: 52.h,
                decoration: BoxDecoration(
                  gradient: ready ? AppColors.primaryGradient : null,
                  color: ready ? null : AppColors.stone,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Center(
                  child: busy
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Iconsax.document_upload,
                              size: 18.sp,
                              color: ready
                                  ? Colors.white
                                  : AppColors.softSlate,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Upload Front & Back'.tr,
                              style: AppTypography.primaryButton.copyWith(
                                fontSize: 14.5.sp,
                                color: ready
                                    ? Colors.white
                                    : AppColors.softSlate,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
