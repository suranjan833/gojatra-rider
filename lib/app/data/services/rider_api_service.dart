import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class VehicleCategoryItem {
  final int id;
  final String name;
  final String slug;
  final String iconName;
  final double baseFare;
  final double perKmRate;
  final bool isComingSoon;

  const VehicleCategoryItem({
    required this.id,
    required this.name,
    required this.slug,
    this.iconName = 'motorbike',
    this.baseFare = 0,
    this.perKmRate = 0,
    this.isComingSoon = false,
  });

  factory VehicleCategoryItem.fromJson(Map<String, dynamic> json) {
    return VehicleCategoryItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'motorbike').toString(),
      baseFare: double.tryParse('${json['base_fare'] ?? 0}') ?? 0,
      perKmRate: double.tryParse('${json['per_km_rate'] ?? 0}') ?? 0,
      isComingSoon: json['is_coming_soon'] == true || json['is_coming_soon'] == 1,
    );
  }
}

class ApiResult {
  final bool success;
  final int statusCode;
  final String message;
  final Map<String, dynamic>? data;

  const ApiResult({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });
}

class RiderApiService {
  RiderApiService._();

  static final RiderApiService instance = RiderApiService._();

  String baseUrl = 'https://api.gojatra.in';
  http.Client client = http.Client();

  String? authToken;
  Map<String, dynamic>? latestProgress;

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (json) {
      headers['Content-Type'] = 'application/json';
    }
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  ApiResult _parseResponse(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final ok = decoded['success'] == true && res.statusCode < 400;
        final msg = (decoded['message'] ?? 'Request completed').toString();
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : null;
        return ApiResult(
          success: ok,
          statusCode: res.statusCode,
          message: msg,
          data: data,
        );
      }
    } catch (_) {}

    return ApiResult(
      success: false,
      statusCode: res.statusCode,
      message: 'Unexpected server response (${res.statusCode}).',
    );
  }

  Future<ApiResult> _postJson(String path, Map<String, dynamic> body) async {
    try {
      final res = await client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } catch (e) {
      return ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to reach server.',
      );
    }
  }

  Future<ApiResult> checkRider(String phone) async {
    final res = await _postJson('/app/api/rider/auth/check_rider', {
      'phone': phone,
    });
    if (res.success && res.data?['progress'] is Map<String, dynamic>) {
      latestProgress = res.data!['progress'] as Map<String, dynamic>;
    }
    return res;
  }

  Future<ApiResult> verifyOtp(String phone, String otp) async {
    final res = await _postJson('/app/api/rider/auth/verify_otp', {
      'phone': phone,
      'otp': otp,
    });
    if (res.success && res.data != null) {
      authToken = res.data!['token']?.toString();
      if (res.data!['progress'] is Map<String, dynamic>) {
        latestProgress = res.data!['progress'] as Map<String, dynamic>;
      }
    }
    return res;
  }

  Future<ApiResult> registerProfile({
    required String fullName,
    required String dob,
    required String emergencyContact,
    required String vehicleType,
    required String vehicleNumber,
  }) async {
    final res = await _postJson('/app/api/rider/auth/register_profile', {
      'full_name': fullName,
      'dob': dob,
      'emergency_contact': emergencyContact,
      'vehicle_type': vehicleType,
      'vehicle_number': vehicleNumber,
    });
    if (res.success && res.data?['progress'] is Map<String, dynamic>) {
      latestProgress = res.data!['progress'] as Map<String, dynamic>;
    }
    return res;
  }

  Future<ApiResult> uploadKycDocument({
    required String type,
    String? filePath,
    String? docLabel,
    String? docNumber,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/app/api/rider/kyc/upload');
      final hasLocalFile =
          filePath != null && filePath.isNotEmpty && File(filePath).existsSync();

      if (hasLocalFile) {
        final request = http.MultipartRequest('POST', uri);
        request.headers.addAll(_headers(json: false));
        request.fields['type'] = type;
        if (docLabel != null && docLabel.isNotEmpty) {
          request.fields['doc_label'] = docLabel;
        }
        if (docNumber != null && docNumber.isNotEmpty) {
          request.fields['doc_number'] = docNumber;
        }
        request.files.add(await http.MultipartFile.fromPath('file', filePath));

        final streamed =
            await client.send(request).timeout(const Duration(seconds: 25));
        final response = await http.Response.fromStream(streamed);
        final res = _parseResponse(response);
        if (res.success && res.data?['progress'] is Map<String, dynamic>) {
          latestProgress = res.data!['progress'] as Map<String, dynamic>;
        }
        return res;
      }

      // Fallback when testing without local file bytes (e.g. simulator/test)
      final res = await _postJson('/app/api/rider/kyc/upload', {
        'type': type,
        if (docLabel != null && docLabel.isNotEmpty) 'doc_label': docLabel,
        if (docNumber != null && docNumber.isNotEmpty) 'doc_number': docNumber,
        'file_url': filePath?.isNotEmpty == true
            ? filePath
            : 'uploads/riders/pending/$type.jpg',
      });
      if (res.success && res.data?['progress'] is Map<String, dynamic>) {
        latestProgress = res.data!['progress'] as Map<String, dynamic>;
      }
      return res;
    } catch (_) {
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Upload failed. Please check your connection.',
      );
    }
  }

  Future<ApiResult> getKycStatus({String? phone}) async {
    try {
      final query = (authToken == null && phone != null && phone.isNotEmpty)
          ? '?phone=$phone'
          : '';
      final res = await client
          .get(
            Uri.parse('$baseUrl/app/api/rider/kyc/status$query'),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      final parsed = _parseResponse(res);
      if (parsed.success && parsed.data != null) {
        latestProgress = parsed.data;
      }
      return parsed;
    } catch (_) {
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to fetch KYC status.',
      );
    }
  }

  Future<ApiResult> submitKyc() async {
    final res = await _postJson('/app/api/rider/kyc/submit', {});
    if (res.success && res.data?['progress'] is Map<String, dynamic>) {
      latestProgress = res.data!['progress'] as Map<String, dynamic>;
    }
    return res;
  }

  Future<ApiResult> getDashboard() async {
    try {
      final res = await client
          .get(
            Uri.parse('$baseUrl/app/api/rider/dashboard/home'),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } catch (_) {
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to fetch dashboard.',
      );
    }
  }

  Future<ApiResult> toggleDuty(bool isOnline) {
    return _postJson('/app/api/rider/dashboard/home', {
      'is_online': isOnline,
    });
  }

  Future<List<VehicleCategoryItem>> getVehicleCategories() async {
    try {
      final res = await client
          .get(
            Uri.parse('$baseUrl/app/api/vehicles/list'),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(VehicleCategoryItem.fromJson)
            .where((item) => item.slug.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  void clearSession() {
    authToken = null;
    latestProgress = null;
  }
}
