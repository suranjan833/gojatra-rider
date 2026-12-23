import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/appcolor.dart';
import '../../../data/config/app_config.dart';
import '../../../data/config/app_typography.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../models/ride_request_model.dart';

enum RideRequestStatus {
  incoming,
  accepting,
  accepted,
  declined,
  expired,
  navigating,
  arrived,
  inTrip,
  payment,
  completed,
}

class AcceptRideController extends GetxController {
  final currentRide = Rxn<RideRequestModel>();
  final status = RideRequestStatus.incoming.obs;
  final remainingSeconds = 20.obs;
  final timerProgress = 1.0.obs;
  final isNavigating = false.obs;
  final swipeProgress = 0.0.obs;
  final waitSeconds = 0.obs;

  Timer? _countdownTimer;
  Timer? _waitTimer;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RideRequestModel) {
      loadNewRequest(arg);
    } else if (arg is Map<String, dynamic>) {
      loadNewRequest(RideRequestModel.fromJson(arg));
    }
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    _waitTimer?.cancel();
    super.onClose();
  }

  void loadNewRequest([RideRequestModel? ride]) {
    _countdownTimer?.cancel();
    _waitTimer?.cancel();
    currentRide.value = ride;

    if (ride == null) {
      return;
    }

    final clampedTimeout = ride.timeoutSeconds.clamp(15, 59);
    status.value = RideRequestStatus.incoming;
    remainingSeconds.value = clampedTimeout;
    timerProgress.value = 1.0;
    isNavigating.value = false;
    swipeProgress.value = 0.0;
    waitSeconds.value = 0;

    _startTimer(clampedTimeout);
  }

  void _startTimer([int? durationSeconds]) {
    final totalDuration = (durationSeconds ?? currentRide.value?.timeoutSeconds ?? 59).clamp(15, 59);
    var remainingMs = totalDuration * 1000;
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      remainingMs -= 100;
      if (remainingMs <= 0) {
        timer.cancel();
        remainingSeconds.value = 0;
        timerProgress.value = 0.0;
        _onTimeExpired();
      } else {
        remainingSeconds.value = (remainingMs / 1000).ceil();
        timerProgress.value = (remainingMs / (totalDuration * 1000)).clamp(0.0, 1.0);
      }
    });
  }

  void _onTimeExpired() {
    if (status.value == RideRequestStatus.incoming) {
      status.value = RideRequestStatus.expired;
      HapticFeedback.lightImpact();
      AppConfig.showWarning(
        title: 'Request Expired'.tr,
        message:
            'You did not respond in time. Searching for nearby rides...'.tr,
      );
    }
  }

  void updateSwipeProgress(double ratio) {
    swipeProgress.value = ratio.clamp(0.0, 1.0);
  }

  void resetSwipe() {
    swipeProgress.value = 0.0;
  }

  Future<void> acceptRide() async {
    if (status.value != RideRequestStatus.incoming) return;

    final api = RiderApiService.instance;
    if (api.authToken != null &&
        api.authToken!.isNotEmpty &&
        Get.isRegistered<HomeController>() &&
        !Get.find<HomeController>().hasActiveSubscription.value) {
      AppConfig.showSubscriptionAlert(
        isExpired:
            Get.find<HomeController>().subscriptionStatus.value == 'expired',
        message: 'Activate a Captain pass to accept ride bookings.'.tr,
        onRechargeTap: () => Get.offNamed(Routes.SUBSCRIPTION),
      );
      Get.offNamed(Routes.SUBSCRIPTION);
      return;
    }

    _countdownTimer?.cancel();
    swipeProgress.value = 1.0;
    status.value = RideRequestStatus.accepting;
    HapticFeedback.mediumImpact();

    final rideId = int.tryParse(currentRide.value?.id ?? '') ?? 0;
    if (api.authToken != null && api.authToken!.isNotEmpty && rideId > 0) {
      final res = await api.acceptRide(rideId);
      if (!res.success) {
        swipeProgress.value = 0.0;
        status.value = RideRequestStatus.incoming;
        AppConfig.showError(
          title: 'Ride Unavailable'.tr,
          message: res.message.isNotEmpty
              ? res.message
              : 'Could not accept this ride.'.tr,
        );
        Get.back();
        return;
      }
    }

    status.value = RideRequestStatus.accepted;
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      home.hasActiveRide.value = true;
      home.hasOngoingRide.value = true;
    }
    HapticFeedback.selectionClick();

    AppConfig.showSuccess(
      title: 'Ride Accepted!'.tr,
      message: 'Navigate to pickup location and request the 4-digit OTP from passenger.'.tr,
    );
  }

  void declineRide() {
    _countdownTimer?.cancel();
    HapticFeedback.lightImpact();
    status.value = RideRequestStatus.declined;
    final rideId = currentRide.value?.id ?? '';
    if (Get.isRegistered<HomeController>() && rideId.isNotEmpty) {
      Get.find<HomeController>().ignoreRideRequest(rideId);
    }

    AppConfig.showError(
      title: 'Ride Declined'.tr,
      message: 'Ride request passed. You remain available in the captain queue.'.tr,
    );
    Get.back();
  }

  void startNavigation() {
    HapticFeedback.lightImpact();
    isNavigating.value = true;
    status.value = RideRequestStatus.navigating;
    AppConfig.showInfo(
      title: 'Navigation Started'.tr,
      message: 'Routing to ${currentRide.value?.pickupAddress ?? 'pickup location'}. Follow live instructions.',
    );
  }

  Future<void> markArrivedAtPickup() async {
    HapticFeedback.mediumImpact();
    final api = RiderApiService.instance;
    final rideId = int.tryParse(currentRide.value?.id ?? '') ?? 0;
    if (api.authToken != null && api.authToken!.isNotEmpty && rideId > 0) {
      final res = await api.updateRideStatus(rideId, 'arrived');
      if (!res.success) {
        AppConfig.showError(title: 'Update Failed'.tr, message: res.message);
        return;
      }
    }
    status.value = RideRequestStatus.arrived;
    waitSeconds.value = 0;
    _waitTimer?.cancel();
    _waitTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      waitSeconds.value++;
    });
    AppConfig.showSuccess(
      title: 'Arrived at Pickup'.tr,
      message: 'Passenger has been notified. Ask for the 4-digit OTP to start trip.'.tr,
    );
  }

  void openOtpPromptDialog() {
    final otpCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: Text('Enter Passenger Start OTP'.tr),
        content: TextField(
          controller: otpCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          autofocus: true,
          decoration: InputDecoration(
            hintText: '4-digit OTP'.tr,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = otpCtrl.text.trim();
              if (code.length != 4) return;
              final ok = await verifyOtpAndStartTrip(code);
              if (ok && Get.isDialogOpen == true) {
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForestGreen,
            ),
            child: Text(
              'Start Ride'.tr,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> verifyOtpAndStartTrip(String otp) async {
    HapticFeedback.mediumImpact();
    final api = RiderApiService.instance;
    final rideId = int.tryParse(currentRide.value?.id ?? '') ?? 0;

    if (api.authToken != null && api.authToken!.isNotEmpty && rideId > 0) {
      final res = await api.updateRideStatus(rideId, 'in_progress', otp: otp);
      if (!res.success) {
        AppConfig.showError(
          title: 'Invalid OTP'.tr,
          message: res.message.isNotEmpty
              ? res.message
              : 'Please re-check the 4-digit PIN with the passenger.'.tr,
        );
        return false;
      }
      _waitTimer?.cancel();
      status.value = RideRequestStatus.inTrip;
      AppConfig.showSuccess(
        title: 'OTP Verified — Trip Started'.tr,
        message: 'Driving to ${currentRide.value?.dropAddress}. Drive safely!',
      );
      return true;
    }

    final expected = currentRide.value?.pickupOtp ?? '4492';
    if (otp == expected) {
      _waitTimer?.cancel();
      status.value = RideRequestStatus.inTrip;
      AppConfig.showSuccess(
        title: 'OTP Verified — Trip Started'.tr,
        message: 'Driving to ${currentRide.value?.dropAddress}. Drive safely!',
      );
      return true;
    } else {
      AppConfig.showError(
        title: 'Invalid OTP'.tr,
        message: 'Please re-check the 4-digit PIN with the passenger.'.tr,
      );
      return false;
    }
  }

  void endTripAndRequestPayment() {
    HapticFeedback.mediumImpact();
    status.value = RideRequestStatus.payment;
    AppConfig.showInfo(
      title: 'Trip Ended'.tr,
      message: 'Please collect payment and confirm before completing trip.'.tr,
    );
  }

  Future<void> confirmPaymentAndFinish(bool isCash) async {
    HapticFeedback.mediumImpact();
    final api = RiderApiService.instance;
    final rideId = int.tryParse(currentRide.value?.id ?? '') ?? 0;
    if (api.authToken != null && api.authToken!.isNotEmpty && rideId > 0) {
      final res = await api.updateRideStatus(rideId, 'completed');
      if (!res.success) {
        AppConfig.showError(title: 'Completion Failed'.tr, message: res.message);
        return;
      }
    }
    status.value = RideRequestStatus.completed;
    AppConfig.showSuccess(
      title: 'Trip Completed Successfully'.tr,
      message:
          '₹@amount earned. Added to your daily balance.'.trParams({
        'amount': currentRide.value?.fareAmount.toStringAsFixed(2) ?? '0.00',
      }),
    );
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().handleSubscriptionAfterRideEnd();
    }
  }

  void openEmergencySos() {
    Get.toNamed(Routes.SAFETY_CENTRE);
  }

  void callPassenger() {
    HapticFeedback.lightImpact();
    final phone = currentRide.value?.passengerPhone ?? '';
    AppConfig.showInfo(
      title: 'Calling Passenger'.tr,
      message: 'Connecting call to @phone...'.trParams({'phone': phone}),
    );
  }

  void chatPassenger() {
    HapticFeedback.lightImpact();
    AppConfig.showInfo(
      title: 'Passenger Chat'.tr,
      message: 'Opening in-app message channel with @name'.trParams({
        'name': currentRide.value?.passengerName ?? 'passenger',
      }),
    );
  }

  void cancelAcceptedRide() {
    HapticFeedback.mediumImpact();
    Get.defaultDialog(
      title: 'Cancel Ride?'.tr,
      titleStyle: AppTypography.headingLarge.copyWith(fontSize: 18.sp),
      middleText: 'Frequent cancellations affect your Captain acceptance score. Are you sure you want to cancel this ride?'.tr,
      middleTextStyle: AppTypography.cardDetails.copyWith(fontSize: 13.sp),
      backgroundColor: AppColors.softWhite,
      radius: 18.r,
      textConfirm: 'Yes, Cancel'.tr,
      textCancel: 'Keep Ride'.tr,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      cancelTextColor: AppColors.nearBlack,
      onConfirm: () {
        Get.back();
        status.value = RideRequestStatus.declined;
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().handleSubscriptionAfterRideEnd();
        }
        AppConfig.showWarning(
          title: 'Trip Cancelled'.tr,
          message: 'Trip was cancelled. Returning to duty radar.'.tr,
        );
      },
    );
  }
}
