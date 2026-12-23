import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gojatrarider/app/data/config/app_typography.dart';
import 'package:gojatrarider/app/data/config/appcolor.dart';
import 'package:gojatrarider/app/data/models/document_compliance_model.dart';
import 'package:gojatrarider/app/data/services/rider_api_service.dart';
import '../../controllers/kyc_documents_controller.dart';

class DocumentItemCardWidget extends GetView<KycDocumentsController> {
  final DocumentComplianceItem document;

  const DocumentItemCardWidget({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    Color badgeBg;
    Color badgeText;
    IconData statusIcon;

    switch (document.status) {
      case DocumentStatus.verified:
        badgeBg = AppColors.primaryLight;
        badgeText = AppColors.deepForestGreen;
        statusIcon = Iconsax.verify;
        break;
      case DocumentStatus.underReview:
        badgeBg = const Color(0xFFDBEAFE);
        badgeText = const Color(0xFF1D4ED8);
        statusIcon = Iconsax.clock;
        break;
      case DocumentStatus.expiringSoon:
        badgeBg = const Color(0xFFFEF3C7);
        badgeText = const Color(0xFFB45309);
        statusIcon = Iconsax.warning_2;
        break;
      case DocumentStatus.actionRequired:
        badgeBg = const Color(0xFFFEE2E2);
        badgeText = AppColors.error;
        statusIcon = Iconsax.close_circle;
        break;
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: document.status == DocumentStatus.expiringSoon
              ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
              : AppColors.warmBeige,
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  document.title,
                  style: AppTypography.headingLarge.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12.sp, color: badgeText),
                    SizedBox(width: 4.w),
                    Text(
                      document.status.label,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                        color: badgeText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            document.description,
            style: AppTypography.cardDetails.copyWith(
              fontSize: 11.sp,
              color: AppColors.softSlate,
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Doc ID: @id'.trParams({'id': document.documentNumber}),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.nearBlack,
                ),
              ),
              if (document.expiryDate != null)
                Text(
                  'Expires in ${document.daysUntilExpiry} days',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                    color: document.daysUntilExpiry < 30 ? const Color(0xFFB45309) : AppColors.softSlate,
                  ),
                ),
            ],
          ),
          if (document.requiredActionNotice.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFFDE68A), width: 1.w),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.info_circle, size: 14.sp, color: const Color(0xFFB45309)),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      document.requiredActionNotice,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF92400E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 10.h),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(() {
              final isActionNeeded =
                  document.status == DocumentStatus.actionRequired ||
                  !document.isUploaded;
              final isBusy = controller.uploadingDocId.value == document.id;
              final accent =
                  isActionNeeded ? AppColors.error : AppColors.deepForestGreen;
              final buttonLabel = isBusy
                  ? 'Uploading...'.tr
                  : isActionNeeded
                      ? (document.isUploaded
                          ? 'Re-upload Document'.tr
                          : 'Add Document'.tr)
                      : 'View Document'.tr;

              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  side: BorderSide(color: accent, width: 1.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: isBusy
                    ? null
                    : () {
                        if (!isActionNeeded) {
                          _showDocumentPreviewDialog(document);
                        } else if (document.id == 'dl' || document.id == 'rc') {
                          controller.uploadDocument(document.id);
                        } else {
                          _showSourcePicker(document);
                        }
                      },
                icon: Icon(
                  isActionNeeded ? Iconsax.camera : Iconsax.eye,
                  size: 14.sp,
                  color: accent,
                ),
                label: Text(
                  buttonLabel,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _resolveDocUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanBase = RiderApiService.instance.baseUrl.replaceAll(
      RegExp(r'/+$'),
      '',
    );
    final cleanPath = trimmed.replaceAll(RegExp(r'^/+'), '');
    return '$cleanBase/$cleanPath';
  }

  void _showDocumentPreviewDialog(DocumentComplianceItem doc) {
    final urls = <MapEntry<String, String>>[];
    final front = _resolveDocUrl(doc.frontPath);
    final back = _resolveDocUrl(doc.backPath);
    final file = _resolveDocUrl(doc.filePath);
    if (front.isNotEmpty) urls.add(MapEntry('Front Side'.tr, front));
    if (back.isNotEmpty) urls.add(MapEntry('Back Side'.tr, back));
    if (file.isNotEmpty && file != front && file != back) {
      urls.add(MapEntry('Uploaded File'.tr, file));
    }

    Get.dialog(
      Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 326.w,
            constraints: BoxConstraints(maxHeight: 540.h),
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: AppColors.warmBeige, width: 1.2.w),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        doc.title,
                        style: AppTypography.headingLarge.copyWith(
                          fontSize: 16.sp,
                          color: AppColors.nearBlack,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.softSlate,
                        size: 20.sp,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.lock_1,
                        size: 14.sp,
                        color: AppColors.deepForestGreen,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          'View-only • Uploaded documents cannot be changed.'
                              .tr,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (doc.documentNumber.isNotEmpty &&
                    doc.documentNumber != '-') ...[
                  SizedBox(height: 10.h),
                  Text(
                    'Document ID: ${doc.documentNumber}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                ],
                SizedBox(height: 10.h),
                if (urls.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: Center(
                      child: Text(
                        'Document file is recorded on server (preview unavailable).'
                            .tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: urls.map((entry) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.softSlate,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Image.network(
                                    entry.value,
                                    width: double.infinity,
                                    height: 170.h,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      height: 120.h,
                                      width: double.infinity,
                                      color: AppColors.surfaceWarm,
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Iconsax.document_1,
                                        size: 32.sp,
                                        color: AppColors.softSlate,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSourcePicker(DocumentComplianceItem doc) {
    Get.bottomSheet(
      Material(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.title,
                  style: AppTypography.headingLarge.copyWith(
                    fontSize: 16.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 12.h),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Iconsax.camera, color: AppColors.deepForestGreen),
                  title: Text('Take Photo'.tr),
                  onTap: () {
                    Get.back();
                    controller.uploadDocument(doc.id, source: ImageSource.camera);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Iconsax.gallery, color: AppColors.deepForestGreen),
                  title: Text('Choose from Gallery'.tr),
                  onTap: () {
                    Get.back();
                    controller.uploadDocument(doc.id, source: ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
