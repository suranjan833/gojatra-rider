import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/onboarding_controller.dart';

class OnboardingStatusHeroCardWidget extends GetView<OnboardingController> {
  const OnboardingStatusHeroCardWidget({
    super.key,
    required this.accent,
  });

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

class OnboardingInfoCardWidget extends GetView<OnboardingController> {
  const OnboardingInfoCardWidget({
    super.key,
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

class OnboardingMessageCardWidget extends GetView<OnboardingController> {
  const OnboardingMessageCardWidget({
    super.key,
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

class OnboardingPrimaryActionButtonWidget extends GetView<OnboardingController> {
  const OnboardingPrimaryActionButtonWidget({
    super.key,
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
