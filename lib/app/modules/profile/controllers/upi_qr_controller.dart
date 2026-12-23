import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';

class UpiQrController extends GetxController {
  final isLoading = true.obs;
  final isSaving = false.obs;
  final qrUrl = ''.obs;
  final localFilePath = ''.obs;
  final upiIdController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    loadUpiQr();
  }

  @override
  void onClose() {
    upiIdController.dispose();
    super.onClose();
  }

  Future<void> loadUpiQr() async {
    isLoading.value = true;
    try {
      final api = RiderApiService.instance;
      if (api.authToken == null || api.authToken!.isEmpty) {
        isLoading.value = false;
        return;
      }
      final res = await http
          .get(
            Uri.parse('${api.baseUrl}/app/api/rider/profile/upi_qr'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer ${api.authToken}',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (res.body.trimLeft().startsWith('{')) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final data = decoded['data'] as Map<String, dynamic>?;
          upiIdController.text = (data?['upi_id'] ?? '').toString();
          qrUrl.value = (data?['upi_qr_url'] ?? '').toString();
        }
      }
    } catch (_) {}
    isLoading.value = false;
  }

  Future<void> pickQrImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1000,
    );
    if (picked != null) {
      localFilePath.value = picked.path;
    }
  }

  Future<void> saveUpiQr() async {
    if (isSaving.value) return;
    final upiId = upiIdController.text.trim();
    if (localFilePath.value.isEmpty && upiId.isEmpty && qrUrl.value.isEmpty) {
      AppConfig.showError(
        title: 'QR or UPI ID Required'.tr,
        message: 'Upload your UPI QR image or enter your UPI ID.'.tr,
      );
      return;
    }

    isSaving.value = true;
    try {
      final api = RiderApiService.instance;
      final uri = Uri.parse('${api.baseUrl}/app/api/rider/profile/upi_qr');
      http.Response response;
      if (localFilePath.value.isNotEmpty) {
        final req = http.MultipartRequest('POST', uri);
        req.headers['Authorization'] = 'Bearer ${api.authToken}';
        req.headers['Accept'] = 'application/json';
        if (upiId.isNotEmpty) req.fields['upi_id'] = upiId;
        req.files.add(await http.MultipartFile.fromPath('qr', localFilePath.value));
        final streamed = await req.send().timeout(const Duration(seconds: 25));
        response = await http.Response.fromStream(streamed);
      } else {
        response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer ${api.authToken}',
              },
              body: jsonEncode({'upi_id': upiId}),
            )
            .timeout(const Duration(seconds: 15));
      }

      if (response.body.trimLeft().startsWith('{')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final data = decoded['data'] as Map<String, dynamic>?;
          qrUrl.value = (data?['upi_qr_url'] ?? qrUrl.value).toString();
          localFilePath.value = '';
          AppConfig.showSuccess(
            title: 'UPI QR Saved'.tr,
            message: 'Customers can now pay directly via your UPI QR.'.tr,
          );
          return;
        }
        AppConfig.showError(
          title: 'Upload Failed'.tr,
          message: (decoded['message'] ?? 'Could not save UPI QR.').toString(),
        );
      }
    } catch (_) {
      AppConfig.showError(
        title: 'Network Error'.tr,
        message: 'Could not reach server. Please try again.'.tr,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
