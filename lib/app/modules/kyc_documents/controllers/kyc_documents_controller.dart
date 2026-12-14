import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/document_compliance_model.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

class KycDocumentsController extends GetxController {
  final documentsList = <DocumentComplianceItem>[].obs;
  final learningModulesList = <LearningModuleItem>[].obs;
  final isUploading = false.obs;
  final uploadingDocId = ''.obs;
  final kycStatus = 'pending_approval'.obs;
  final rejectionReason = ''.obs;

  final ImagePicker _picker = ImagePicker();
  Future<String?> Function(ImageSource source)? imagePickerOverride;

  bool get needsResubmission =>
      kycStatus.value == 'rejected' || kycStatus.value == 'incomplete';

  bool get allRequiredUploaded =>
      documentsList.isNotEmpty &&
      documentsList.every(
        (d) => d.isUploaded && d.status != DocumentStatus.actionRequired,
      );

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

    kycStatus.value = (res.data!['kyc_status'] ?? 'pending_approval').toString();
    rejectionReason.value = (res.data!['rejection_reason'] ?? '').toString();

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

  Future<String?> _pickImageSafely(ImageSource source) async {
    if (imagePickerOverride != null) {
      return imagePickerOverride!(source);
    }
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      return picked?.path;
    } on MissingPluginException {
      return 'simulated_capture.jpg';
    } catch (_) {
      return null;
    }
  }

  Future<void> uploadDocument(
    String docId, {
    ImageSource source = ImageSource.gallery,
  }) async {
    final doc = documentsList.firstWhereOrNull((d) => d.id == docId);

    if (docId == 'dl' || docId == 'rc') {
      final result = await Get.toNamed<Map<String, dynamic>>(
        Routes.KYC_DOCUMENT_UPLOAD,
        arguments: <String, dynamic>{
          'id': docId,
          'title': doc?.title ?? docId.toUpperCase(),
          'subtitle': doc?.description ?? '',
          'front_path': doc?.frontPath ?? '',
          'back_path': doc?.backPath ?? '',
        },
      );
      if (result != null) {
        await loadComplianceData();
      }
      return;
    }

    final path = await _pickImageSafely(source);
    if (path == null) return;

    isUploading.value = true;
    uploadingDocId.value = docId;
    final res = await RiderApiService.instance.uploadKycDocument(
      type: docId,
      docLabel: doc?.title,
      filePath: path,
    );
    isUploading.value = false;
    uploadingDocId.value = '';

    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed'.tr, message: res.message);
      return;
    }

    await loadComplianceData();
    AppConfig.showSuccess(
      title: 'Document Submitted'.tr,
      message: 'Document uploaded for admin verification.'.tr,
    );
  }

  Future<void> submitForReview() async {
    isUploading.value = true;
    final res = await RiderApiService.instance.submitKyc();
    isUploading.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Submit Failed'.tr, message: res.message);
      return;
    }

    await loadComplianceData();
    AppConfig.showSuccess(
      title: 'KYC Submitted'.tr,
      message: 'Documents submitted for admin review.'.tr,
    );
  }

  Future<void> simulateDocumentUpload(String docId) => uploadDocument(docId);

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
