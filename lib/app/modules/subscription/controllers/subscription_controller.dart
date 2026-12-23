import 'package:flutter/services.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/local_notification_service.dart';
import '../../../data/services/rider_api_service.dart';
import '../../home/controllers/home_controller.dart';
import '../models/subscription_models.dart';

class SubscriptionController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;
  final CFPaymentGatewayService _cfService = CFPaymentGatewayService();

  final isLoading = true.obs;
  final isProcessingPayment = false.obs;
  final isVerifyingPayment = false.obs;
  final slideProgress = 0.0.obs;
  final vehicleType = ''.obs;
  final plans = <SubscriptionPlanItem>[].obs;
  final queuedSubscriptions = <RiderSubscriptionRecord>[].obs;
  final history = <RiderSubscriptionRecord>[].obs;
  final activeSubscription = Rxn<RiderSubscriptionRecord>();
  final isFreeTrialActive = false.obs;
  final trialEndDate = ''.obs;
  final maxQueuedPasses = 3.obs;
  final canQueueMore = true.obs;
  final walletBalance = 0.0.obs;
  final overallExpiresAt = ''.obs;
  final totalRemainingSeconds = 0.obs;
  final expiringSoon = false.obs;
  final selectedPlanId = RxnInt();

  String get formattedTotalRemaining {
    final secs = totalRemainingSeconds.value > 0
        ? totalRemainingSeconds.value
        : (activeSubscription.value?.remainingSeconds ?? 0);
    return RiderSubscriptionRecord.formatDurationSeconds(secs);
  }

  SubscriptionPlanItem? get selectedPlan {
    final id = selectedPlanId.value;
    if (id == null) return plans.isNotEmpty ? plans.first : null;
    return plans.firstWhereOrNull((p) => p.id == id) ??
        (plans.isNotEmpty ? plans.first : null);
  }

  bool get isSubscribed => activeSubscription.value?.isActive == true;

  void updateSlideProgress(double ratio) {
    slideProgress.value = ratio.clamp(0.0, 1.0);
  }

  void resetSlide() {
    slideProgress.value = 0.0;
  }

  @override
  void onInit() {
    super.onInit();
    _initCashfreeCallbacks();
    loadSubscriptionData();
  }

  void _initCashfreeCallbacks() {
    try {
      _cfService.setCallback(_onCashfreeVerify, _onCashfreeError);
    } catch (_) {
      // Ignore MissingPluginException in headless test environments
    }
  }

  Future<void> loadSubscriptionData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.getSubscriptionPlans(),
        _api.getMySubscription(),
      ]);

      final plansRes = results[0];
      final myRes = results[1];

      if (plansRes.success && plansRes.data != null) {
        vehicleType.value =
            (plansRes.data!['rider_vehicle_type'] ?? '').toString();
        final rawPlans = plansRes.data!['plans'];
        if (rawPlans is List) {
          final parsed = rawPlans
              .whereType<Map<String, dynamic>>()
              .map(SubscriptionPlanItem.fromJson)
              .toList();
          plans.assignAll(parsed);
          if (parsed.isNotEmpty &&
              (selectedPlanId.value == null ||
                  !parsed.any((p) => p.id == selectedPlanId.value))) {
            selectedPlanId.value = parsed.first.id;
          }
        }
      }

      if (myRes.success && myRes.data != null) {
        isFreeTrialActive.value =
            myRes.data!['is_free_trial_active'] == true ||
            (myRes.data!['subscription_status'] ?? '').toString() ==
                'free_trial';
        final trialStatus = myRes.data!['trial_status'];
        if (trialStatus is Map<String, dynamic>) {
          final extEnabled = trialStatus['extension_enabled'] == true;
          final extUntil = (trialStatus['extended_until'] ?? '').toString();
          final endStr = (trialStatus['trial_end_date'] ?? '').toString();
          trialEndDate.value =
              (extEnabled && extUntil.isNotEmpty) ? extUntil : endStr;
        }
        maxQueuedPasses.value =
            int.tryParse('${myRes.data!['max_queued_passes'] ?? 3}') ?? 3;
        final activeJson = myRes.data!['active_subscription'];
        if (activeJson is Map<String, dynamic>) {
          activeSubscription.value =
              RiderSubscriptionRecord.fromJson(activeJson);
        } else {
          activeSubscription.value = null;
        }

        final rawQueued = myRes.data!['queued_subscriptions'];
        if (rawQueued is List) {
          queuedSubscriptions.assignAll(
            rawQueued
                .whereType<Map<String, dynamic>>()
                .map(RiderSubscriptionRecord.fromJson)
                .toList(),
          );
        } else {
          queuedSubscriptions.clear();
        }

        overallExpiresAt.value =
            (myRes.data!['overall_expires_at'] ??
                    activeSubscription.value?.expiresAt ??
                    '')
                .toString();
        totalRemainingSeconds.value =
            int.tryParse('${myRes.data!['total_remaining_seconds'] ?? 0}') ??
                (activeSubscription.value?.remainingSeconds ?? 0);
        expiringSoon.value = myRes.data!['expiring_soon'] == true;
        canQueueMore.value =
            myRes.data!['can_queue_more'] != false &&
            queuedSubscriptions.length < maxQueuedPasses.value;
        if (Get.isRegistered<HomeController>()) {
          walletBalance.value = Get.find<HomeController>().walletBalance.value;
        }

        final rawHistory = myRes.data!['history'];
        if (rawHistory is List) {
          history.assignAll(
            rawHistory
                .whereType<Map<String, dynamic>>()
                .map(RiderSubscriptionRecord.fromJson)
                .toList(),
          );
        }
        _syncHomeSubscriptionState();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectPlan(int planId) {
    HapticFeedback.selectionClick();
    selectedPlanId.value = planId;
  }

  Future<void> payWithCashfree() async {
    final plan = selectedPlan;
    if (plan == null) {
      AppConfig.showWarning(
        title: 'No Plan Selected'.tr,
        message: 'Please select a subscription plan to continue.'.tr,
      );
      return;
    }
    if (!canQueueMore.value ||
        queuedSubscriptions.length >= maxQueuedPasses.value) {
      AppConfig.showWarning(
        title: 'Queue Limit Reached'.tr,
        message:
            'You can keep up to ${maxQueuedPasses.value} extra queued passes at a time.'
                .tr,
      );
      return;
    }
    if (isProcessingPayment.value || isVerifyingPayment.value) return;

    HapticFeedback.mediumImpact();
    isProcessingPayment.value = true;

    try {
      final orderRes = await _api.createCashfreeOrder(planId: plan.id);
      if (!orderRes.success || orderRes.data == null) {
        isProcessingPayment.value = false;
        AppConfig.showError(
          title: 'Payment Init Failed'.tr,
          message: orderRes.message,
        );
        return;
      }

      final data = orderRes.data!;
      final orderId = (data['order_id'] ?? '').toString();
      final paymentSessionId = (data['payment_session_id'] ?? '').toString();
      final envStr = (data['environment'] ?? 'SANDBOX').toString().toUpperCase();

      if (orderId.isEmpty || paymentSessionId.isEmpty) {
        isProcessingPayment.value = false;
        AppConfig.showError(
          title: 'Invalid Payment Session'.tr,
          message: 'Server did not return a valid Cashfree session.'.tr,
        );
        return;
      }

      _initCashfreeCallbacks();

      final cfEnv = envStr == 'PRODUCTION'
          ? CFEnvironment.PRODUCTION
          : CFEnvironment.SANDBOX;

      final session = CFSessionBuilder()
          .setEnvironment(cfEnv)
          .setOrderId(orderId)
          .setPaymentSessionId(paymentSessionId)
          .build();

      final webCheckout = CFWebCheckoutPaymentBuilder()
          .setSession(session)
          .build();

      _cfService.doPayment(webCheckout);
    } on CFException catch (e) {
      isProcessingPayment.value = false;
      AppConfig.showError(
        title: 'Cashfree Error'.tr,
        message: e.message,
      );
    } catch (e) {
      isProcessingPayment.value = false;
      AppConfig.showError(
        title: 'Payment Error'.tr,
        message: 'Could not launch Cashfree checkout.'.tr,
      );
    }
  }

  Future<void> _onCashfreeVerify(String orderId) async {
    isProcessingPayment.value = false;
    isVerifyingPayment.value = true;

    try {
      final verifyRes = await _api.verifyCashfreePayment(orderId: orderId);
      if (!verifyRes.success) {
        AppConfig.showError(
          title: 'Verification Failed'.tr,
          message: verifyRes.message,
        );
        return;
      }

      await loadSubscriptionData();
      _syncHomeSubscriptionState();

      final isQueued = verifyRes.data?['is_queued'] == true;
      AppConfig.showSuccess(
        title: isQueued
            ? 'Pass Queued (Add-on)!'.tr
            : 'Subscription Activated!'.tr,
        message: isQueued
            ? 'Your new pass has been queued after your current pass ends.'
                .tr
            : 'You can now go online and accept ride bookings.'.tr,
      );
    } finally {
      isVerifyingPayment.value = false;
    }
  }

  Future<void> payWithWallet() async {
    final plan = selectedPlan;
    if (plan == null) {
      AppConfig.showWarning(
        title: 'No Plan Selected'.tr,
        message: 'Please select a subscription plan to continue.'.tr,
      );
      return;
    }
    if (!canQueueMore.value ||
        queuedSubscriptions.length >= maxQueuedPasses.value) {
      AppConfig.showWarning(
        title: 'Queue Limit Reached'.tr,
        message:
            'You can keep up to ${maxQueuedPasses.value} extra queued passes at a time.'
                .tr,
      );
      return;
    }
    if (isProcessingPayment.value || isVerifyingPayment.value) return;

    HapticFeedback.mediumImpact();
    isProcessingPayment.value = true;
    try {
      final res = await _api.subscribePlan(
        planId: plan.id,
        paymentMode: 'wallet',
      );
      if (!res.success) {
        AppConfig.showError(
          title: 'Wallet Payment Failed'.tr,
          message: res.message,
        );
        return;
      }
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().fetchWalletTransactions();
      }
      await loadSubscriptionData();
      _syncHomeSubscriptionState();
      final isQueued = res.data?['is_queued'] == true;
      AppConfig.showSuccess(
        title: isQueued
            ? 'Pass Queued After Trial/Active!'.tr
            : 'Subscription Activated!'.tr,
        message: res.message.isNotEmpty
            ? res.message
            : 'Paid via Captain Wallet successfully.'.tr,
      );
    } finally {
      isProcessingPayment.value = false;
    }
  }

  void _onCashfreeError(CFErrorResponse errorResponse, String orderId) {
    isProcessingPayment.value = false;
    isVerifyingPayment.value = false;
    final msg = errorResponse.getMessage() ?? 'Payment was cancelled or failed.';
    AppConfig.showError(
      title: 'Payment Cancelled'.tr,
      message: msg,
    );
  }

  void _syncHomeSubscriptionState() {
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      final hasEffective = isSubscribed || isFreeTrialActive.value;
      home.hasActiveSubscription.value = hasEffective;
      home.isFreeTrialActive.value = !isSubscribed && isFreeTrialActive.value;
      home.subscriptionStatus.value = isSubscribed
          ? 'active'
          : (isFreeTrialActive.value
              ? 'free_trial'
              : (history.isNotEmpty ? 'expired' : 'none'));
      home.queuedCount.value = queuedSubscriptions.length;
      home.expiringSoon.value = expiringSoon.value;
      if (isSubscribed || isFreeTrialActive.value) {
        home.activeSubscriptionExpiry.value =
            activeSubscription.value?.expiresAt ?? overallExpiresAt.value;
        home.overallExpiresAt.value = overallExpiresAt.value;
        home.totalRemainingSeconds.value = totalRemainingSeconds.value;
        home.remainingSubscriptionDays.value =
            activeSubscription.value?.remainingDays ?? 0;
        if (isSubscribed && home.overallExpiresAt.value.isNotEmpty) {
          LocalNotificationService.instance
              .scheduleSubscriptionExpiryReminder(home.overallExpiresAt.value);
        }
      } else {
        home.activeSubscriptionExpiry.value = '';
        home.overallExpiresAt.value = '';
        home.totalRemainingSeconds.value = 0;
        home.remainingSubscriptionDays.value = 0;
        LocalNotificationService.instance.cancelSubscriptionExpiryReminder();
      }
    }
  }
}
