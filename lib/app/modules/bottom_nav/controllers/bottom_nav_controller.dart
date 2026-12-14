import 'package:get/get.dart';

import '../../../data/services/rider_api_service.dart';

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
    }
  }

  void _checkAccountStatus() {
    final api = RiderApiService.instance;
    if (api.authToken != null && api.authToken!.isNotEmpty) {
      api.getKycStatus();
    }
  }
}
