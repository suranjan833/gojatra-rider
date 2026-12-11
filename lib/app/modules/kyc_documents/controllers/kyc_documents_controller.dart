import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/document_compliance_model.dart';
import '../../../data/services/rider_api_service.dart';

class KycDocumentsController extends GetxController {
  final documentsList = <DocumentComplianceItem>[].obs;
  final learningModulesList = <LearningModuleItem>[].obs;
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      loadComplianceData();
    }
  }

  Future<void> loadComplianceData() async {
    final res = await RiderApiService.instance.getKycStatus();
    if (!res.success || res.data == null) return;

    final reqDocs = res.data!['required_docs'];
    if (reqDocs is Map<String, dynamic>) {
      final items = <DocumentComplianceItem>[];
      reqDocs.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          items.add(DocumentComplianceItem.fromJson(key, value));
        }
      });
      documentsList.assignAll(items);
    }
  }

  Future<void> simulateDocumentUpload(String docId) async {
    isUploading.value = true;
    final res = await RiderApiService.instance.uploadKycDocument(type: docId);
    isUploading.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed'.tr, message: res.message);
      return;
    }

    await loadComplianceData();
    AppConfig.showSuccess(
      title: 'Document Submitted'.tr,
      message: 'Document uploaded for verification.'.tr,
    );
  }

  void completeLearningQuiz(String moduleId) {
    final index = learningModulesList.indexWhere((m) => m.id == moduleId);
    if (index != -1) {
      final module = learningModulesList[index];
      learningModulesList[index] = LearningModuleItem(
        id: module.id,
        title: module.title,
        summary: module.summary,
        durationMinutes: module.durationMinutes,
        isCompleted: true,
        quizScorePercent: 100,
      );
      AppConfig.showSuccess(
        title: 'Quiz Passed 100%'.tr,
        message:
            'Module "@title" certified.'.trParams({'title': module.title}),
      );
    }
  }
}
