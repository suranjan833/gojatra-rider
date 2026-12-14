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
                padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(),
                    SizedBox(height: 12.h),

                    DocumentSideCardWidget(
                      side: 'front',
                      label: 'Front Side'.tr,
                      hint: 'Photo page with details & validity'.tr,
                    ),
                    DocumentSideCardWidget(
                      side: 'back',
                      label: 'Back Side'.tr,
                      hint: 'Address / vehicle details page'.tr,
                    ),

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
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.16),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: AppColors.champagneGold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Center(
              child: Icon(
                Iconsax.document_text,
                size: 19.sp,
                color: AppColors.champagneGold,
              ),
            ),
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.docTitle.tr,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  controller.docSubtitle.isEmpty
                      ? 'Upload clear photos of both sides.'.tr
                      : controller.docSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.stone,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Obx(() {
            final count =
                (controller.hasFront ? 1 : 0) + (controller.hasBack ? 1 : 0);
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: count == 2
                    ? AppColors.freshGreen.withValues(alpha: 0.22)
                    : AppColors.champagneGold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: count == 2
                      ? AppColors.freshGreen.withValues(alpha: 0.5)
                      : AppColors.champagneGold.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                '$count/2',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: count == 2 ? Colors.white : AppColors.champagneGold,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGuidelines() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Icon(
              Iconsax.shield_tick,
              size: 15.sp,
              color: AppColors.deepForestGreen,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Keep all 4 corners visible, no glare or blur. Original document only with readable expiry date.'
                  .tr,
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
