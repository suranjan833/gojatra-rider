import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

class OnboardingController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  /// Values come straight from the API: incomplete | pending_approval |
  /// approved | rejected | blocked.
  final kycStatus = 'pending_approval'.obs;
  final rejectionReason = ''.obs;
  final blockReason = ''.obs;
  final completionPercent = 0.obs;
  final missingItems = <String>[].obs;
  final isLoading = false.obs;
  final hasLoaded = false.obs;

  bool get isApproved => kycStatus.value == 'approved';
  bool get isRejected => kycStatus.value == 'rejected';
  bool get isBlocked => kycStatus.value == 'blocked';
  bool get isPending =>
      !isApproved && !isRejected && !isBlocked && kycStatus.value != 'incomplete';
  bool get needsKycSubmission => kycStatus.value == 'incomplete' || isRejected;

  String get statusChip {
    switch (kycStatus.value) {
      case 'approved':
        return 'APPROVED'.tr;
      case 'rejected':
        return 'REJECTED'.tr;
      case 'blocked':
        return 'SUSPENDED'.tr;
      case 'incomplete':
        return 'KYC INCOMPLETE'.tr;
      default:
        return 'PENDING APPROVAL'.tr;
    }
  }

  String get statusTitle {
    switch (kycStatus.value) {
      case 'approved':
        return 'You are approved!'.tr;
      case 'rejected':
        return 'Application rejected'.tr;
      case 'blocked':
        return 'Account suspended'.tr;
      case 'incomplete':
        return 'KYC incomplete'.tr;
      default:
        return 'Verification pending'.tr;
    }
  }

  String get statusDescription {
    switch (kycStatus.value) {
      case 'approved':
        return 'Admin has approved your KYC. Your Captain Dashboard is now unlocked.'.tr;
      case 'rejected':
        return rejectionReason.value.isNotEmpty
            ? rejectionReason.value
            : 'Admin has rejected your KYC. Please update the rejected documents and resubmit.'
                .tr;
      case 'blocked':
        return blockReason.value.isNotEmpty
            ? blockReason.value
            : 'Your account is suspended by admin. Please contact GO JATRA support.'.tr;
      case 'incomplete':
        return 'Your KYC submission is not complete. Upload the remaining documents to continue.'.tr;
      default:
        return 'Admin is reviewing your selfie and documents. This usually takes up to 24 hours.'.tr;
    }
  }

  @override
  void onInit() {
    super.onInit();
    applyProgress(_api.latestProgress);
    loadStatus(quiet: true);
  }

  Future<void> loadStatus({bool quiet = false}) async {
    if (isLoading.value) return;

    if (_api.authToken == null || _api.authToken!.isEmpty) {
      hasLoaded.value = true;
      if (!quiet) {
        AppConfig.showInfo(
          title: 'Login Required'.tr,
          message: 'Please login again to check your KYC status.'.tr,
        );
      }
      return;
    }

    final wasBlocked = isBlocked;
    isLoading.value = true;
    final res = await _api.getKycStatus();
    isLoading.value = false;
    hasLoaded.value = true;

    if (!res.success || res.data == null) {
      if (!quiet) {
        AppConfig.showError(title: 'Status Check Failed'.tr, message: res.message);
      }
      return;
    }

    applyProgress(res.data);

    if (wasBlocked && isApproved) {
      Get.offAllNamed(Routes.BOTTOM_NAV);
      return;
    }

    if (!quiet && isApproved) {
      AppConfig.showSuccess(
        title: 'Account Approved!'.tr,
        message: 'Welcome to the GO JATRA Captain Dashboard.'.tr,
      );
    }
  }

  void applyProgress(Map<String, dynamic>? progress) {
    if (progress == null) return;

    kycStatus.value = (progress['kyc_status']?.toString().isNotEmpty ?? false)
        ? progress['kyc_status'].toString()
        : 'pending_approval';
    rejectionReason.value = progress['rejection_reason']?.toString() ?? '';
    blockReason.value = progress['block_reason']?.toString() ?? '';
    completionPercent.value =
        int.tryParse('${progress['completion_percent'] ?? 0}') ?? 0;

    final missing = progress['missing_items'];
    if (missing is List) {
      missingItems.assignAll(missing.map((e) => e.toString()));
    }
  }

  void goToDashboard() {
    HapticFeedback.mediumImpact();
    if (!isApproved) {
      AppConfig.showInfo(
        title: 'Approval Pending'.tr,
        message: 'The Captain Dashboard unlocks after admin approves your KYC.'.tr,
      );
      return;
    }
    Get.offAllNamed(Routes.BOTTOM_NAV);
  }

  void openKycSubmission() {
    HapticFeedback.selectionClick();
    Get.offAllNamed(Routes.KYC_SUBMISSION);
  }

  Future<void> refreshStatus() async {
    HapticFeedback.selectionClick();
    await loadStatus();
  }
}
