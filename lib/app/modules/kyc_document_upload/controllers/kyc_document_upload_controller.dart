import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../../widgets/kyc_image_viewer.dart';

/// Handles a single two-sided KYC document (Driving Licence / RC):
/// pick, preview, replace and upload the front and back images.
class KycDocumentUploadController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;
  final ImagePicker _picker = ImagePicker();

  /// Test/simulator hook, mirrors [KycSubmissionController.imagePickerOverride].
  Future<String?> Function(ImageSource source)? imagePickerOverride;

  String docId = '';
  String docTitle = 'Document';
  String docSubtitle = '';

  final frontPath = ''.obs;
  final backPath = ''.obs;
  final isSubmitting = false.obs;

  bool get hasFront => frontPath.value.isNotEmpty;
  bool get hasBack => backPath.value.isNotEmpty;
  bool get canSubmit => hasFront && hasBack && !isSubmitting.value;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      docId = (args['id'] ?? '').toString();
      docTitle = (args['title'] ?? 'Document').toString();
      docSubtitle = (args['subtitle'] ?? '').toString();
      frontPath.value = (args['front_path'] ?? '').toString();
      backPath.value = (args['back_path'] ?? '').toString();
    }
  }

  RxString _slot(String side) => side == 'front' ? frontPath : backPath;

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

  Future<void> pickSide({
    required String side,
    required ImageSource source,
  }) async {
    HapticFeedback.selectionClick();
    final path = await _pickImageSafely(source);
    if (path == null) {
      AppConfig.showInfo(
        title: 'Selection Cancelled'.tr,
        message: 'No image was selected. Please try again.'.tr,
      );
      return;
    }
    _slot(side).value = path;
  }

  /// Used by tests and by the UI after a successful pick.
  void setSideImage(String side, String path) {
    _slot(side).value = path;
  }

  void removeSide(String side) {
    HapticFeedback.selectionClick();
    _slot(side).value = '';
  }

  void previewSide(String side) {
    final path = _slot(side).value;
    if (path.isEmpty) return;
    KycImageViewer.show(
      imagePath: path,
      title:
          '${docTitle.tr} — ${side == 'front' ? 'Front Side'.tr : 'Back Side'.tr}',
    );
  }

  Future<void> submitBothSides() async {
    HapticFeedback.mediumImpact();
    if (!hasFront || !hasBack) {
      AppConfig.showError(
        title: 'Front & Back Required'.tr,
        message: 'Please upload both the front and back images of your @doc.'
            .trParams({'doc': docTitle.tr}),
      );
      return;
    }

    isSubmitting.value = true;
    const sides = ['front', 'back'];

    for (final side in sides) {
      final res = await _api.uploadKycDocument(
        type: docId,
        side: side,
        docLabel: '$docTitle (${side == 'front' ? 'Front Side'.tr : 'Back Side'.tr})',
        filePath: _slot(side).value,
      );
      if (!res.success) {
        isSubmitting.value = false;
        AppConfig.showError(
          title: 'Upload Failed'.tr,
          message: res.message.isEmpty
              ? 'Could not upload the @side side. Please try again.'
                  .trParams({
                  'side': side == 'front' ? 'Front'.tr : 'Back'.tr,
                })
              : res.message,
        );
        return;
      }
    }

    isSubmitting.value = false;
    // Pop first: Get.back() only closes a snackbar if one is already open.
    Get.back(
      result: <String, dynamic>{
        'doc_id': docId,
        'front_path': frontPath.value,
        'back_path': backPath.value,
      },
    );
    AppConfig.showSuccess(
      title: '@doc Uploaded'.trParams({'doc': docTitle}),
      message: 'Front and back were submitted for verification.'.tr,
    );
  }
}
