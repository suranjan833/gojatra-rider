import 'package:get/get.dart';

import '../../../data/models/incentive_model.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

enum EarningsTimeframe { today, thisWeek, thisMonth }

class EarningsController extends GetxController {
  final selectedTimeframe = EarningsTimeframe.today.obs;
  final selectedWeekOffset = 0.obs; // 0 = this week, 1 = last week, 2 = 2w ago
  final dateRangeLabel = ''.obs;
  final isLoading = false.obs;

  // Key metrics (populated from live API)
  final grossEarnings = 0.0.obs;
  final completedTrips = 0.obs;
  final onlineHours = 0.0.obs;
  final cashCollected = 0.0.obs;
  final digitalEarnings = 0.0.obs;
  final incentiveEarned = 0.0.obs;
  final platformFeeTotal = 0.0.obs;
  final netBalance = 0.0.obs;

  // Bank & UPI payout info
  final upiId = 'Not Linked'.obs;
  final bankAccountMasked = 'Not Linked'.obs;
  final hasLinkedAccount = false.obs;
  final payoutStatus = 'Ready for Settlement'.obs;

  // Incentives
  final incentivesList = <IncentiveTarget>[].obs;

  String get _periodParam {
    switch (selectedTimeframe.value) {
      case EarningsTimeframe.today:
        return 'today';
      case EarningsTimeframe.thisWeek:
        return 'week';
      case EarningsTimeframe.thisMonth:
        return 'month';
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      fetchEarnings();
    }
  }

  Future<void> fetchEarnings() async {
    isLoading.value = true;
    try {
      final res = await RiderApiService.instance.getEarningsSummary(
        period: _periodParam,
        weekOffset: selectedTimeframe.value == EarningsTimeframe.thisWeek
            ? selectedWeekOffset.value
            : 0,
      );
      if (!res.success || res.data == null) return;

      final range = res.data!['date_range'];
      if (range is Map<String, dynamic>) {
        dateRangeLabel.value = (range['label'] ?? '').toString();
      }

      final stats = res.data!['stats'] as Map<String, dynamic>?;
      if (stats != null) {
        grossEarnings.value =
            double.tryParse('${stats['gross_earnings'] ?? stats['today_earnings'] ?? 0}') ??
                0.0;
        completedTrips.value =
            int.tryParse('${stats['completed_trips'] ?? stats['today_trips'] ?? 0}') ??
                0;
        onlineHours.value =
            double.tryParse('${stats['online_hours'] ?? 0}') ?? 0.0;
        cashCollected.value =
            double.tryParse('${stats['cash_collected'] ?? 0}') ?? 0.0;
        digitalEarnings.value =
            double.tryParse('${stats['digital_earnings'] ?? 0}') ?? 0.0;
        incentiveEarned.value =
            double.tryParse('${stats['incentives'] ?? 0}') ?? 0.0;
        platformFeeTotal.value =
            double.tryParse('${stats['platform_fee'] ?? 0}') ?? 0.0;
        netBalance.value = double.tryParse(
                '${stats['withdrawable_balance'] ?? stats['net_balance'] ?? 0}') ??
            0.0;
      }

      final payout = res.data!['payout_account'];
      if (payout is Map<String, dynamic>) {
        final hasBank = payout['has_bank'] == true;
        final hasUpi = payout['has_upi'] == true;
        hasLinkedAccount.value = hasBank || hasUpi;
        bankAccountMasked.value = hasBank
            ? (payout['account_number_masked'] ?? 'Not Linked').toString()
            : 'Not Linked';
        upiId.value = hasUpi && (payout['upi_id'] ?? '').toString().isNotEmpty
            ? payout['upi_id'].toString()
            : 'Not Linked';
        payoutStatus.value =
            (payout['payout_status'] ?? 'Ready for Settlement').toString();
      }

      final incentivesRaw = res.data!['incentives'];
      if (incentivesRaw is List) {
        incentivesList.assignAll(
          incentivesRaw
              .whereType<Map<String, dynamic>>()
              .map(IncentiveTarget.fromJson),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void setTimeframe(EarningsTimeframe timeframe) {
    selectedTimeframe.value = timeframe;
    if (timeframe != EarningsTimeframe.thisWeek) {
      selectedWeekOffset.value = 0;
    }
    fetchEarnings();
  }

  void setWeekOffset(int offset) {
    selectedWeekOffset.value = offset;
    fetchEarnings();
  }

  Future<void> openWithdrawalPage() async {
    await Get.toNamed(Routes.WITHDRAWAL);
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      await fetchEarnings();
    }
  }

  void requestInstantPayout() {
    openWithdrawalPage();
  }
}
