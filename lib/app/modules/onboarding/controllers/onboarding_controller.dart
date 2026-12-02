import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
  final currentPage = 0.obs;
  final PageController pageController = PageController();

  final List<OnboardingSlide> slides = const [
    OnboardingSlide(
      badge: 'KYC SUBMITTED',
      title: 'Welcome to\nGO JATRA Captain',
      description:
          'Your selfie and documents are queued for fast-track verification. Learn how to maximize your daily rides safely.',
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

  void finishOnboarding() {
    HapticFeedback.mediumImpact();
    Get.offAllNamed(Routes.BOTTOM_NAV);
  }
}
