import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/earnings_controller.dart';
import 'widgets/earnings_metric_cards_widget.dart';
import 'widgets/incentive_card_widget.dart';
import 'widgets/payout_sheet_widget.dart';

class EarningsView extends GetView<EarningsController> {
  const EarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Earnings & Payouts'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Iconsax.wallet_money,
              color: AppColors.deepForestGreen,
              size: 21.sp,
            ),
            tooltip: 'Withdraw'.tr,
            onPressed: controller.openWithdrawalPage,
          ),
          SizedBox(width: 6.w),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchEarnings,
          color: AppColors.deepForestGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 6.h,
              bottom: 96.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTimeframeSelector(),
                SizedBox(height: 12.h),

                const EarningsMetricCardsWidget(),
                SizedBox(height: 12.h),

                const PayoutSheetWidget(),
                SizedBox(height: 16.h),

                Obx(() {
                  final list = controller.incentivesList;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Active Incentives & Quests'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingLarge.copyWith(
                                fontSize: 14.5.sp,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '@count Available'.trParams({
                              'count': '${list.length}',
                            }),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.deepForestGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      ...list.map((target) => IncentiveCardWidget(target: target)),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    return Obx(() {
      final selected = controller.selectedTimeframe.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip(
              'Today'.tr,
              EarningsTimeframe.today,
              selected == EarningsTimeframe.today,
            ),
            SizedBox(width: 8.w),
            _buildChip(
              'This Week'.tr,
              EarningsTimeframe.thisWeek,
              selected == EarningsTimeframe.thisWeek,
            ),
            SizedBox(width: 8.w),
            _buildChip(
              'This Month'.tr,
              EarningsTimeframe.thisMonth,
              selected == EarningsTimeframe.thisMonth,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildChip(
    String label,
    EarningsTimeframe timeframe,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        controller.setTimeframe(timeframe);
      },
      borderRadius: BorderRadius.circular(12.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForestGreen : AppColors.softWhite,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.deepForestGreen : AppColors.warmBeige,
            width: 1.w,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.softSlate,
          ),
        ),
      ),
    );
  }
}
