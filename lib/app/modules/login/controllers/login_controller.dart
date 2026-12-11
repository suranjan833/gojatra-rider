import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/captain_profile_model.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

enum AuthStep {
  phoneEntry,
  otpVerify,
  signUpForm,
}

class LoginController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final currentStep = AuthStep.phoneEntry.obs;
  final phoneNumber = ''.obs;
  final otpCode = ''.obs;
  final isLoading = false.obs;

  // Mandatory Sign Up fields
  final fullNameController = TextEditingController();
  final dobController = TextEditingController();
  final emergencyPhoneController = TextEditingController();
  final vehicleRegController = TextEditingController();
  final selectedVehicleType = VehicleServiceType.bike.obs;
  final selectedVehicleSlug = ''.obs;
  final isLoadingCategories = false.obs;
  final vehicleCategories = <VehicleCategoryItem>[].obs;

  final phoneTextController = TextEditingController();
  final otpTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadVehicleCategories();
  }

  Future<void> loadVehicleCategories() async {
    isLoadingCategories.value = true;
    final list = await _api.getVehicleCategories();
    isLoadingCategories.value = false;
    vehicleCategories.assignAll(list);
    final firstAvailable = list.firstWhereOrNull((c) => !c.isComingSoon);
    if (firstAvailable != null &&
        !list.any((c) => c.slug == selectedVehicleSlug.value && !c.isComingSoon)) {
      selectedVehicleSlug.value = firstAvailable.slug;
    }
  }

  @override
  void onClose() {
    phoneTextController.dispose();
    otpTextController.dispose();
    fullNameController.dispose();
    dobController.dispose();
    emergencyPhoneController.dispose();
    vehicleRegController.dispose();
    super.onClose();
  }

  Future<void> submitPhoneNumber() async {
    HapticFeedback.mediumImpact();
    final cleaned = phoneTextController.text.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 10) {
      AppConfig.showError(
        title: 'Invalid Number',
        message: 'Please enter a valid 10-digit mobile number.',
      );
      return;
    }

    phoneNumber.value = cleaned;
    isLoading.value = true;
    final res = await _api.checkRider(cleaned);
    isLoading.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Error', message: res.message);
      return;
    }

    final devOtp = res.data?['otp']?.toString() ?? '';
    currentStep.value = AuthStep.otpVerify;
    AppConfig.showSuccess(
      title: 'OTP Sent',
      message: devOtp.isNotEmpty
          ? 'Enter 4-digit Dev OTP: $devOtp'
          : 'Enter the 4-digit OTP sent to +91 $cleaned.',
    );
  }

  Future<void> verifyOtpAndLogin() async {
    HapticFeedback.mediumImpact();
    final otp = otpTextController.text.trim();
    if (otp.length != 4) {
      AppConfig.showError(
        title: 'Invalid OTP',
        message: 'Please enter the 4-digit verification code.',
      );
      return;
    }

    isLoading.value = true;
    final res = await _api.verifyOtp(phoneNumber.value, otp);
    isLoading.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Verification Failed', message: res.message);
      return;
    }

    final progress = res.data?['progress'] is Map<String, dynamic>
        ? res.data!['progress'] as Map<String, dynamic>
        : <String, dynamic>{};
    final nextStep = progress['next_step']?.toString() ?? 'signup';

    if (nextStep == 'blocked') {
      final reason = progress['block_reason']?.toString() ??
          'Your account has been blocked by admin.';
      AppConfig.showError(title: 'Account Blocked', message: reason);
      return;
    }

    if (nextStep == 'signup') {
      currentStep.value = AuthStep.signUpForm;
      AppConfig.showInfo(
        title: 'Complete Profile',
        message: 'Please fill all mandatory Captain & Vehicle details.',
      );
      return;
    }

    if (nextStep == 'kyc_submission' || nextStep == 'rejected') {
      final percent = progress['completion_percent'] ?? 0;
      if (nextStep == 'rejected') {
        final reason = progress['rejection_reason']?.toString() ??
            'Please re-upload rejected documents.';
        AppConfig.showWarning(title: 'KYC Rejected', message: reason);
      } else {
        AppConfig.showInfo(
          title: 'Resume KYC ($percent%)',
          message: 'Continue uploading your remaining KYC documents.',
        );
      }
      Get.offAllNamed(Routes.KYC_SUBMISSION);
      return;
    }

    if (nextStep == 'pending_approval') {
      AppConfig.showInfo(
        title: 'Onboarding in Progress',
        message: 'Your KYC is submitted and waiting for admin approval.',
      );
      Get.offAllNamed(Routes.ONBOARDING);
      return;
    }

    AppConfig.showSuccess(
      title: 'Login Successful',
      message: 'Welcome back to GO JATRA Captain!',
    );
    Get.offAllNamed(Routes.BOTTOM_NAV);
  }

  void selectVehicleType(VehicleServiceType type) {
    HapticFeedback.selectionClick();
    selectedVehicleType.value = type;
    selectedVehicleSlug.value = type.name;
  }

  void selectVehicleCategory(VehicleCategoryItem item) {
    HapticFeedback.selectionClick();
    if (item.isComingSoon) {
      AppConfig.showInfo(
        title: 'Coming Soon',
        message: '${item.name} is coming soon and cannot be selected yet.',
      );
      return;
    }
    selectedVehicleSlug.value = item.slug;
    final matched = VehicleServiceType.values
        .firstWhereOrNull((t) => t.name == item.slug);
    if (matched != null) {
      selectedVehicleType.value = matched;
    }
  }

  Future<void> submitSignUp() async {
    HapticFeedback.mediumImpact();
    final fullName = fullNameController.text.trim();
    final dob = dobController.text.trim();
    final emergency = emergencyPhoneController.text.replaceAll(RegExp(r'\D'), '');
    final vehicleReg = vehicleRegController.text.trim().toUpperCase();

    if (fullName.length < 2) {
      AppConfig.showError(
        title: 'Name Required',
        message: 'Please enter your full name as on your Driving Licence.',
      );
      return;
    }
    if (dob.isEmpty) {
      AppConfig.showError(
        title: 'Date of Birth Required',
        message: 'Please enter your Date of Birth (DD/MM/YYYY).',
      );
      return;
    }
    if (emergency.length != 10) {
      AppConfig.showError(
        title: 'Emergency Contact Required',
        message: 'Please enter a valid 10-digit emergency contact number.',
      );
      return;
    }
    if (selectedVehicleSlug.value.isEmpty) {
      AppConfig.showError(
        title: 'Vehicle Category Required',
        message: 'Please select an available vehicle category.',
      );
      return;
    }
    if (vehicleReg.length < 4) {
      AppConfig.showError(
        title: 'Vehicle Number Required',
        message: 'Please enter your valid vehicle registration number.',
      );
      return;
    }

    isLoading.value = true;
    final res = await _api.registerProfile(
      fullName: fullName,
      dob: dob,
      emergencyContact: emergency,
      vehicleType: selectedVehicleSlug.value,
      vehicleNumber: vehicleReg,
    );
    isLoading.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Profile Error', message: res.message);
      return;
    }

    AppConfig.showSuccess(
      title: 'Profile Saved',
      message: 'Now submit your mandatory selfie & KYC documents.',
    );
    Get.toNamed(Routes.KYC_SUBMISSION);
  }

  void goBackToPhoneEntry() {
    HapticFeedback.selectionClick();
    currentStep.value = AuthStep.phoneEntry;
  }
}
