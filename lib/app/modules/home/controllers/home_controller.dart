import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';

class HomeController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final isOnline = false.obs;
  final todayEarnings = 0.0.obs;
  final completedTrips = 0.obs;
  final captainRating = 5.0.obs;
  final acceptanceRate = '100%'.obs;
  final kycStatus = 'incomplete'.obs;

  // Pre-flight checks
  final isGpsEnabled = true.obs;
  final isNetworkConnected = true.obs;
  final isDocumentsValid = true.obs;
  final isVehicleSelected = true.obs;

  final selectedOfflineReason = RxnString();
  final demandLevel = 'High Demand'.tr.obs;
  final batteryOptimizedLocation = true.obs;

  bool get allPreflightsPassed =>
      isGpsEnabled.value &&
      isNetworkConnected.value &&
      isDocumentsValid.value &&
      isVehicleSelected.value;

  @override
  void onInit() {
    super.onInit();
    if (_api.authToken != null && _api.authToken!.isNotEmpty) {
      fetchLiveDashboard();
    }
  }

  Future<void> fetchLiveDashboard() async {
    final res = await _api.getDashboard();
    if (!res.success || res.data == null) return;

    final profile = res.data!['profile'] as Map<String, dynamic>?;
    final stats = res.data!['stats'] as Map<String, dynamic>?;

    if (profile != null) {
      isOnline.value = profile['is_online'] == true;
      kycStatus.value = profile['kyc_status']?.toString() ?? 'incomplete';
      isDocumentsValid.value = kycStatus.value == 'approved';
    }
    if (stats != null) {
      todayEarnings.value =
          double.tryParse('${stats['today_earnings'] ?? 0}') ?? 0.0;
      completedTrips.value =
          int.tryParse('${stats['today_trips'] ?? 0}') ?? 0;
      captainRating.value =
          double.tryParse('${stats['rating'] ?? 5.0}') ?? 5.0;
      final acc = double.tryParse('${stats['acceptance_rate'] ?? 100}') ?? 100;
      acceptanceRate.value = '${acc.toStringAsFixed(0)}%';
    }
  }

  Future<void> toggleDuty() async {
    HapticFeedback.mediumImpact();
    final wantOnline = !isOnline.value;

    if (wantOnline && !allPreflightsPassed) {
      AppConfig.showError(
        title: 'Pre-flight Check Incomplete'.tr,
        message: 'Ensure GPS, connection, and approved KYC documents before going online.'.tr,
      );
      return;
    }

    if (_api.authToken != null && _api.authToken!.isNotEmpty) {
      final res = await _api.toggleDuty(wantOnline);
      if (!res.success) {
        AppConfig.showError(title: 'Duty Update Failed'.tr, message: res.message);
        return;
      }
    }

    isOnline.value = wantOnline;
    if (wantOnline) {
      AppConfig.showSuccess(
        title: 'Ready for Duty'.tr,
        message: 'You are now ONLINE and visible to riders.'.tr,
      );
    } else {
      AppConfig.showInfo(
        title: 'Duty Status'.tr,
        message: 'You are now OFFLINE. Turn online anytime.'.tr,
      );
    }
  }

  void goOfflineWithReason(String reason) {
    selectedOfflineReason.value = reason;
    isOnline.value = false;
    AppConfig.showInfo(
      title: 'Duty Offline'.tr,
      message: 'Shift paused: @reason'.trParams({'reason': reason}),
    );
  }
}
