import 'package:get/get.dart';

import '../../../data/services/rider_api_service.dart';
import '../../earnings/controllers/earnings_controller.dart';

class BottomNavController extends GetxController {
  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _checkAccountStatus();
  }

  void changeTab(int index) {
    if (index >= 0 && index <= 3) {
      currentIndex.value = index;
      _checkAccountStatus();
      if (index == 1 && Get.isRegistered<EarningsController>()) {
        Get.find<EarningsController>().fetchEarnings();
      }
    }
  }

  void _checkAccountStatus() {
    final api = RiderApiService.instance;
    if (api.authToken != null && api.authToken!.isNotEmpty) {
      api.getKycStatus();
    }
  }
}
