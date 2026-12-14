import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/onboarding_controller.dart';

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
                      _StatusHeroCard(
                        controller: controller,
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
      return _InfoCard(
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
            _MessageCard(
              title: 'Admin remarks'.tr,
              message: controller.rejectionReason.value,
              color: AppColors.errorRed,
            ),
          if (controller.missingItems.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _InfoCard(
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
      return _MessageCard(
        title: 'Suspended by admin'.tr,
        message: controller.blockReason.value.isNotEmpty
            ? controller.blockReason.value
            : 'Please contact GO JATRA support to resolve this.'.tr,
        color: AppColors.errorRed,
      );
    }

    if (controller.kycStatus.value == 'incomplete') {
      return _InfoCard(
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
          _MessageCard(
            title: 'Submission complete'.tr,
            message:
                '@percent% of your KYC is submitted. It is now locked for admin review.'
                    .trParams({
              'percent': '${controller.completionPercent.value}',
            }),
            color: accent,
          ),
        if (controller.completionPercent.value > 0) SizedBox(height: 12.h),
        _InfoCard(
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
          _PrimaryActionButton(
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

class _StatusHeroCard extends StatelessWidget {
  const _StatusHeroCard({required this.controller, required this.accent});

  final OnboardingController controller;
  final Color accent;

  IconData get _icon {
    switch (controller.kycStatus.value) {
      case 'approved':
        return Icons.verified_rounded;
      case 'rejected':
        return Icons.error_rounded;
      case 'blocked':
        return Icons.block_rounded;
      case 'incomplete':
        return Icons.assignment_late_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.r, 26.h, 20.r, 24.h),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20.r,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 76.r,
            height: 76.r,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.4)),
            ),
            child: Icon(_icon, size: 36.sp, color: accent),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              controller.statusChip,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w800,
                color: accent,
                letterSpacing: 1.0,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            controller.statusTitle,
            textAlign: TextAlign.center,
            style: AppTypography.destinationQuestion.copyWith(
              color: AppColors.softWhite,
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            controller.statusDescription,
            textAlign: TextAlign.center,
            style: AppTypography.supportingCopy.copyWith(
              fontSize: 13.5.sp,
              color: AppColors.stone,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.items,
    required this.accent,
  });

  final String title;
  final List<String> items;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 15.sp,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 12.h),
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16.sp,
                      color: accent,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.supportingCopy.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.softSlate,
                        height: 1.4,
                      ),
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
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.title,
    required this.message,
    required this.color,
  });

  final String title;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 13.5.sp,
              color: color,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            message,
            style: AppTypography.supportingCopy.copyWith(
              fontSize: 13.sp,
              color: AppColors.softSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: double.infinity,
        height: 54.h,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepForestGreen.withValues(alpha: 0.3),
              blurRadius: 16.r,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                  ),
                )
              else
                Icon(icon, size: 18.sp, color: AppColors.softWhite),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.primaryButton.copyWith(
                    fontSize: 15.5.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
