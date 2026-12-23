import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../data/services/rider_api_service.dart';

class InsuranceCoverageController extends GetxController {
  final isLoading = true.obs;
  final data = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    isLoading.value = true;
    try {
      final api = RiderApiService.instance;
      final headers = <String, String>{'Accept': 'application/json'};
      if (api.authToken != null && api.authToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${api.authToken}';
      }
      final res = await http
          .get(
            Uri.parse('${api.baseUrl}/app/api/rider/insurance/details'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));
      if (res.body.trimLeft().startsWith('{')) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final payload = decoded['data'];
          if (payload is Map<String, dynamic>) {
            data.assignAll(payload);
          }
        }
      }
    } catch (_) {}
    isLoading.value = false;
  }
}
