import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/onboarding_controller.dart';
import 'widgets/onboarding_status_cards_widget.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Obx(() {
          final status = controller.kycStatus.value;
          final accent = _statusColor(status);

          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 8.h),
                      OnboardingStatusHeroCardWidget(
                        accent: accent,
                      ),
                      SizedBox(height: 18.h),
                      _buildStatusDetails(accent),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
              _buildActionBar(accent),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'GO JATRA',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.logoWordmark.copyWith(
                color: AppColors.deepForestGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.isLoading.value ? null : controller.refreshStatus,
            tooltip: 'Refresh status'.tr,
            icon: controller.isLoading.value
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    Icons.refresh_rounded,
                    size: 22.sp,
                    color: AppColors.deepForestGreen,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDetails(Color accent) {
    if (controller.isApproved) {
      return OnboardingInfoCardWidget(
        title: 'What you can do now'.tr,
        items: [
          'Go online and start accepting ride requests.'.tr,
          'Keep your documents updated to stay verified.'.tr,
          'Complete daily quests to earn extra incentives.'.tr,
        ],
        accent: accent,
      );
    }

    if (controller.isRejected) {
      return Column(
        children: [
          if (controller.rejectionReason.value.isNotEmpty)
            OnboardingMessageCardWidget(
              title: 'Admin remarks'.tr,
              message: controller.rejectionReason.value,
              color: AppColors.errorRed,
            ),
          if (controller.missingItems.isNotEmpty) ...[
            SizedBox(height: 12.h),
            OnboardingInfoCardWidget(
              title: 'Documents to fix'.tr,
              items: controller.missingItems
                  .map((item) => 'Re-upload @title'
                      .trParams({'title': _docLabel(item)}))
                  .toList(),
              accent: accent,
            ),
          ],
        ],
      );
    }

    if (controller.isBlocked) {
      return OnboardingMessageCardWidget(
        title: 'Suspended by admin'.tr,
        message: controller.blockReason.value.isNotEmpty
            ? controller.blockReason.value
            : 'Please contact GO JATRA support to resolve this.'.tr,
        color: AppColors.errorRed,
      );
    }

    if (controller.kycStatus.value == 'incomplete') {
      return OnboardingInfoCardWidget(
        title: 'Finish these steps'.tr,
        items: controller.missingItems.isEmpty
            ? [
                'Upload your selfie and all required documents.'.tr,
                'Submit KYC for admin review.'.tr,
              ]
            : controller.missingItems
                .map((item) => 'Upload @title'
                    .trParams({'title': _docLabel(item)}))
                .toList(),
        accent: accent,
      );
    }

    return Column(
      children: [
        if (controller.completionPercent.value > 0)
          OnboardingMessageCardWidget(
            title: 'Submission complete'.tr,
            message:
                '@percent% of your KYC is submitted. It is now locked for admin review.'
                    .trParams({
              'percent': '${controller.completionPercent.value}',
            }),
            color: accent,
          ),
        if (controller.completionPercent.value > 0) SizedBox(height: 12.h),
        OnboardingInfoCardWidget(
          title: 'What happens next'.tr,
          items: [
            'Admin verifies your selfie, licence, RC and other documents.'.tr,
            'You will see the result here when verification is complete.'.tr,
            'Captain Dashboard unlocks automatically after approval.'.tr,
          ],
          accent: accent,
        ),
      ],
    );
  }

  Widget _buildActionBar(Color accent) {
    final approved = controller.isApproved;

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18.r,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!approved)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 15.sp,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      'Captain Dashboard stays locked until admin approval.'.tr,
                      style: AppTypography.legalCopy.copyWith(
                        fontSize: 11.5.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          OnboardingPrimaryActionButtonWidget(
            label: approved
                ? 'Go to Captain Dashboard'.tr
                : controller.isRejected ||
                        controller.kycStatus.value == 'incomplete'
                    ? 'Update & Resubmit KYC'.tr
                    : 'Check Status'.tr,
            icon: approved
                ? Icons.arrow_forward_rounded
                : controller.isRejected ||
                        controller.kycStatus.value == 'incomplete'
                    ? Icons.upload_file_rounded
                    : Icons.refresh_rounded,
            enabled: !controller.isLoading.value,
            loading: controller.isLoading.value,
            onTap: approved
                ? controller.goToDashboard
                : controller.isRejected ||
                        controller.kycStatus.value == 'incomplete'
                    ? controller.openKycSubmission
                    : controller.refreshStatus,
          ),
        ],
      ),
    );
  }

  static String _docLabel(String id) {
    switch (id) {
      case 'dl':
        return 'Driving Licence'.tr;
      case 'rc':
        return 'Vehicle RC'.tr;
      case 'id_proof':
        return 'Aadhaar / PAN'.tr;
      case 'insurance':
        return 'Vehicle Insurance'.tr;
      case 'selfie':
        return 'Selfie'.tr;
      default:
        return id.replaceAll('_', ' ');
    }
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.freshGreen;
      case 'rejected':
      case 'blocked':
        return AppColors.errorRed;
      case 'incomplete':
        return AppColors.accentOrange;
      default:
        return AppColors.champagneGold;
    }
  }
}
