import 'package:get/get.dart';
import '../../../data/config/app_config.dart';
import '../../../data/localization/app_localization.dart';
import '../../../data/models/captain_profile_model.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  final captainProfile = CaptainProfile.empty().obs;

  // Preferences
  final isBikeEnabled = true.obs;
  final isAutoEnabled = false.obs;
  final isCabEnabled = false.obs;
  final isParcelEnabled = true.obs;
  final selectedNavigation = 'Google Maps'.obs;
  final selectedLanguage = 'English'.obs;
  final rideAlertSound = true.obs;
  final highPriorityPush = true.obs;

  @override
  void onInit() {
    super.onInit();
    selectedLanguage.value =
        AppLocale.nativeNames[AppLocale.currentCode] ?? 'English';
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      fetchProfile();
    }
  }

  Future<void> fetchProfile() async {
    final res = await RiderApiService.instance.getDashboard();
    if (res.success && res.data != null) {
      final profileJson = res.data!['profile'] as Map<String, dynamic>?;
      if (profileJson != null) {
        captainProfile.value = CaptainProfile.fromJson(profileJson);
      }
    }
  }

  void toggleServiceType(String service, bool value) {
    if (service == 'bike') isBikeEnabled.value = value;
    if (service == 'auto') isAutoEnabled.value = value;
    if (service == 'cab') isCabEnabled.value = value;
    if (service == 'parcel') isParcelEnabled.value = value;
  }

  void setNavigationApp(String app) {
    selectedNavigation.value = app;
    AppConfig.showInfo(
      title: 'Navigation Updated'.tr,
      message: 'Primary navigation app set to @app'.trParams({'app': app}),
    );
  }

  void setLanguageCode(String code) {
    AppLocale.change(code);
    selectedLanguage.value = AppLocale.nativeNames[code] ?? code;
    AppConfig.showInfo(
      title: 'Language Updated'.tr,
      message: selectedLanguage.value,
    );
  }

  /// Backwards-compatible entry point used by the language picker/tests.
  void setLanguage(String lang) {
    final match = AppLocale.nativeNames.entries
        .where((entry) => lang.startsWith(entry.value))
        .toList();
    if (match.isNotEmpty) {
      AppLocale.change(match.first.key);
    }
    selectedLanguage.value = lang;
    AppConfig.showInfo(title: 'Language Updated'.tr, message: lang);
  }

  void openDocuments() {
    Get.toNamed(Routes.KYC_DOCUMENTS);
  }

  void openSafetyCentre() {
    Get.toNamed(Routes.SAFETY_CENTRE);
  }

  void logout() {
    RiderApiService.instance.clearSession();
    AppConfig.showWarning(title: 'Logged Out'.tr, message: 'Captain session ended safely.'.tr);
    Get.offAllNamed(Routes.LOGIN);
  }
}
