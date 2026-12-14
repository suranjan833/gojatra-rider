import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/kyc_image_viewer.dart';

class KycDocRequirement {
  final String id;
  final String title;
  final String subtitle;
  final RxBool isUploaded;
  final RxBool isRejected;
  final RxBool isApproved;
  final RxString rejectionReason;
  final RxString frontPath;
  final RxString backPath;
  final RxString filePath;

  KycDocRequirement({
    required this.id,
    required this.title,
    required this.subtitle,
    bool uploaded = false,
    bool rejected = false,
    bool approved = false,
    String reason = '',
    String frontPath = '',
    String backPath = '',
    String filePath = '',
  })  : isUploaded = uploaded.obs,
        isRejected = rejected.obs,
        isApproved = approved.obs,
        rejectionReason = reason.obs,
        frontPath = frontPath.obs,
        backPath = backPath.obs,
        filePath = filePath.obs;

  bool get hasBothSides => frontPath.value.isNotEmpty && backPath.value.isNotEmpty;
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
  final selfiePath = ''.obs;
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
      title: 'Driving Licence'.tr,
      subtitle: 'Clear photo of front & back with valid expiry'.tr,
    ),
    KycDocRequirement(
      id: 'rc',
      title: 'Vehicle Registration (RC)'.tr,
      subtitle: 'Valid RC matching your vehicle plate number'.tr,
    ),
    KycDocRequirement(
      id: 'id_proof',
      title: 'Aadhaar / PAN Card'.tr,
      subtitle: 'Government-issued identity verification'.tr,
    ),
    KycDocRequirement(
      id: 'insurance',
      title: 'Vehicle Insurance'.tr,
      subtitle: 'Active third-party or comprehensive policy'.tr,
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
    final selfieRemote =
        (progress['selfie_path'] ?? progress['selfie_url'] ?? '').toString();
    if (!isSelfieCaptured.value) {
      selfiePath.value = '';
    } else if (selfiePath.value.isEmpty && selfieRemote.isNotEmpty) {
      selfiePath.value = selfieRemote;
    }

    final reqMap = progress['required_docs'];
    if (reqMap is Map<String, dynamic>) {
      for (final doc in requiredDocs) {
        final info = reqMap[doc.id];
        if (info is Map<String, dynamic>) {
          final status = info['status']?.toString() ?? 'missing';
          final uploaded = info['uploaded'] == true;
          final docReason = info['rejection_reason']?.toString() ?? '';

          doc.isRejected.value = status == 'rejected';
          doc.isApproved.value = status == 'approved';
          doc.rejectionReason.value = docReason;
          doc.isUploaded.value = uploaded && status != 'rejected';

          if (!uploaded) {
            doc.frontPath.value = '';
            doc.backPath.value = '';
            doc.filePath.value = '';
          } else {
            final front = (info['front_path'] ?? info['front_url'] ?? '')
                .toString();
            final back =
                (info['back_path'] ?? info['back_url'] ?? '').toString();
            final single =
                (info['file_path'] ?? info['file_url'] ?? '').toString();
            if (front.isNotEmpty) doc.frontPath.value = front;
            if (back.isNotEmpty) doc.backPath.value = back;
            if (single.isNotEmpty) doc.filePath.value = single;
          }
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
        title: 'Selfie Cancelled'.tr,
        message: 'Please capture a clear selfie to continue.'.tr,
      );
      return;
    }

    uploadingDocId.value = 'selfie';
    final res = await _api.uploadKycDocument(type: 'selfie', filePath: path);
    uploadingDocId.value = '';

    if (!res.success) {
      AppConfig.showError(title: 'Selfie Upload Failed'.tr, message: res.message);
      return;
    }

    isSelfieCaptured.value = true;
    selfiePath.value = path;
    AppConfig.showSuccess(
      title: 'Selfie Verified'.tr,
      message: 'Live Captain selfie uploaded successfully.'.tr,
    );
  }

  void retakeSelfie() {
    HapticFeedback.selectionClick();
    isSelfieCaptured.value = false;
    selfiePath.value = '';
  }

  void previewSelfie() {
    if (selfiePath.value.isEmpty) {
      AppConfig.showInfo(
        title: 'Preview Unavailable'.tr,
        message: 'This selfie was uploaded earlier. Retake it to preview.'.tr,
      );
      return;
    }
    KycImageViewer.show(
      imagePath: selfiePath.value,
      title: 'Live Captain Selfie'.tr,
    );
  }

  /// Driving Licence and RC capture both sides on a dedicated page.
  Future<void> openDocumentUpload(String docId) async {
    final doc = requiredDocs.firstWhereOrNull((d) => d.id == docId);
    if (doc == null) return;

    HapticFeedback.selectionClick();
    final result = await Get.toNamed<Map<String, dynamic>>(
      Routes.KYC_DOCUMENT_UPLOAD,
      arguments: <String, dynamic>{
        'id': doc.id,
        'title': doc.title,
        'subtitle': doc.subtitle,
        'front_path': doc.frontPath.value,
        'back_path': doc.backPath.value,
      },
    );
    if (result == null) return;

    doc.frontPath.value = (result['front_path'] ?? '').toString();
    doc.backPath.value = (result['back_path'] ?? '').toString();
    doc.isUploaded.value = true;
    doc.isRejected.value = false;
    doc.isApproved.value = false;
    doc.rejectionReason.value = '';
  }

  Future<void> uploadDocument(String docId, {ImageSource? source}) async {
    HapticFeedback.selectionClick();
    final doc = requiredDocs.firstWhereOrNull((d) => d.id == docId);
    if (doc == null) return;

    final pickedSource = source ?? ImageSource.gallery;
    final path = await _pickImageSafely(pickedSource);
    if (path == null) return;

    uploadingDocId.value = docId;
    final res = await _api.uploadKycDocument(
      type: docId,
      docLabel: doc.title,
      filePath: path,
    );
    uploadingDocId.value = '';

    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed'.tr, message: res.message);
      return;
    }

    doc.isRejected.value = false;
    doc.isApproved.value = false;
    doc.rejectionReason.value = '';
    doc.isUploaded.value = true;
    doc.filePath.value = path;
    AppConfig.showSuccess(
      title: 'Document Attached'.tr,
      message: '@doc uploaded for KYC review.'.trParams({'doc': doc.title}),
    );
  }

  Future<void> pickOtherImage({
    required ImageSource source,
    String label = 'Other Document',
  }) async {
    HapticFeedback.selectionClick();
    final cleanLabel =
        label.trim().isEmpty ? 'Other Document'.tr : label.trim();
    final path = await _pickImageSafely(source);
    if (path == null) {
      AppConfig.showError(
        title: 'Image Picker Error'.tr,
        message: 'Could not pick image. Please try again.'.tr,
      );
      return;
    }

    final res = await _api.uploadKycDocument(
      type: 'other',
      docLabel: cleanLabel,
      filePath: path,
    );
    if (!res.success) {
      AppConfig.showError(title: 'Upload Failed'.tr, message: res.message);
      return;
    }

    addSimulatedOtherImage(cleanLabel, path == 'simulated_capture.jpg' ? null : path);
  }

  void addSimulatedOtherImage([String label = 'Other Document', String? path]) {
    final cleanLabel =
        label.trim().isEmpty ? 'Other Document'.tr : label.trim();
    otherImages.add(
      OtherKycImageItem(
        id: 'other_${DateTime.now().microsecondsSinceEpoch}',
        label: cleanLabel,
        imagePath: path,
      ),
    );
    AppConfig.showSuccess(
      title: 'Image Added'.tr,
      message: '@label added to Others.'.trParams({'label': cleanLabel}),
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
        title: 'Selfie Required'.tr,
        message: 'Please capture your live Captain selfie before submitting KYC.'.tr,
      );
      return;
    }
    if (!allDocsUploaded) {
      AppConfig.showError(
        title: 'Documents Incomplete'.tr,
        message: 'Please upload all 4 required KYC documents.'.tr,
      );
      return;
    }

    isSubmitting.value = true;
    final res = await _api.submitKyc();
    isSubmitting.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Submission Failed'.tr, message: res.message);
      return;
    }

    AppConfig.showSuccess(
      title: 'KYC Submitted'.tr,
      message:
          'Onboarding in progress. Admin will review your documents shortly.'
              .tr,
    );
    Get.offAllNamed(Routes.ONBOARDING);
  }
}
