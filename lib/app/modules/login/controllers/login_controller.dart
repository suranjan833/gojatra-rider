import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/captain_profile_model.dart';
import '../../../routes/app_pages.dart';

enum AuthStep {
  phoneEntry,
  otpVerify,
  signUpForm,
}

class LoginController extends GetxController {
  static const String registeredCaptainNumber = '8334001120';

  final currentStep = AuthStep.phoneEntry.obs;
  final phoneNumber = ''.obs;
  final otpCode = ''.obs;
  final isLoading = false.obs;

  // Sign up fields
  final fullNameController = TextEditingController();
  final dobController = TextEditingController();
  final emergencyPhoneController = TextEditingController();
  final vehicleRegController = TextEditingController();
  final selectedVehicleType = VehicleServiceType.bike.obs;

  final phoneTextController = TextEditingController();
  final otpTextController = TextEditingController();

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

  void submitPhoneNumber() {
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

    if (cleaned == registeredCaptainNumber) {
      // Existing registered Captain -> OTP verification
      currentStep.value = AuthStep.otpVerify;
      AppConfig.showSuccess(
        title: 'OTP Sent',
        message: 'Welcome back Captain! Enter 4-digit OTP (e.g. 1234) to login.',
      );
    } else {
      // Any other number -> Sign Up Screen
      currentStep.value = AuthStep.signUpForm;
      AppConfig.showInfo(
        title: 'New Captain Registration',
        message: 'Number not registered. Please complete your Captain Sign Up.',
      );
    }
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
    await Future.delayed(const Duration(milliseconds: 500));
    isLoading.value = false;

    AppConfig.showSuccess(
      title: 'Login Successful',
      message: 'Welcome back to GO JATRA Captain!',
    );
    Get.offAllNamed(Routes.BOTTOM_NAV);
  }

  void selectVehicleType(VehicleServiceType type) {
    HapticFeedback.selectionClick();
    selectedVehicleType.value = type;
  }

  void submitSignUp() {
    HapticFeedback.mediumImpact();
    if (fullNameController.text.trim().isEmpty) {
      AppConfig.showError(
        title: 'Name Required',
        message: 'Please enter your full name as on your Driving Licence.',
      );
      return;
    }
    if (vehicleRegController.text.trim().isEmpty) {
      AppConfig.showError(
        title: 'Vehicle Number Required',
        message: 'Please enter your vehicle registration number.',
      );
      return;
    }

    AppConfig.showSuccess(
      title: 'Profile Created',
      message: 'Now submit your KYC documents and live selfie to continue.',
    );
    Get.toNamed(Routes.KYC_SUBMISSION);
  }

  void goBackToPhoneEntry() {
    HapticFeedback.selectionClick();
    currentStep.value = AuthStep.phoneEntry;
  }
}
