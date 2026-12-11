import 'package:get/get.dart';

import '../controllers/kyc_document_upload_controller.dart';

class KycDocumentUploadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KycDocumentUploadController>(
      () => KycDocumentUploadController(),
    );
  }
}
