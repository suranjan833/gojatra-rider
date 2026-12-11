import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../data/services/session_store.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;
  final statusText = 'Restoring your Captain account...'.tr.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resumeSession());
  }

  Future<void> _resumeSession() async {
    if (!SessionStore.hasSession ||
        _api.authToken == null ||
        _api.authToken!.isEmpty) {
      Get.offAllNamed(Routes.LOGIN);
      return;
    }

    final res = await _api.getKycStatus();

    if (!res.success) {
      if (res.statusCode == 401) {
        _api.clearSession();
        AppConfig.showWarning(
          title: 'Session Expired'.tr,
          message: 'Please login again with your mobile number.'.tr,
        );
        Get.offAllNamed(Routes.LOGIN);
        return;
      }
      // Keep the saved session on network errors and let the KYC status page
      // retry when the connection is back.
      Get.offAllNamed(Routes.ONBOARDING);
      return;
    }

    final data = res.data ?? <String, dynamic>{};
    _routeFor(
      status: (data['kyc_status'] ?? '').toString(),
      nextStep: (data['next_step'] ?? '').toString(),
    );
  }

  void _routeFor({required String status, required String nextStep}) {
    switch (nextStep) {
      case 'dashboard':
        Get.offAllNamed(Routes.BOTTOM_NAV);
        return;
      case 'kyc_submission':
      case 'rejected':
        Get.offAllNamed(Routes.KYC_SUBMISSION);
        return;
      case 'pending_approval':
      case 'blocked':
        Get.offAllNamed(Routes.ONBOARDING);
        return;
      case 'signup':
        Get.offAllNamed(Routes.LOGIN);
        return;
    }

    switch (status) {
      case 'approved':
        Get.offAllNamed(Routes.BOTTOM_NAV);
        return;
      case 'incomplete':
      case 'rejected':
        Get.offAllNamed(Routes.KYC_SUBMISSION);
        return;
      default:
        Get.offAllNamed(Routes.ONBOARDING);
    }
  }
}
