import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../../../data/services/local_notification_service.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../data/services/session_store.dart';
import '../../../routes/app_pages.dart';

import '../../notifications/controllers/notifications_controller.dart';
import '../../subscription/models/subscription_models.dart';

class HomeController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final isOnline = false.obs;
  final isTogglingDuty = false.obs;
  final hasActiveSubscription = false.obs;
  final isFreeTrialActive = false.obs;
  final hasCheckedSubscription = false.obs;
  final subscriptionStatus = 'none'.obs; // active | free_trial | expired | none
  final activeSubscriptionExpiry = ''.obs;
  final overallExpiresAt = ''.obs;
  final totalRemainingSeconds = 0.obs;
  final queuedCount = 0.obs;
  final expiringSoon = false.obs;
  final hasOngoingRide = false.obs;
  final remainingSubscriptionDays = 0.obs;
  bool _hasShownSubscriptionAlert = false;
  bool _hasShownTwoHourWarning = false;
  Timer? _expiryCheckTimer;
  Timer? _nearbyPollTimer;
  Timer? _locationHeartbeatTimer;
  StreamSubscription<ServiceStatus>? _locationStatusSub;
  bool _handlingLocationLoss = false;
  final Set<String> _ignoredRideIds = <String>{};
  final Set<String> _notifiedRideIds = <String>{};
  bool _isOpeningRideScreen = false;

  // Testing location centered at Madhyamgram (keeps demo captain 2222222222 in active zone)
  static const double testMadhyamgramLat = 22.6968;
  static const double testMadhyamgramLng = 88.4526;
  final currentLat = testMadhyamgramLat.obs;
  final currentLng = testMadhyamgramLng.obs;
  final demoModeEnabled = true.obs;
  String _profilePhone = '';

  bool get isDemoCaptain {
    if (!demoModeEnabled.value) return false;
    final stored = (SessionStore.phone ?? '').replaceAll(RegExp(r'\D'), '');
    final prof = _profilePhone.replaceAll(RegExp(r'\D'), '');
    return stored.endsWith('2222222222') || prof.endsWith('2222222222');
  }
  final todayEarnings = 0.0.obs;
  final completedTrips = 0.obs;
  final hasActiveRide = false.obs;
  final captainRating = 5.0.obs;
  final acceptanceRate = '100%'.obs;
  final kycStatus = 'incomplete'.obs;

  // Pre-flight checks
  final isGpsEnabled = true.obs;
  final isNetworkConnected = true.obs;
  final isDocumentsValid = true.obs;
  final isVehicleSelected = true.obs;
  final networkSpeedLabel = 'Checking...'.obs;
  final isCheckingPreflight = false.obs;

  final selectedOfflineReason = RxnString();
  final demandLevel = 'Steady'.tr.obs;
  final demandArea = 'Your Area'.obs;
  final demandBadge = 'Steady'.obs;
  final demandSubtitle = 'Stay online to receive nearby ride requests'.obs;
  final walletBalance = 0.0.obs;
  final walletTransactions = <Map<String, dynamic>>[].obs;
  final isLoadingWallet = false.obs;
  final isRechargingWallet = false.obs;
  final batteryOptimizedLocation = true.obs;

  bool get allPreflightsPassed =>
      isGpsEnabled.value &&
      isNetworkConnected.value &&
      isDocumentsValid.value &&
      isVehicleSelected.value;

  @override
  void onInit() {
    super.onInit();
    _startExpiryCheckTimer();
    _startNearbyRidePolling();
    _startLocationHeartbeat();
    _listenLocationServiceChanges();
    ensureDeviceLocationReady(requestPermission: false);
    if (_api.authToken != null && _api.authToken!.isNotEmpty) {
      refreshDashboard();
    }
  }

  @override
  void onClose() {
    _expiryCheckTimer?.cancel();
    _nearbyPollTimer?.cancel();
    _locationHeartbeatTimer?.cancel();
    _locationStatusSub?.cancel();
    super.onClose();
  }

  void _listenLocationServiceChanges() {
    _locationStatusSub?.cancel();
    try {
      _locationStatusSub = Geolocator.getServiceStatusStream().listen((status) {
        if (status == ServiceStatus.disabled) {
          isGpsEnabled.value = false;
          _forceOfflineDueToLocationOff();
        } else {
          ensureDeviceLocationReady(requestPermission: false);
        }
      });
    } catch (_) {
      // Ignore on unsupported platforms
    }
  }

  Future<bool> ensureDeviceLocationReady({
    bool requestPermission = true,
    bool promptSettingsIfOff = false,
  }) async {
    try {
      var serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (promptSettingsIfOff) {
          await Geolocator.openLocationSettings();
          await Future.delayed(const Duration(milliseconds: 400));
          serviceEnabled = await Geolocator.isLocationServiceEnabled();
        }
        if (!serviceEnabled) {
          isGpsEnabled.value = false;
          return false;
        }
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever &&
          promptSettingsIfOff) {
        await Geolocator.openAppSettings();
        permission = await Geolocator.checkPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        isGpsEnabled.value = false;
        return false;
      }

      isGpsEnabled.value = true;
      if (isDemoCaptain) {
        currentLat.value = testMadhyamgramLat;
        currentLng.value = testMadhyamgramLng;
      } else {
        try {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 4),
            ),
          );
          currentLat.value = pos.latitude;
          currentLng.value = pos.longitude;
        } catch (_) {
          // Keep last known coordinates if GPS fix times out
        }
      }
      return true;
    } catch (_) {
      isGpsEnabled.value = false;
      return false;
    }
  }

  Future<void> _forceOfflineDueToLocationOff() async {
    if (!isOnline.value || _handlingLocationLoss) return;
    if (hasActiveRide.value || hasOngoingRide.value) {
      // Never force duty OFF during an active trip so navigation & map access stay intact
      return;
    }
    _handlingLocationLoss = true;
    try {
      isOnline.value = false;
      if (_api.authToken != null && _api.authToken!.isNotEmpty) {
        await _api.toggleDuty(false, reason: 'Location disabled');
      }
      AppConfig.showError(
        title: 'Location Turned Off'.tr,
        message:
            'Location must stay ON while on duty. You are now OFFLINE and will not receive rides.'
                .tr,
      );
    } finally {
      _handlingLocationLoss = false;
    }
  }

  void _startLocationHeartbeat() {
    _locationHeartbeatTimer?.cancel();
    _locationHeartbeatTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      syncCurrentLocationIfOnline();
    });
  }

  Future<void> syncCurrentLocationIfOnline() async {
    if (!isOnline.value ||
        _api.authToken == null ||
        _api.authToken!.isEmpty) {
      return;
    }
    final gpsOk = await ensureDeviceLocationReady(requestPermission: false);
    if (!gpsOk) {
      await _forceOfflineDueToLocationOff();
      return;
    }
    await _api.toggleDuty(
      true,
      lat: currentLat.value,
      lng: currentLng.value,
    );
  }

  void ignoreRideRequest(String rideId) {
    if (rideId.isNotEmpty) _ignoredRideIds.add(rideId);
  }

  void _startNearbyRidePolling() {
    _nearbyPollTimer?.cancel();
    _nearbyPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      pollNearbyRidesOnce();
    });
  }

  Future<void> pollNearbyRidesOnce() async {
    if (!isOnline.value ||
        hasActiveRide.value ||
        _isOpeningRideScreen ||
        _api.authToken == null ||
        _api.authToken!.isEmpty) {
      return;
    }
    if (Get.currentRoute == Routes.ACCEPT_RIDE) return;

    final res = await _api.getNearbyRides();
    if (!res.success || res.data == null) return;
    final rawList = res.data!['rides'];
    if (rawList is! List || rawList.isEmpty) return;

    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        final idStr = (item['id'] ?? item['ride_id'] ?? '').toString();
        if (idStr.isEmpty || _ignoredRideIds.contains(idStr)) continue;

        if (!_notifiedRideIds.contains(idStr)) {
          _notifiedRideIds.add(idStr);
          final fare = double.tryParse(
                  '${item['estimated_fare'] ?? item['fare'] ?? 0}') ??
              0.0;
          await LocalNotificationService.instance.showNewRideOrderNotification(
            rideId: int.tryParse(idStr) ?? 1,
            pickup: (item['pickup_address'] ?? 'Pickup').toString(),
            drop: (item['drop_address'] ?? item['dropoff_address'] ?? 'Drop')
                .toString(),
            fare: fare,
          );
        }

        _isOpeningRideScreen = true;
        try {
          await Get.toNamed(Routes.ACCEPT_RIDE, arguments: item);
        } finally {
          _isOpeningRideScreen = false;
        }
        break;
      }
    }
  }

  void _startExpiryCheckTimer() {
    _expiryCheckTimer?.cancel();
    _expiryCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!hasActiveSubscription.value || totalRemainingSeconds.value <= 0) {
        return;
      }
      final nextSecs = (totalRemainingSeconds.value - 60).clamp(0, 999999999);
      totalRemainingSeconds.value = nextSecs;

      if (nextSecs <= 7200 && nextSecs > 0 && queuedCount.value == 0) {
        if (!expiringSoon.value) {
          expiringSoon.value = true;
          _refreshNotificationsIfRegistered();
        }
        if (!_hasShownTwoHourWarning) {
          _hasShownTwoHourWarning = true;
          _showTwoHourExpiryWarning(nextSecs);
        }
      }

      if (nextSecs == 0 && !hasActiveRide.value) {
        fetchDutyStatus();
      }
    });
  }

  void _showTwoHourExpiryWarning(int secondsLeft) {
    final label = RiderSubscriptionRecord.formatDurationSeconds(secondsLeft);
    AppConfig.showWarning(
      title: 'Captain Pass Expiring Soon'.tr,
      message: 'Only @time left! Renew now to queue your next pass without losing time.'
          .trParams({'time': label}),
    );
  }

  void _refreshNotificationsIfRegistered() {
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().loadNotifications();
    }
  }

  Future<void> refreshDashboard() async {
    await Future.wait([
      fetchLiveDashboard(),
      fetchDutyStatus(),
    ]);
  }

  final dutyLimitRemaining = ''.obs;
  final isDutyLimitReached = false.obs;

  Future<void> fetchDutyStatus() async {
    if (_api.authToken == null || _api.authToken!.isEmpty) return;
    final res = await _api.getDutyStatus();
    if (!res.success || res.data == null) return;

    isOnline.value = res.data!['is_online'] == true;
    if (res.data!.containsKey('demo_mode')) {
      demoModeEnabled.value = res.data!['demo_mode'] == true;
    }
    kycStatus.value = res.data!['kyc_status']?.toString() ?? kycStatus.value;
    isDocumentsValid.value = kycStatus.value == 'approved';

    final limit = res.data!['duty_limit'];
    if (limit is Map<String, dynamic>) {
      isDutyLimitReached.value = limit['limit_reached'] == true;
      dutyLimitRemaining.value = (limit['formatted_remaining'] ?? '').toString();
    }

    if (res.data!.containsKey('has_active_subscription')) {
      _applySubscriptionPayload(res.data!);
    }
  }

  Future<void> fetchLiveDashboard() async {
    final res = await _api.getDashboard();
    if (!res.success || res.data == null) return;

    final profile = res.data!['profile'] as Map<String, dynamic>?;
    final stats = res.data!['stats'] as Map<String, dynamic>?;

    if (res.data!.containsKey('demo_mode')) {
      demoModeEnabled.value = res.data!['demo_mode'] == true;
    }

    if (profile != null) {
      _profilePhone = (profile['phone'] ?? '').toString();
      if (isDemoCaptain) {
        currentLat.value = testMadhyamgramLat;
        currentLng.value = testMadhyamgramLng;
      }
      isOnline.value = profile['is_online'] == true;
      kycStatus.value = profile['kyc_status']?.toString() ?? 'incomplete';
      isDocumentsValid.value = kycStatus.value == 'approved';
      if (isOnline.value) {
        syncCurrentLocationIfOnline();
      }
    }
    _applySubscriptionPayload(res.data!);
    final activeRideRaw = res.data!['active_ride'] ?? res.data!['current_ride'];
    final activeRideStatus = activeRideRaw is Map<String, dynamic>
        ? (activeRideRaw['status'] ?? '').toString().toLowerCase()
        : '';
    final isOngoingStatus = activeRideStatus == 'accepted' ||
        activeRideStatus == 'arrived' ||
        activeRideStatus == 'in_progress';
    hasActiveRide.value = activeRideRaw != null && isOngoingStatus;
    if (activeRideRaw is Map<String, dynamic> &&
        isOngoingStatus &&
        !_isOpeningRideScreen &&
        Get.currentRoute != Routes.ACCEPT_RIDE) {
      _isOpeningRideScreen = true;
      Future.microtask(() async {
        try {
          await Get.toNamed(Routes.ACCEPT_RIDE, arguments: activeRideRaw);
        } finally {
          _isOpeningRideScreen = false;
          refreshDashboard();
        }
      });
    }
    if (stats != null) {
      todayEarnings.value =
          double.tryParse('${stats['today_earnings'] ?? 0}') ?? 0.0;
      completedTrips.value =
          int.tryParse('${stats['today_trips'] ?? 0}') ?? 0;
      walletBalance.value =
          double.tryParse('${stats['wallet_balance'] ?? 0}') ?? 0.0;
      captainRating.value =
          double.tryParse('${stats['rating'] ?? 5.0}') ?? 5.0;
      final acc = double.tryParse('${stats['acceptance_rate'] ?? 100}') ?? 100;
      acceptanceRate.value = '${acc.toStringAsFixed(0)}%';
    }
    final demand = res.data!['demand_info'];
    if (demand is Map<String, dynamic>) {
      final zone = (demand['zone_name'] ?? '').toString().trim();
      final badge = (demand['surge_label'] ?? '').toString().trim();
      final sub = (demand['subtitle'] ?? '').toString().trim();
      if (zone.isNotEmpty) demandArea.value = zone;
      if (badge.isNotEmpty) {
        demandBadge.value = badge;
        demandLevel.value = badge;
      }
      if (sub.isNotEmpty) demandSubtitle.value = sub;
    }
  }

  Future<void> toggleDuty() async {
    if (isTogglingDuty.value) return;
    HapticFeedback.mediumImpact();
    final wantOnline = !isOnline.value;

    if (_api.authToken == null || _api.authToken!.isEmpty) {
      AppConfig.showError(
        title: 'Login Required'.tr,
        message: 'Please login to update duty status.'.tr,
      );
      return;
    }

    if (wantOnline &&
        hasCheckedSubscription.value &&
        !hasActiveSubscription.value) {
      AppConfig.showSubscriptionAlert(
        isExpired: subscriptionStatus.value == 'expired',
        onRechargeTap: openSubscriptionPage,
      );
      openSubscriptionPage();
      return;
    }

    if (wantOnline && Get.context != null) {
      final passed = await _showPreFlightCheckDialog();
      if (!passed) return;
    } else if (wantOnline && !allPreflightsPassed) {
      AppConfig.showError(
        title: 'Pre-flight Check Incomplete'.tr,
        message:
            'Ensure GPS, connection, and approved KYC documents before going online.'
                .tr,
      );
      return;
    }

    await _executeToggleDuty(wantOnline);
  }

  Future<bool> _runLivePreflightChecks() async {
    isCheckingPreflight.value = true;
    networkSpeedLabel.value = 'Testing...'.tr;

    await ensureDeviceLocationReady(
      requestPermission: true,
      promptSettingsIfOff: true,
    );

    final sw = Stopwatch()..start();
    try {
      final res = await _api.client
          .get(Uri.parse('${_api.baseUrl}/app/api/vehicles/list'))
          .timeout(const Duration(seconds: 6));
      sw.stop();
      final ms = sw.elapsedMilliseconds;
      if (res.statusCode >= 200 && res.statusCode < 500) {
        isNetworkConnected.value = true;
        final quality = ms < 350
            ? 'Fast'.tr
            : ms < 900
                ? 'Good'.tr
                : 'Slow'.tr;
        networkSpeedLabel.value = '$quality (${ms}ms)';
      } else {
        isNetworkConnected.value = false;
        networkSpeedLabel.value = 'Unreachable'.tr;
      }
    } catch (_) {
      sw.stop();
      isNetworkConnected.value = false;
      networkSpeedLabel.value = 'Offline'.tr;
    } finally {
      isCheckingPreflight.value = false;
    }

    return allPreflightsPassed;
  }

  Future<bool> _showPreFlightCheckDialog() async {
    final completer = Completer<bool>();
    bool closed = false;

    void finish(bool result) {
      if (closed) return;
      closed = true;
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      completer.complete(result);
    }

    Future<void> startChecks() async {
      final ok = await _runLivePreflightChecks();
      if (ok && !closed) {
        await Future.delayed(const Duration(milliseconds: 450));
        finish(true);
      }
    }

    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: AppColors.softWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
            side: BorderSide(color: AppColors.warmBeige, width: 1.w),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Obx(() {
              final checking = isCheckingPreflight.value;
              final allOk = allPreflightsPassed && !checking;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Center(
                          child: Icon(
                            Iconsax.shield_tick,
                            size: 20.sp,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pre-Duty Check'.tr,
                              style: AppTypography.headingLarge.copyWith(
                                fontSize: 16.sp,
                                color: AppColors.nearBlack,
                              ),
                            ),
                            Text(
                              checking
                                  ? 'Verifying GPS & network speed...'.tr
                                  : allOk
                                      ? 'All checks passed! Going online...'.tr
                                      : 'Resolve issues below to go online.'.tr,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppColors.softSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  GestureDetector(
                    onTap: !isGpsEnabled.value ? startChecks : null,
                    child: _buildCheckRow(
                      icon: Iconsax.gps,
                      title: 'GPS Location'.tr,
                      statusText: isGpsEnabled.value
                          ? 'Enabled'.tr
                          : 'Disabled (Tap to enable)'.tr,
                      ok: isGpsEnabled.value,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _buildCheckRow(
                    icon: Iconsax.wifi,
                    title: 'Network Speed'.tr,
                    statusText: networkSpeedLabel.value,
                    ok: isNetworkConnected.value,
                    loading: checking,
                  ),
                  SizedBox(height: 10.h),
                  _buildCheckRow(
                    icon: Iconsax.document_text,
                    title: 'KYC Documents'.tr,
                    statusText:
                        isDocumentsValid.value ? 'Verified'.tr : 'Pending'.tr,
                    ok: isDocumentsValid.value,
                  ),
                  SizedBox(height: 18.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => finish(false),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 11.h),
                            side: BorderSide(color: AppColors.warmBeige),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Cancel'.tr,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                      ),
                      if (!checking && !allOk) ...[
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: startChecks,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForestGreen,
                              padding: EdgeInsets.symmetric(vertical: 11.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Text(
                              !isGpsEnabled.value
                                  ? 'Enable GPS'.tr
                                  : 'Retry'.tr,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    startChecks();
    return completer.future;
  }

  Widget _buildCheckRow({
    required IconData icon,
    required String title,
    required String statusText,
    required bool ok,
    bool loading = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: loading
              ? AppColors.warmBeige
              : ok
                  ? AppColors.freshGreen.withValues(alpha: 0.35)
                  : AppColors.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17.sp, color: AppColors.deepForestGreen),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
          ),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: loading
                  ? AppColors.softSlate
                  : ok
                      ? AppColors.deepForestGreen
                      : AppColors.error,
            ),
          ),
          SizedBox(width: 6.w),
          if (loading)
            SizedBox(
              width: 14.r,
              height: 14.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.deepForestGreen,
              ),
            )
          else
            Icon(
              ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 16.sp,
              color: ok ? AppColors.freshGreen : AppColors.error,
            ),
        ],
      ),
    );
  }

  Future<void> _executeToggleDuty(bool wantOnline) async {
    isTogglingDuty.value = true;
    try {
      if (wantOnline) {
        final gpsOk = await ensureDeviceLocationReady(requestPermission: true);
        if (!gpsOk) {
          isOnline.value = false;
          AppConfig.showError(
            title: 'Location Required'.tr,
            message:
                'Please turn ON device location & grant permission to go online and receive rides.'
                    .tr,
          );
          Geolocator.openLocationSettings();
          return;
        }
      }
      final res = await _api.toggleDuty(
        wantOnline,
        lat: wantOnline ? currentLat.value : null,
        lng: wantOnline ? currentLng.value : null,
      );
      if (!res.success) {
        if (res.data?['duty_limit_reached'] == true) {
          isOnline.value = false;
          AppConfig.showError(
            title: '12-Hour Safety Limit'.tr,
            message: res.message.isNotEmpty
                ? res.message
                : 'You have completed 12 hours of duty today. Please rest until midnight.'.tr,
          );
          return;
        }
        if (res.data?['subscription_required'] == true ||
            res.statusCode == 403 &&
                res.message.toLowerCase().contains('subscription')) {
          hasActiveSubscription.value = false;
          hasCheckedSubscription.value = true;
          isOnline.value = false;
          subscriptionStatus.value =
              (res.data?['subscription_status'] ?? 'expired').toString();
          AppConfig.showSubscriptionAlert(
            isExpired: subscriptionStatus.value == 'expired',
            message: res.message,
            onRechargeTap: openSubscriptionPage,
          );
          openSubscriptionPage();
          return;
        }
        AppConfig.showError(title: 'Duty Update Failed'.tr, message: res.message);
        return;
      }

      isOnline.value = res.data?['is_online'] == true;
      if (res.data != null && res.data!.containsKey('demo_mode')) {
        demoModeEnabled.value = res.data!['demo_mode'] == true;
      }
      final limit = res.data?['duty_limit'];
      if (limit is Map<String, dynamic>) {
        isDutyLimitReached.value = limit['limit_reached'] == true;
        dutyLimitRemaining.value = (limit['formatted_remaining'] ?? '').toString();
      }
      if (res.data?.containsKey('has_active_subscription') == true) {
        _applySubscriptionPayload(res.data!);
      }

      if (isOnline.value) {
        pollNearbyRidesOnce();
        AppConfig.showSuccess(
          title: 'Ready for Duty'.tr,
          message: res.message.isNotEmpty
              ? res.message
              : 'You are now ONLINE and visible to riders.'.tr,
        );
      } else {
        AppConfig.showInfo(
          title: 'Duty Status'.tr,
          message: res.message.isNotEmpty
              ? res.message
              : 'You are now OFFLINE. Turn online anytime.'.tr,
        );
      }
    } finally {
      isTogglingDuty.value = false;
    }
  }

  void _applySubscriptionPayload(Map<String, dynamic> data) {
    final activeSub = data['active_subscription'];
    final statusRaw = (data['subscription_status'] ?? '').toString();
    final trialActive =
        data['is_free_trial_active'] == true || statusRaw == 'free_trial';
    final hasSub =
        data['has_active_subscription'] == true ||
        trialActive ||
        activeSub != null;

    hasCheckedSubscription.value = true;
    hasActiveSubscription.value = hasSub;
    isFreeTrialActive.value = trialActive && activeSub == null;
    hasOngoingRide.value = data['has_ongoing_ride'] == true || hasActiveRide.value;
    queuedCount.value = int.tryParse('${data['queued_count'] ?? 0}') ?? 0;
    subscriptionStatus.value = (data['subscription_status'] ??
            (activeSub != null
                ? 'active'
                : (trialActive
                    ? 'free_trial'
                    : (data['last_subscription'] != null ? 'expired' : 'none'))))
        .toString();

    if (hasSub) {
      if (activeSub is Map<String, dynamic>) {
        activeSubscriptionExpiry.value =
            (activeSub['expires_at'] ?? '').toString();
        remainingSubscriptionDays.value =
            int.tryParse('${activeSub['remaining_days'] ?? 0}') ?? 0;
      }
      overallExpiresAt.value =
          (data['overall_expires_at'] ?? activeSubscriptionExpiry.value)
              .toString();
      final totalRem = int.tryParse('${data['total_remaining_seconds'] ?? ''}') ??
          (activeSub is Map<String, dynamic>
              ? (int.tryParse('${activeSub['remaining_seconds'] ?? 0}') ?? 0)
              : 0);
      totalRemainingSeconds.value = totalRem;
      final soon = data['expiring_soon'] == true ||
          (totalRem > 0 && totalRem <= 7200 && queuedCount.value == 0);
      expiringSoon.value = soon;

      if (soon && !_hasShownTwoHourWarning) {
        _hasShownTwoHourWarning = true;
        _showTwoHourExpiryWarning(totalRem);
      } else if (!soon) {
        _hasShownTwoHourWarning = false;
      }

      LocalNotificationService.instance
          .scheduleSubscriptionExpiryReminder(overallExpiresAt.value);

      _hasShownSubscriptionAlert = false;
    } else {
      activeSubscriptionExpiry.value = '';
      overallExpiresAt.value = '';
      totalRemainingSeconds.value = 0;
      remainingSubscriptionDays.value = 0;
      expiringSoon.value = false;
      _hasShownTwoHourWarning = false;
      LocalNotificationService.instance.cancelSubscriptionExpiryReminder();

      if (!hasOngoingRide.value) {
        isOnline.value = false;
        if (!_hasShownSubscriptionAlert) {
          _hasShownSubscriptionAlert = true;
          AppConfig.showSubscriptionAlert(
            isExpired: subscriptionStatus.value == 'expired',
            onRechargeTap: openSubscriptionPage,
          );
        }
      }
    }
    _refreshNotificationsIfRegistered();
  }

  /// Called after an active trip completes to enforce post-ride offline if pass expired mid-trip.
  Future<void> handleSubscriptionAfterRideEnd() async {
    hasActiveRide.value = false;
    hasOngoingRide.value = false;
    await fetchDutyStatus();
    if (!hasActiveSubscription.value) {
      isOnline.value = false;
      AppConfig.showSubscriptionAlert(
        isExpired: subscriptionStatus.value == 'expired',
        message:
            'Your Captain Pass expired during the trip. Recharge to accept new rides.'
                .tr,
        onRechargeTap: openSubscriptionPage,
      );
    }
  }

  void openSubscriptionPage() {
    Get.toNamed(Routes.SUBSCRIPTION);
  }

  Future<void> fetchWalletTransactions() async {
    final token = _api.authToken ?? '';
    if (token.isEmpty) return;
    isLoadingWallet.value = true;
    try {
      final res = await _api.client
          .get(
            Uri.parse('${_api.baseUrl}/app/api/rider/wallet/transactions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        walletBalance.value =
            double.tryParse('${d['wallet_balance'] ?? 0}') ?? 0.0;
        final rawTx = (d['transactions'] as List?) ?? [];
        walletTransactions.assignAll(
          rawTx.whereType<Map<String, dynamic>>().toList(),
        );
      }
    } catch (_) {
    } finally {
      isLoadingWallet.value = false;
    }
  }

  Future<bool> rechargeCaptainWallet(double amount) async {
    if (amount <= 0) return false;
    final token = _api.authToken ?? '';
    if (token.isEmpty) return false;
    isRechargingWallet.value = true;
    try {
      final res = await _api.client
          .post(
            Uri.parse('${_api.baseUrl}/app/api/rider/wallet/transactions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'action': 'recharge',
              'amount': amount,
              'note': 'Captain Wallet Recharge',
            }),
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        walletBalance.value =
            double.tryParse('${d['wallet_balance'] ?? 0}') ?? 0.0;
        final rawTx = (d['transactions'] as List?) ?? [];
        walletTransactions.assignAll(
          rawTx.whereType<Map<String, dynamic>>().toList(),
        );
        AppConfig.showSuccess(
          title: 'Wallet Recharged'.tr,
          message: '+₹${amount.toStringAsFixed(0)} added to your Captain Wallet.',
        );
        return true;
      }
    } catch (_) {
    } finally {
      isRechargingWallet.value = false;
    }
    return false;
  }

  void openWalletSheet() {
    HapticFeedback.lightImpact();
    fetchWalletTransactions();
    final amountCtrl = TextEditingController(text: '200');
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            height: 520.h,
            child: Container(
              padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 18.h),
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                border: Border.all(color: AppColors.warmBeige, width: 1.w),
              ),
              child: Obx(() {
                final loading = isLoadingWallet.value;
                final recharging = isRechargingWallet.value;
                final txs = walletTransactions;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Captain Wallet'.tr,
                    style: AppTypography.headingLarge.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                  Text(
                    '₹${walletBalance.value.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [100, 200, 500, 1000]
                    .map(
                      (amt) => Expanded(
                        child: GestureDetector(
                          onTap: () => amountCtrl.text = '$amt',
                          child: Container(
                            margin: EdgeInsets.only(right: amt == 1000 ? 0 : 6.w),
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            decoration: BoxDecoration(
                              color: AppColors.softWhite,
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(color: AppColors.warmBeige),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '+₹$amt',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForestGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixText: '₹ ',
                        hintText: 'Amount'.tr,
                        filled: true,
                        fillColor: AppColors.softWhite,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: recharging
                        ? null
                        : () {
                            final v = double.tryParse(amountCtrl.text.trim()) ?? 0;
                            if (v > 0) rechargeCaptainWallet(v);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: recharging
                        ? SizedBox(
                            width: 16.r,
                            height: 16.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Add Money'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'Wallet History (+ / -)'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.softSlate,
                ),
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: loading && txs.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.deepForestGreen,
                        ),
                      )
                    : txs.isEmpty
                    ? Center(
                        child: Text(
                          'No wallet transactions yet.'.tr,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: AppColors.softSlate,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: txs.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, color: AppColors.warmBeige),
                        itemBuilder: (_, i) {
                          final item = txs[i];
                          final isCredit = item['is_credit'] == true ||
                              item['type'] == 'credit';
                          final amt =
                              double.tryParse('${item['amount'] ?? 0}') ?? 0;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16.r,
                              backgroundColor: isCredit
                                  ? AppColors.primaryLight
                                  : AppColors.error.withValues(alpha: 0.12),
                              child: Icon(
                                isCredit
                                    ? Icons.add_rounded
                                    : Icons.remove_rounded,
                                size: 16.sp,
                                color: isCredit
                                    ? AppColors.deepForestGreen
                                    : AppColors.error,
                              ),
                            ),
                            title: Text(
                              (item['title'] ?? 'Transaction').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              (item['subtitle'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                color: AppColors.softSlate,
                              ),
                            ),
                            trailing: Text(
                              '${isCredit ? '+' : '-'}₹${amt.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w800,
                                color: isCredit
                                    ? AppColors.deepForestGreen
                                    : AppColors.error,
                              ),
                            ),
                          );
                        },
                      ),
              ),
                ],
              );
            }),
          ),
        ),
      ),
    ),
    isScrollControlled: true,
  );
  }

  void openAcceptRideOrSubscription() {
    HapticFeedback.mediumImpact();
    if (_api.authToken != null &&
        _api.authToken!.isNotEmpty &&
        !hasActiveSubscription.value) {
      AppConfig.showSubscriptionAlert(
        isExpired: subscriptionStatus.value == 'expired',
        message: 'Active subscription required to receive ride bookings.'.tr,
        onRechargeTap: openSubscriptionPage,
      );
      openSubscriptionPage();
      return;
    }
    Get.toNamed(Routes.ACCEPT_RIDE);
  }

  Future<void> goOfflineWithReason(String reason) async {
    if (isTogglingDuty.value) return;
    if (_api.authToken == null || _api.authToken!.isEmpty) {
      AppConfig.showError(
        title: 'Login Required'.tr,
        message: 'Please login to update duty status.'.tr,
      );
      return;
    }

    isTogglingDuty.value = true;
    try {
      final res = await _api.toggleDuty(false, reason: reason);
      if (!res.success) {
        AppConfig.showError(title: 'Duty Update Failed'.tr, message: res.message);
        return;
      }
      selectedOfflineReason.value = reason;
      isOnline.value = res.data?['is_online'] == true;
      if (res.data != null && res.data!.containsKey('demo_mode')) {
        demoModeEnabled.value = res.data!['demo_mode'] == true;
      }
      AppConfig.showInfo(
        title: 'Duty Offline'.tr,
        message: 'Shift paused: @reason'.trParams({'reason': reason}),
      );
    } finally {
      isTogglingDuty.value = false;
    }
  }
}
