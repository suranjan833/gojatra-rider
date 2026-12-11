import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

class OnboardingSlide {
  final String badge;
  final String title;
  final String description;
  final String highlight;

  const OnboardingSlide({
    required this.badge,
    required this.title,
    required this.description,
    required this.highlight,
  });
}

class OnboardingController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final currentPage = 0.obs;
  final isCheckingStatus = false.obs;
  final kycStatus = 'pending_approval'.obs;
  final rejectionReason = ''.obs;
  final PageController pageController = PageController();

  final List<OnboardingSlide> slides = const [
    OnboardingSlide(
      badge: 'ONBOARDING IN PROGRESS',
      title: 'Welcome to\nGO JATRA Captain',
      description:
          'Your selfie and documents are queued for admin verification. You can enter the Captain Dashboard as soon as admin approves.',
      highlight: 'Safety before speed • 24/7 Captain Support',
    ),
    OnboardingSlide(
      badge: 'TRANSPARENT PAYOUTS',
      title: '100% Clear\nEarnings & Quests',
      description:
          'See upfront pickup distance, drop area, and estimated payout before swiping to accept. Withdraw directly via UPI or Bank.',
      highlight: 'Zero hidden deductions • Daily incentive quests',
    ),
    OnboardingSlide(
      badge: 'READY TO RIDE',
      title: 'Swipe to Accept\n& Drive Safely',
      description:
          'Use intentional swipe-to-accept controls, OTP ride verification, and one-tap Emergency SOS whenever you are on duty.',
      highlight: 'Pre-flight checks • Battery-friendly GPS',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final progress = _api.latestProgress;
    if (progress != null) {
      kycStatus.value = progress['kyc_status']?.toString() ?? 'pending_approval';
      rejectionReason.value = progress['rejection_reason']?.toString() ?? '';
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextOrFinish() {
    HapticFeedback.mediumImpact();
    if (currentPage.value < slides.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      finishOnboarding();
    }
  }

  Future<void> finishOnboarding() async {
    HapticFeedback.mediumImpact();

    if (_api.authToken == null || _api.authToken!.isEmpty) {
      Get.offAllNamed(Routes.BOTTOM_NAV);
      return;
    }

    isCheckingStatus.value = true;
    final res = await _api.getKycStatus();
    isCheckingStatus.value = false;

    if (!res.success || res.data == null) {
      AppConfig.showError(title: 'Status Check Failed', message: res.message);
      return;
    }

    final status = res.data!['kyc_status']?.toString() ?? 'pending_approval';
    final reason = res.data!['rejection_reason']?.toString() ?? '';
    final blockReason = res.data!['block_reason']?.toString() ?? '';
    kycStatus.value = status;
    rejectionReason.value = reason;

    if (status == 'approved') {
      AppConfig.showSuccess(
        title: 'Account Approved!',
        message: 'Welcome to GO JATRA Captain Dashboard.',
      );
      Get.offAllNamed(Routes.BOTTOM_NAV);
    } else if (status == 'rejected') {
      AppConfig.showError(
        title: 'Application Rejected',
        message: reason.isNotEmpty
            ? reason
            : 'Please update and re-submit your rejected documents.',
      );
      Get.offAllNamed(Routes.KYC_SUBMISSION);
    } else if (status == 'blocked') {
      AppConfig.showError(
        title: 'Account Blocked',
        message: blockReason.isNotEmpty ? blockReason : 'Contact support.',
      );
    } else {
      AppConfig.showInfo(
        title: 'Onboarding in Progress',
        message: 'Your documents are still under admin review.',
      );
    }
  }
}
