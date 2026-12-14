import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../routes/app_pages.dart';
import 'session_store.dart';

class VehicleCategoryItem {
  final int id;
  final String name;
  final String slug;
  final String description;
  final String iconName;
  final bool isComingSoon;

  const VehicleCategoryItem({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
    this.iconName = 'motorbike',
    this.isComingSoon = false,
  });

  factory VehicleCategoryItem.fromJson(Map<String, dynamic> json) {
    return VehicleCategoryItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      iconName: (json['icon'] ?? json['icon_name'] ?? '').toString(),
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
  bool _isRedirectingToSuspended = false;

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

  static const String _ansiYellow = '\x1B[33m';
  static const String _ansiReset = '\x1B[0m';

  void _log(String message) {
    if (kDebugMode) {
      // Yellow so API request/response lines stand out in the console log.
      debugPrint('$_ansiYellow[RiderAPI] $message$_ansiReset');
    }
  }

  ApiResult _parseResponse(http.Response res, {String? endpoint}) {
    final api = (endpoint == null || endpoint.isEmpty) ? '' : '$endpoint ';
    _log('RES ${res.statusCode} $api-> ${res.body}');
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final ok = decoded['success'] == true && res.statusCode < 400;
        final msg = (decoded['message'] ?? 'Request completed').toString();
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : null;
        _handleSuspendedIfNeeded(
          statusCode: res.statusCode,
          message: msg,
          data: data,
        );
        return ApiResult(
          success: ok,
          statusCode: res.statusCode,
          message: msg,
          data: data,
        );
      }
    } catch (e) {
      _log('JSON parse error on ${endpoint ?? ''}: $e');
    }

    return ApiResult(
      success: false,
      statusCode: res.statusCode,
      message: 'Unexpected server response (${res.statusCode}).',
    );
  }

  void _handleSuspendedIfNeeded({
    required int statusCode,
    required String message,
    Map<String, dynamic>? data,
  }) {
    final lowerMsg = message.toLowerCase();
    final isSuspendedMsg = statusCode == 403 &&
        (lowerMsg.contains('suspend') || lowerMsg.contains('blocked'));
    final isSuspendedData = data != null &&
        (data['account_status'] == 'suspended' ||
            data['kyc_status'] == 'blocked' ||
            data['next_step'] == 'blocked');

    if (!isSuspendedMsg && !isSuspendedData) {
      if (data != null &&
          data['kyc_status'] == 'approved' &&
          data['account_status'] != 'suspended') {
        _isRedirectingToSuspended = false;
      }
      return;
    }

    latestProgress = <String, dynamic>{
      ...?latestProgress,
      ...?data,
      'kyc_status': 'blocked',
      'next_step': 'blocked',
      'account_status': 'suspended',
      if ((data?['block_reason'] == null ||
              data!['block_reason'].toString().isEmpty) &&
          message.isNotEmpty)
        'block_reason': message,
    };

    if (_isRedirectingToSuspended) return;
    if (Get.key.currentState == null) return;
    final current = Get.currentRoute;
    if (current == Routes.ONBOARDING ||
        current == Routes.SPLASH ||
        current == Routes.LOGIN) {
      return;
    }

    _isRedirectingToSuspended = true;
    Future.microtask(() {
      _isRedirectingToSuspended = false;
      if (Get.currentRoute != Routes.ONBOARDING) {
        Get.offAllNamed(Routes.ONBOARDING);
      }
    });
  }

  Future<ApiResult> _postJson(String path, Map<String, dynamic> body) async {
    _log('POST $baseUrl$path | body=${jsonEncode(body)}');
    try {
      final res = await client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: _headers(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      _log('POST ERROR $path -> $e');
      return const ApiResult(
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
      final token = res.data!['token']?.toString() ?? '';
      authToken = token;
      if (token.isNotEmpty) {
        SessionStore.saveSession(token: token, phone: phone);
      }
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
    String? side,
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
        if (side != null && side.isNotEmpty) {
          request.fields['side'] = side;
        }
        request.files.add(await http.MultipartFile.fromPath('file', filePath));

        _log('MULTIPART POST $uri | type=$type file=$filePath');
        final streamed =
            await client.send(request).timeout(const Duration(seconds: 25));
        final response = await http.Response.fromStream(streamed);
        final res = _parseResponse(response, endpoint: '/app/api/rider/kyc/upload');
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
        if (side != null && side.isNotEmpty) 'side': side,
        'file_url': filePath?.isNotEmpty == true
            ? filePath
            : 'uploads/riders/pending/$type.jpg',
      });
      if (res.success && res.data?['progress'] is Map<String, dynamic>) {
        latestProgress = res.data!['progress'] as Map<String, dynamic>;
      }
      return res;
    } catch (e) {
      _log('MULTIPART ERROR /app/api/rider/kyc/upload -> $e');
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
      final url = '$baseUrl/app/api/rider/kyc/status$query';
      _log('GET $url');
      final res = await client
          .get(
            Uri.parse(url),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      final parsed = _parseResponse(res, endpoint: '/app/api/rider/kyc/status$query');
      if (parsed.success && parsed.data != null) {
        latestProgress = parsed.data;
      }
      return parsed;
    } catch (e) {
      _log('GET ERROR /app/api/rider/kyc/status -> $e');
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
      final url = '$baseUrl/app/api/rider/dashboard/home';
      _log('GET $url');
      final res = await client
          .get(
            Uri.parse(url),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: '/app/api/rider/dashboard/home');
    } catch (e) {
      _log('GET ERROR /app/api/rider/dashboard/home -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to fetch dashboard.',
      );
    }
  }

  Future<ApiResult> getDutyStatus() async {
    try {
      final url = '$baseUrl/app/api/rider/dashboard/duty';
      _log('GET $url');
      final res = await client
          .get(
            Uri.parse(url),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: '/app/api/rider/dashboard/duty');
    } catch (e) {
      _log('GET ERROR /app/api/rider/dashboard/duty -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to fetch duty status.',
      );
    }
  }

  Future<ApiResult> toggleDuty(
    bool isOnline, {
    String? reason,
    double? lat,
    double? lng,
  }) {
    return _postJson('/app/api/rider/dashboard/duty', {
      'is_online': isOnline,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
      'lat': ?lat,
      'lng': ?lng,
    });
  }

  Future<List<VehicleCategoryItem>> getVehicleCategories() async {
    final url = '$baseUrl/app/api/vehicles/list';
    _log('GET $url');
    try {
      final res = await client
          .get(
            Uri.parse(url),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 15));
      _log('RES ${res.statusCode} /app/api/vehicles/list -> ${res.body}');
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
    } catch (e) {
      _log('GET ERROR /app/api/vehicles/list -> $e');
    }
    return [];
  }

  void clearSession() {
    authToken = null;
    latestProgress = null;
    SessionStore.clearSession();
  }
}
