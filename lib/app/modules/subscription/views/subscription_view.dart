import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/subscription_controller.dart';
import 'widgets/slide_to_pay_widget.dart';
import '../models/subscription_models.dart';

class SubscriptionView extends GetView<SubscriptionController> {
  const SubscriptionView({super.key});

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
          'Captain Pass & Plans'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.plans.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.deepForestGreen,
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadSubscriptionData,
                  color: AppColors.deepForestGreen,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroStatusCard(),
                        if (controller.queuedSubscriptions.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          _buildQueuedSection(),
                        ],
                        SizedBox(height: 18.h),
                        _buildBenefitsStrip(),
                        SizedBox(height: 18.h),
                        _buildPlansSection(),
                        if (controller.history.isNotEmpty) ...[
                          SizedBox(height: 20.h),
                          _buildHistorySection(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              _buildCheckoutBar(),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeroStatusCard() {
    final active = controller.activeSubscription.value;
    final hasActive = active != null && active.isActive;
    final isTrial = controller.isFreeTrialActive.value && !hasActive;
    final unlocked = hasActive || isTrial;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: unlocked
            ? AppColors.forestCharcoalGradient
            : const LinearGradient(
                colors: [Color(0xFF282D2A), Color(0xFF171A18)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: AppColors.champagneGold.withValues(alpha: unlocked ? 0.65 : 0.25),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.22),
            blurRadius: 18.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: AppColors.champagneGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Icon(
                    isTrial
                        ? Iconsax.star_1
                        : (hasActive ? Iconsax.crown_1 : Iconsax.lock_1),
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
                      isTrial
                          ? 'FREE TRIAL ONGOING'.tr
                          : (hasActive
                              ? 'ACTIVE CAPTAIN PASS'.tr
                              : 'DUTY & BOOKINGS LOCKED'.tr),
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.champagneGold,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      isTrial
                          ? 'Free Trial Period Active'.tr
                          : (hasActive
                              ? '${active.vehicleName} • ${active.planCode}'
                              : (controller.history.isNotEmpty
                                  ? 'Your Subscription Expired'.tr
                                  : 'No Active Subscription'.tr)),
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: unlocked
                      ? AppColors.freshGreen.withValues(alpha: 0.25)
                      : AppColors.error.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  isTrial ? 'TRIAL'.tr : (hasActive ? 'ACTIVE'.tr : 'INACTIVE'.tr),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: unlocked
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFFFCA5A5),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (isTrial) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.champagneGold.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Duty Access Unlocked (Free)'.tr,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (controller.trialEndDate.value.isNotEmpty)
                        Text(
                          'Ends: ${controller.trialEndDate.value}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.champagneGold,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Any pass you buy now stays queued and will auto-activate right after your Free Trial ends. You can pre-buy up to ${controller.maxQueuedPasses.value} extra passes.'
                        .tr,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: const Color(0xFFE5ECE8),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (controller.queuedSubscriptions.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.champagneGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.clock, size: 14.sp, color: AppColors.champagneGold),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        '@count queued pass(es) will start automatically after trial ends.'
                            .trParams({
                          'count': '${controller.queuedSubscriptions.length}',
                        }),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else if (hasActive) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: active.progressFraction,
                minHeight: 6.h,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.champagneGold,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '@time remaining'
                      .trParams({'time': controller.formattedTotalRemaining}),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Flexible(
                  child: Text(
                    'Expires: ${controller.overallExpiresAt.value.isNotEmpty ? controller.overallExpiresAt.value : active.expiresAt}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColors.stone,
                    ),
                  ),
                ),
              ],
            ),
            if (controller.queuedSubscriptions.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.champagneGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.clock, size: 14.sp, color: AppColors.champagneGold),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        '+@count queued pass(es) will auto-start when current ends.'
                            .trParams({'count': '${controller.queuedSubscriptions.length}'}),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (controller.expiringSoon.value) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.warning_2, size: 14.sp, color: const Color(0xFFFCD34D)),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        'Less than 2 hours left! Renew now to queue next pass.'
                            .tr,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFDE68A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            Text(
              'Subscribe to a Captain pass below to unlock Duty ON and start receiving unlimited ride bookings.'
                  .tr,
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFFD1D8D4),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQueuedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Queued Passes (Add-on)'.tr,
              style: AppTypography.headingLarge.copyWith(
                fontSize: 14.5.sp,
                color: AppColors.nearBlack,
              ),
            ),
            Text(
              '${controller.queuedSubscriptions.length} / ${controller.maxQueuedPasses.value} Max',
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: controller.canQueueMore.value
                    ? AppColors.deepForestGreen
                    : const Color(0xFFB45309),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ...controller.queuedSubscriptions.map((item) {
          return Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F8F5),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: AppColors.deepForestGreen.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.timer_1,
                  size: 18.sp,
                  color: AppColors.deepForestGreen,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.planCode} • ₹${item.amountPaid.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        'Starts: ${item.startsAt}\nEnds: ${item.expiresAt}',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.champagneGold.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'QUEUED'.tr,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF785A17),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBenefitsStrip() {
    final items = [
      (Iconsax.flash_1, 'Instant Duty ON'.tr),
      (Iconsax.routing, 'Unlimited Rides'.tr),
      (Iconsax.wallet_check, '0% Commission'.tr),
    ];

    return Row(
      children: items.map((entry) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.warmBeige, width: 1.w),
            ),
            child: Column(
              children: [
                Icon(
                  entry.$1,
                  size: 18.sp,
                  color: AppColors.deepForestGreen,
                ),
                SizedBox(height: 5.h),
                Text(
                  entry.$2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPlansSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Available Captain Plans'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 15.5.sp,
                  color: AppColors.nearBlack,
                ),
              ),
            ),
            if (controller.vehicleType.value.isNotEmpty) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  controller.vehicleType.value.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 10.h),
        if (controller.plans.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Column(
              children: [
                Icon(Iconsax.ticket_expired,
                    size: 32.sp, color: AppColors.softSlate),
                SizedBox(height: 8.h),
                Text(
                  'No active plans available for your vehicle right now.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.softSlate,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          ...controller.plans.map((plan) => _buildPlanCard(plan)),
      ],
    );
  }

  Widget _buildPlanCard(SubscriptionPlanItem plan) {
    final isSelected = controller.selectedPlan?.id == plan.id;

    return GestureDetector(
      onTap: () => controller.selectPlan(plan.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(15.r),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F8F5) : AppColors.softWhite,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? AppColors.deepForestGreen
                : AppColors.warmBeige,
            width: isSelected ? 1.8.w : 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.07 : 0.03),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.deepForestGreen
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.softSlate,
                  width: 1.6.w,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded, size: 14.sp, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          plan.durationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 7.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: AppColors.champagneGold.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          plan.vehicleName,
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF785A17),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    '${plan.rateLabel} • Code: ${plan.planCode}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.softSlate,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Starts immediately on recharge (or queues after active pass)'.tr,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColors.deepForestGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${plan.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                Text(
                  'incl. taxes'.tr,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Past Passes'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 14.5.sp,
            color: AppColors.nearBlack,
          ),
        ),
        SizedBox(height: 8.h),
        ...controller.history.take(5).map((item) {
          final isExpired = item.status == 'expired';
          return Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Row(
              children: [
                Icon(
                  isExpired ? Iconsax.clock : Iconsax.close_circle,
                  size: 18.sp,
                  color: AppColors.softSlate,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.planCode} • ₹${item.amountPaid.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        '${item.startsAt} → ${item.expiresAt}',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.softSlate,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCheckoutBar() {
    return Obx(() {
      final limitReached = !controller.canQueueMore.value ||
          controller.queuedSubscriptions.length >=
              controller.maxQueuedPasses.value;
      final selected = controller.selectedPlan;
      final walletBal = controller.walletBalance.value;
      final canUseWallet =
          selected != null && walletBal >= selected.amount && !limitReached;

      return Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          border: Border(top: BorderSide(color: AppColors.warmBeige, width: 1.w)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16.r,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (limitReached)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.info_circle,
                      size: 18.sp,
                      color: const Color(0xFFB45309),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Maximum ${controller.maxQueuedPasses.value} extra queued passes reached. Buy more after one activates.'
                            .tr,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              if (canUseWallet) ...[
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: OutlinedButton.icon(
                    onPressed: controller.isProcessingPayment.value
                        ? null
                        : controller.payWithWallet,
                    icon: Icon(
                      Iconsax.wallet_2,
                      size: 17.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    label: Text(
                      'Pay ₹${selected.amount.toStringAsFixed(0)} via Captain Wallet (Bal: ₹${walletBal.toStringAsFixed(0)})'
                          .tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.deepForestGreen,
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
              const SlideToPayWidget(),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.shield_tick,
                      size: 13.sp, color: AppColors.deepForestGreen),
                  SizedBox(width: 5.w),
                  Flexible(
                    child: Text(
                      'UPI • Cards • NetBanking • Captain Wallet'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppColors.softSlate,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}
