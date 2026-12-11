import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/incentive_model.dart';
import '../../../data/services/rider_api_service.dart';

enum EarningsTimeframe { today, thisWeek, thisMonth }

class EarningsController extends GetxController {
  final selectedTimeframe = EarningsTimeframe.today.obs;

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
  final payoutStatus = 'Ready for Settlement'.obs;

  // Incentives
  final incentivesList = <IncentiveTarget>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      fetchEarnings();
    }
  }

  Future<void> fetchEarnings() async {
    final res = await RiderApiService.instance.getDashboard();
    if (!res.success || res.data == null) return;

    final stats = res.data!['stats'] as Map<String, dynamic>?;
    if (stats != null) {
      grossEarnings.value =
          double.tryParse('${stats['today_earnings'] ?? 0}') ?? 0.0;
      completedTrips.value =
          int.tryParse('${stats['today_trips'] ?? 0}') ?? 0;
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
      netBalance.value =
          double.tryParse('${stats['net_balance'] ?? grossEarnings.value}') ??
              grossEarnings.value;
    }

    final incentivesRaw = res.data!['incentives'];
    if (incentivesRaw is List) {
      incentivesList.assignAll(
        incentivesRaw
            .whereType<Map<String, dynamic>>()
            .map(IncentiveTarget.fromJson),
      );
    }
  }

  void setTimeframe(EarningsTimeframe timeframe) {
    selectedTimeframe.value = timeframe;
    fetchEarnings();
  }

  void requestInstantPayout() {
    if (netBalance.value <= 0) {
      AppConfig.showWarning(
        title: 'No Balance'.tr,
        message: 'Available payout balance is ₹0.'.tr,
      );
      return;
    }
    payoutStatus.value = 'Processing';
    AppConfig.showSuccess(
      title: 'Payout Initiated'.tr,
      message: '₹@amount transfer initiated to @bank.'.trParams({
        'amount': netBalance.value.toStringAsFixed(2),
        'bank': bankAccountMasked.value,
      }),
    );
  }
}
