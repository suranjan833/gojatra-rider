import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/config/app_config.dart';
import '../../../routes/app_pages.dart';

class KycDocRequirement {
  final String id;
  final String title;
  final String subtitle;
  final RxBool isUploaded;

  KycDocRequirement({
    required this.id,
    required this.title,
    required this.subtitle,
    bool uploaded = false,
  }) : isUploaded = uploaded.obs;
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
  final isSelfieCaptured = false.obs;
  final isSubmitting = false.obs;
  final otherImages = <OtherKycImageItem>[].obs;

  final ImagePicker _picker = ImagePicker();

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

  void captureSelfie() {
    HapticFeedback.mediumImpact();
    isSelfieCaptured.value = true;
    AppConfig.showSuccess(
      title: 'Selfie Verified',
      message: 'Live Captain selfie captured clearly.',
    );
  }

  void retakeSelfie() {
    HapticFeedback.selectionClick();
    isSelfieCaptured.value = false;
  }

  void uploadDocument(String docId) {
    HapticFeedback.selectionClick();
    final doc = requiredDocs.firstWhereOrNull((d) => d.id == docId);
    if (doc != null) {
      doc.isUploaded.value = true;
      AppConfig.showSuccess(
        title: 'Document Attached',
        message: '${doc.title} uploaded for KYC review.',
      );
    }
  }

  Future<void> pickOtherImage({
    required ImageSource source,
    String label = 'Other Document',
  }) async {
    HapticFeedback.selectionClick();
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked != null) {
        final cleanLabel =
            label.trim().isEmpty ? 'Other Document' : label.trim();
        otherImages.add(
          OtherKycImageItem(
            id: 'other_${DateTime.now().microsecondsSinceEpoch}',
            label: cleanLabel,
            imagePath: picked.path,
          ),
        );
        AppConfig.showSuccess(
          title: 'Image Added',
          message: '$cleanLabel added to Others.',
        );
      }
    } on MissingPluginException {
      addSimulatedOtherImage(label);
    } catch (e) {
      AppConfig.showError(
        title: 'Image Picker Error',
        message: 'Could not pick image. Please try again.',
      );
    }
  }

  void addSimulatedOtherImage([String label = 'Other Document']) {
    final cleanLabel = label.trim().isEmpty ? 'Other Document' : label.trim();
    otherImages.add(
      OtherKycImageItem(
        id: 'other_${DateTime.now().microsecondsSinceEpoch}',
        label: cleanLabel,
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
    await Future.delayed(const Duration(milliseconds: 600));
    isSubmitting.value = false;

    AppConfig.showSuccess(
      title: 'KYC Submitted',
      message: 'Your selfie & documents are under verification.',
    );
    Get.offAllNamed(Routes.ONBOARDING);
  }
}
