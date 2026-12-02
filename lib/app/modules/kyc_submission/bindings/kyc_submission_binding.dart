import 'package:get/get.dart';

import '../controllers/kyc_submission_controller.dart';

class KycSubmissionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KycSubmissionController>(() => KycSubmissionController());
  }
}
