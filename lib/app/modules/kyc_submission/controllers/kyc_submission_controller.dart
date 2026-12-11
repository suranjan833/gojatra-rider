import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';

class KycDocRequirement {
  final String id;
  final String title;
  final String subtitle;
  final RxBool isUploaded;
  final RxBool isRejected;
  final RxString rejectionReason;

  KycDocRequirement({
    required this.id,
    required this.title,
    required this.subtitle,
    bool uploaded = false,
    bool rejected = false,
    String reason = '',
  })  : isUploaded = uploaded.obs,
        isRejected = rejected.obs,
        rejectionReason = reason.obs;
}

class OtherKycImageItem {
  final String id;
  final String label;
  final String? imagePath;

  const OtherKycImageItem({
    required this.id,
    required this.label,
    this.imagePath,
  });
}

class KycSubmissionController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final isSelfieCaptured = false.obs;
  final isSubmitting = false.obs;
  final uploadingDocId = ''.obs;
  final kycStatus = 'incomplete'.obs;
  final rejectionReason = ''.obs;
  final otherImages = <OtherKycImageItem>[].obs;

  final ImagePicker _picker = ImagePicker();
  Future<String?> Function(ImageSource source)? imagePickerOverride;

  final List<KycDocRequirement> requiredDocs = [
    KycDocRequirement(
      id: 'dl',
      title: 'Driving Licence',
      subtitle: 'Clear photo of front & back with valid expiry',
    ),
    KycDocRequirement(
      id: 'rc',
      title: 'Vehicle Registration (RC)',
      subtitle: 'Valid RC matching your vehicle plate number',
    ),
    KycDocRequirement(
      id: 'id_proof',
      title: 'Aadhaar / PAN Card',
      subtitle: 'Government-issued identity verification',
    ),
    KycDocRequirement(
      id: 'insurance',
      title: 'Vehicle Insurance',
      subtitle: 'Active third-party or comprehensive policy',
    ),
  ];

  bool get allDocsUploaded => requiredDocs.every((doc) => doc.isUploaded.value);

  bool get canSubmitKyc => isSelfieCaptured.value && allDocsUploaded;

  @override
  void onInit() {
    super.onInit();
    syncFromProgress(_api.latestProgress);
    if (_api.authToken != null && _api.authToken!.isNotEmpty) {
      refreshProgress();
    }
  }

  Future<void> refreshProgress() async {
    final res = await _api.getKycStatus();
    if (res.success && res.data != null) {
      syncFromProgress(res.data);
    }
  }

  void syncFromProgress(Map<String, dynamic>? progress) {
    if (progress == null) return;

    kycStatus.value = progress['kyc_status']?.toString() ?? 'incomplete';
    rejectionReason.value = progress['rejection_reason']?.toString() ?? '';
    isSelfieCaptured.value = progress['has_selfie'] == true;

    final reqMap = progress['required_docs'];
    if (reqMap is Map<String, dynamic>) {
      for (final doc in requiredDocs) {
        final info = reqMap[doc.id];
        if (info is Map<String, dynamic>) {
          final status = info['status']?.toString() ?? 'missing';
          final uploaded = info['uploaded'] == true;
          final docReason = info['rejection_reason']?.toString() ?? '';

          doc.isRejected.value = status == 'rejected';
          doc.rejectionReason.value = docReason;
          doc.isUploaded.value = uploaded && status != 'rejected';
        }
      }
    }

    final submittedDocs = progress['submitted_docs'];
    if (submittedDocs is List) {
      final others = <OtherKycImageItem>[];
      for (final item in submittedDocs) {
        if (item is Map<String, dynamic> && item['doc_type'] == 'other') {
          others.add(OtherKycImageItem(
            id: item['id'].toString(),
            label: (item['doc_label'] ?? 'Other Document').toString(),
            imagePath: item['file_path']?.toString(),
          ));
        }
      }
      otherImages.assignAll(others);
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

  Future<void> captureSelfie() async {
    HapticFeedback.mediumImpact();
    final path = await _pickImageSafely(ImageSource.camera);
    if (path == null) {
      AppConfig.showInfo(
        title: 'Selfie Cancelled',
        message: 'Please capture a clear selfie to continue.',
      );
      return;
    }

    uploadingDocId.value = 'selfie';
    final res = await _api.uploadKycDocument(type: 'selfie', filePath: path);
    uploadingDocId.value = '';

    if (!res.success) {
      AppConfig.showError(title: 'Selfie Upload Failed', message: res.message);
      return;
    }

    isSelfieCaptured.value = true;
    AppConfig.showSuccess(
      title: 'Selfie Verified',
      message: 'Live Captain selfie uploaded successfully.',
    );
  }

  void retakeSelfie() {
    HapticFeedback.selectionClick();
    isSelfieCaptured.value = false;
  }

  Future<void> uploadDocument(String docId) async {
    HapticFeedback.selectionClick();
    final doc = requiredDocs.firstWhereOrNull((d) => d.id == docId);
    if (doc == null) return;

    final path = await _pickImageSafely(ImageSource.gallery);
    if (path == null) return;

    uploadingDocId.value = docId;
    final res = await _api.uploadKycDocument(
      type: docId,
      docLabel: doc.title,
      filePath: path,
    );
    uploadingDocId.value = '';

    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed', message: res.message);
      return;
    }

    doc.isRejected.value = false;
    doc.rejectionReason.value = '';
    doc.isUploaded.value = true;
    AppConfig.showSuccess(
      title: 'Document Attached',
      message: '${doc.title} uploaded for KYC review.',
    );
  }

  Future<void> pickOtherImage({
    required ImageSource source,
    String label = 'Other Document',
  }) async {
    HapticFeedback.selectionClick();
    final cleanLabel =
        label.trim().isEmpty ? 'Other Document' : label.trim();
    final path = await _pickImageSafely(source);
    if (path == null) {
      AppConfig.showError(
        title: 'Image Picker Error',
        message: 'Could not pick image. Please try again.',
      );
      return;
    }

    final res = await _api.uploadKycDocument(
      type: 'other',
      docLabel: cleanLabel,
      filePath: path,
    );
    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed', message: res.message);
      return;
    }

    addSimulatedOtherImage(cleanLabel, path == 'simulated_capture.jpg' ? null : path);
  }

  void addSimulatedOtherImage([String label = 'Other Document', String? path]) {
    final cleanLabel = label.trim().isEmpty ? 'Other Document' : label.trim();
    otherImages.add(
      OtherKycImageItem(
        id: 'other_${DateTime.now().microsecondsSinceEpoch}',
        label: cleanLabel,
        imagePath: path,
      ),
    );
    AppConfig.showSuccess(
      title: 'Image Added',
      message: '$cleanLabel added to Others.',
    );
  }

  void removeOtherImage(String id) {
    HapticFeedback.selectionClick();
    otherImages.removeWhere((item) => item.id == id);
  }

  Future<void> submitKycAndContinue() async {
    HapticFeedback.mediumImpact();
    if (!isSelfieCaptured.value) {
      AppConfig.showError(
        title: 'Selfie Required',
        message: 'Please capture your live Captain selfie before submitting KYC.',
      );
      return;
    }
    if (!allDocsUploaded) {
      AppConfig.showError(
        title: 'Documents Incomplete',
        message: 'Please upload all 4 required KYC documents.',
      );
      return;
    }

    isSubmitting.value = true;
    final res = await _api.submitKyc();
    isSubmitting.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Submission Failed', message: res.message);
      return;
    }

    AppConfig.showSuccess(
      title: 'KYC Submitted',
      message: 'Onboarding in progress. Admin will review your documents shortly.',
    );
    Get.offAllNamed(Routes.ONBOARDING);
  }
}
