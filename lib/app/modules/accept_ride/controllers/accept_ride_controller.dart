import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/config/appcolor.dart';
import '../../../data/config/app_config.dart';
import '../../../data/config/app_typography.dart';
import '../../../data/services/local_notification_service.dart';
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
  final isMapExpanded = false.obs;
  final swipeProgress = 0.0.obs;
  final waitSeconds = 0.obs;
  final isVerifyingOtp = false.obs;
  final otpErrorText = ''.obs;

  Timer? _countdownTimer;
  Timer? _waitTimer;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RideRequestModel) {
      loadNewRequest(arg);
    } else if (arg is Map<String, dynamic>) {
      loadNewRequest(
        RideRequestModel.fromJson(arg),
        arg['status']?.toString(),
      );
    }
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    _waitTimer?.cancel();
    super.onClose();
  }

  void loadNewRequest([RideRequestModel? ride, String? initialStatus]) {
    _countdownTimer?.cancel();
    _waitTimer?.cancel();
    currentRide.value = ride;

    if (ride == null) {
      return;
    }

    final normalized = (initialStatus ?? '').toLowerCase().trim();
    if (normalized == 'accepted') {
      status.value = RideRequestStatus.accepted;
      isNavigating.value = false;
      swipeProgress.value = 1.0;
      return;
    }
    if (normalized == 'arrived') {
      status.value = RideRequestStatus.arrived;
      isNavigating.value = false;
      swipeProgress.value = 1.0;
      waitSeconds.value = 0;
      _waitTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        waitSeconds.value++;
      });
      return;
    }
    if (normalized == 'in_progress') {
      status.value = RideRequestStatus.inTrip;
      isNavigating.value = true;
      swipeProgress.value = 1.0;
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
    if (rideId > 0) {
      LocalNotificationService.instance.cancelRideOrderNotification(rideId);
    }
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
    final parsedId = int.tryParse(rideId) ?? 0;
    if (parsedId > 0) {
      LocalNotificationService.instance.cancelRideOrderNotification(parsedId);
    }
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
    otpErrorText.value = '';
    isVerifyingOtp.value = false;

    Get.dialog(
      Builder(
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.warmIvory,
          insetPadding: EdgeInsets.symmetric(horizontal: 22.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
            side: BorderSide(color: AppColors.warmBeige, width: 1.2.w),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 18.h),
            child: Obx(() {
              final loading = isVerifyingOtp.value;
              final err = otpErrorText.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52.r,
                    height: 52.r,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.champagneGold,
                        width: 1.4.w,
                      ),
                    ),
                    child: Icon(
                      Iconsax.shield_tick,
                      size: 24.sp,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Enter Passenger Start OTP'.tr,
                    textAlign: TextAlign.center,
                    style: AppTypography.headingLarge.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Ask the passenger for their 4-digit PIN to begin the ride.'
                        .tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: err.isNotEmpty
                            ? AppColors.error
                            : AppColors.champagneGold,
                        width: 1.3.w,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 4.h,
                    ),
                    child: TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      textAlign: TextAlign.center,
                      autofocus: true,
                      enabled: !loading,
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 14.w,
                        color: AppColors.deepForestGreen,
                      ),
                      onChanged: (_) {
                        if (otpErrorText.value.isNotEmpty) {
                          otpErrorText.value = '';
                        }
                      },
                      decoration: InputDecoration(
                        hintText: '• • • •',
                        hintStyle: TextStyle(
                          fontSize: 24.sp,
                          letterSpacing: 10.w,
                          color: AppColors.softSlate.withValues(alpha: 0.45),
                        ),
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                  ),
                  if (err.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      err,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  SizedBox(height: 18.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: loading
                              ? null
                              : () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            side: BorderSide(color: AppColors.warmBeige),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            'Cancel'.tr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : () async {
                                  final code = otpCtrl.text.trim();
                                  if (code.length != 4) {
                                    otpErrorText.value =
                                        'Please enter the 4-digit OTP.'.tr;
                                    return;
                                  }
                                  isVerifyingOtp.value = true;
                                  otpErrorText.value = '';
                                  try {
                                    final ok = await verifyOtpAndStartTrip(
                                      code,
                                      closeDialogBeforeToast: () {
                                        if (dialogContext.mounted) {
                                          Navigator.of(dialogContext).pop();
                                        }
                                      },
                                    );
                                    if (!ok) {
                                      otpErrorText.value =
                                          'Invalid OTP. Please check with passenger.'
                                              .tr;
                                    }
                                  } finally {
                                    isVerifyingOtp.value = false;
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepForestGreen,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: loading
                              ? SizedBox(
                                  width: 18.r,
                                  height: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Start Ride'.tr,
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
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
  }

  Future<bool> verifyOtpAndStartTrip(
    String otp, {
    VoidCallback? closeDialogBeforeToast,
  }) async {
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
      closeDialogBeforeToast?.call();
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
      closeDialogBeforeToast?.call();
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
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      if (rideId > 0) {
        home.ignoreRideRequest('$rideId');
      }
      await home.handleSubscriptionAfterRideEnd();
      await home.refreshDashboard();
    }
    Future.delayed(const Duration(milliseconds: 900), () {
      final completedRide = currentRide.value;
      if (Get.currentRoute == Routes.ACCEPT_RIDE) {
        Get.until(
          (route) => route.settings.name == Routes.HOME || route.isFirst,
        );
      }
      AppConfig.showSuccess(
        title: 'Trip Completed Successfully'.tr,
        message: '₹@amount earned. Added to your daily balance.'.trParams({
          'amount': completedRide?.fareAmount.toStringAsFixed(2) ?? '0.00',
        }),
      );
      if (rideId > 0) {
        _openRatePassengerDialog(
          rideId: rideId,
          passengerName: completedRide?.passengerName ?? 'Passenger',
        );
      }
    });
  }

  void _openRatePassengerDialog({
    required int rideId,
    required String passengerName,
  }) {
    final selectedStars = 5.obs;
    final reviewCtrl = TextEditingController();
    final submitting = false.obs;

    Get.dialog(
      Builder(
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.warmIvory,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
            side: BorderSide(color: AppColors.warmBeige, width: 1.2.w),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
            child: Obx(() {
              final stars = selectedStars.value;
              final busy = submitting.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rate Passenger'.tr,
                    style: AppTypography.headingLarge.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'How was your trip with $passengerName?'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final val = i + 1;
                      final filled = val <= stars;
                      return IconButton(
                        onPressed: busy ? null : () => selectedStars.value = val,
                        icon: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 32.sp,
                          color: filled
                              ? const Color(0xFFF59E0B)
                              : AppColors.warmBeige,
                        ),
                      );
                    }),
                  ),
                  TextField(
                    controller: reviewCtrl,
                    maxLines: 2,
                    enabled: !busy,
                    decoration: InputDecoration(
                      hintText: 'Optional feedback about passenger...'.tr,
                      filled: true,
                      fillColor: AppColors.softWhite,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => Navigator.of(dialogContext).pop(),
                          child: Text('Skip'.tr),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: busy
                              ? null
                              : () async {
                                  submitting.value = true;
                                  try {
                                    await RiderApiService.instance
                                        .ratePassenger(
                                      rideId: rideId,
                                      rating: selectedStars.value,
                                      review: reviewCtrl.text,
                                    );
                                    if (dialogContext.mounted) {
                                      Navigator.of(dialogContext).pop();
                                    }
                                    AppConfig.showSuccess(
                                      title: 'Thank You!'.tr,
                                      message:
                                          'Passenger rating submitted.'.tr,
                                    );
                                  } finally {
                                    submitting.value = false;
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepForestGreen,
                          ),
                          child: busy
                              ? SizedBox(
                                  width: 16.r,
                                  height: 16.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Submit'.tr,
                                  style: const TextStyle(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  void openEmergencySos() {
    Get.toNamed(Routes.SAFETY_CENTRE);
  }

  Future<void> callPassenger() async {
    HapticFeedback.lightImpact();
    final raw = (currentRide.value?.passengerPhone ?? '').trim();
    final phone = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) {
      AppConfig.showError(
        title: 'Unavailable'.tr,
        message: 'Passenger phone number is not available.'.tr,
      );
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        AppConfig.showError(
          title: 'Dialer Unavailable'.tr,
          message: 'Could not open phone dialer for $phone.'.tr,
        );
      }
    } catch (_) {
      AppConfig.showError(
        title: 'Dialer Unavailable'.tr,
        message: 'Could not open phone dialer for $phone.'.tr,
      );
    }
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
    final reasons = [
      'Passenger not reachable',
      'Too far from pickup',
      'Vehicle issue',
      'Traffic / road blocked',
    ];
    final selectedReason = reasons.first.obs;
    final isCancelling = false.obs;

    Get.dialog(
      Builder(
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.warmIvory,
          insetPadding: EdgeInsets.symmetric(horizontal: 22.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
            side: BorderSide(color: AppColors.warmBeige, width: 1.2.w),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 18.h),
            child: Obx(() {
              final loading = isCancelling.value;
              final chosen = selectedReason.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52.r,
                    height: 52.r,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.35),
                        width: 1.2.w,
                      ),
                    ),
                    child: Icon(
                      Iconsax.close_circle,
                      size: 26.sp,
                      color: AppColors.error,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Cancel This Ride?'.tr,
                    textAlign: TextAlign.center,
                    style: AppTypography.headingLarge.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Frequent cancellations may lower your Captain acceptance score.'
                        .tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  ...reasons.map((reason) {
                    final isSel = chosen == reason;
                    return GestureDetector(
                      onTap: loading
                          ? null
                          : () => selectedReason.value = reason,
                      child: Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppColors.error.withValues(alpha: 0.08)
                              : AppColors.softWhite,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isSel
                                ? AppColors.error
                                : AppColors.warmBeige,
                            width: isSel ? 1.3.w : 1.w,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSel
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              size: 16.sp,
                              color: isSel
                                  ? AppColors.error
                                  : AppColors.softSlate,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                reason.tr,
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: isSel
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: AppColors.nearBlack,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: loading
                              ? null
                              : () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            side: BorderSide(color: AppColors.warmBeige),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            'Keep Ride'.tr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : () async {
                                  isCancelling.value = true;
                                  try {
                                    final api = RiderApiService.instance;
                                    final rideId =
                                        int.tryParse(
                                          currentRide.value?.id ?? '',
                                        ) ??
                                        0;
                                    if (api.authToken != null &&
                                        api.authToken!.isNotEmpty &&
                                        rideId > 0) {
                                      await api.updateRideStatus(
                                        rideId,
                                        'cancelled',
                                        reason: chosen,
                                      );
                                    }
                                    status.value = RideRequestStatus.declined;
                                    if (dialogContext.mounted) {
                                      Navigator.of(dialogContext).pop();
                                    }
                                    if (Get.isRegistered<HomeController>()) {
                                      final home = Get.find<HomeController>();
                                      if (rideId > 0) {
                                        home.ignoreRideRequest('$rideId');
                                      }
                                      await home
                                          .handleSubscriptionAfterRideEnd();
                                      await home.refreshDashboard();
                                    }
                                    Get.until(
                                      (route) =>
                                          route.settings.name == Routes.HOME ||
                                          route.isFirst,
                                    );
                                    AppConfig.showWarning(
                                      title: 'Trip Cancelled'.tr,
                                      message:
                                          'Trip was cancelled. Returning to duty radar.'
                                              .tr,
                                    );
                                  } finally {
                                    isCancelling.value = false;
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: loading
                              ? SizedBox(
                                  width: 18.r,
                                  height: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Yes, Cancel'.tr,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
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
  }
}
