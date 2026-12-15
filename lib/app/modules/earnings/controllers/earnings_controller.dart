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
    final token = RiderApiService.instance.authToken;
    if (token == null || token.isEmpty) return;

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
      if (range is Map) {
        dateRangeLabel.value = (range['label'] ?? '').toString();
      }

      final stats = res.data!['stats'];
      if (stats is Map) {
        grossEarnings.value = _toDouble(
          stats['gross_earnings'] ?? stats['today_earnings'],
        );
        completedTrips.value = _toInt(
          stats['completed_trips'] ?? stats['today_trips'],
        );
        onlineHours.value = _toDouble(stats['online_hours']);
        cashCollected.value = _toDouble(stats['cash_collected']);
        digitalEarnings.value = _toDouble(stats['digital_earnings']);
        incentiveEarned.value = _toDouble(stats['incentives']);
        platformFeeTotal.value = _toDouble(stats['platform_fee']);
        netBalance.value = _toDouble(
          stats['withdrawable_balance'] ?? stats['net_balance'],
        );
      }

      final payout = res.data!['payout_account'];
      if (payout is Map) {
        _applyPayoutMap(payout);
      } else {
        final payoutRes = await RiderApiService.instance.getPayoutMethods();
        if (payoutRes.success && payoutRes.data != null) {
          final fallbackAcc = payoutRes.data!['payout_account'];
          if (fallbackAcc is Map) {
            _applyPayoutMap(fallbackAcc);
          }
          if (netBalance.value == 0 &&
              payoutRes.data!['withdrawable_balance'] != null) {
            netBalance.value =
                _toDouble(payoutRes.data!['withdrawable_balance']);
          }
        }
      }

      final incentivesRaw = res.data!['incentives'] ??
          res.data!['quests'] ??
          res.data!['active_incentives'] ??
          res.data!['tasks'];
      if (incentivesRaw is List) {
        incentivesList.assignAll(
          incentivesRaw
              .whereType<Map>()
              .map((e) => IncentiveTarget.fromJson(Map<String, dynamic>.from(e))),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void _applyPayoutMap(Map payout) {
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

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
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
