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

  String resolveMediaUrl(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$cleanBase/$cleanPath';
  }

  String? authToken;
  Map<String, dynamic>? latestProgress;
  bool _isRedirectingAccountState = false;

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
        _handleAccountStateIfNeeded(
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

  void _handleAccountStateIfNeeded({
    required int statusCode,
    required String message,
    Map<String, dynamic>? data,
  }) {
    final profileMap = data?['profile'] is Map<String, dynamic>
        ? data!['profile'] as Map<String, dynamic>
        : null;
    final progressMap = data?['kyc_progress'] is Map<String, dynamic>
        ? data!['kyc_progress'] as Map<String, dynamic>
        : null;

    final accountStatus = (data?['account_status'] ??
            profileMap?['account_status'] ??
            progressMap?['account_status'] ??
            '')
        .toString();
    final kycStatus = (data?['kyc_status'] ??
            profileMap?['kyc_status'] ??
            progressMap?['kyc_status'] ??
            '')
        .toString();
    final nextStep =
        (data?['next_step'] ?? progressMap?['next_step'] ?? '').toString();

    final lowerMsg = message.toLowerCase();
    final isSuspendedMsg = statusCode == 403 &&
        (lowerMsg.contains('suspend') || lowerMsg.contains('blocked'));
    final isSuspendedData = accountStatus == 'suspended' ||
        kycStatus == 'blocked' ||
        nextStep == 'blocked';

    if (isSuspendedMsg || isSuspendedData) {
      latestProgress = <String, dynamic>{
        ...?latestProgress,
        ...?data,
        ...?progressMap,
        'kyc_status': 'blocked',
        'next_step': 'blocked',
        'account_status': 'suspended',
        if ((data?['block_reason'] ??
                    profileMap?['block_reason'] ??
                    progressMap?['block_reason']) ==
                null &&
            message.isNotEmpty)
          'block_reason': message,
      };
      _redirectOnce(Routes.ONBOARDING, excludedRoutes: const {
        Routes.ONBOARDING,
        Routes.SPLASH,
        Routes.LOGIN,
      });
      return;
    }

    final needsKycFix = kycStatus == 'rejected' ||
        nextStep == 'rejected' ||
        kycStatus == 'incomplete' ||
        nextStep == 'kyc_submission';

    if (needsKycFix) {
      final merged = progressMap ?? data;
      if (merged != null) {
        latestProgress = <String, dynamic>{...?latestProgress, ...merged};
      }
      _redirectOnce(Routes.KYC_SUBMISSION, allowedCurrentRoutes: const {
        Routes.BOTTOM_NAV,
        Routes.HOME,
        Routes.PROFILE,
        Routes.EARNINGS,
        Routes.TRIPS,
      });
      return;
    }

    if (kycStatus == 'approved' && accountStatus != 'suspended') {
      _isRedirectingAccountState = false;
    }
  }

  void _redirectOnce(
    String targetRoute, {
    Set<String>? excludedRoutes,
    Set<String>? allowedCurrentRoutes,
  }) {
    if (_isRedirectingAccountState) return;
    if (Get.key.currentState == null) return;
    final current = Get.currentRoute;
    if (excludedRoutes != null && excludedRoutes.contains(current)) return;
    if (allowedCurrentRoutes != null &&
        !allowedCurrentRoutes.contains(current)) {
      return;
    }

    _isRedirectingAccountState = true;
    Future.microtask(() {
      _isRedirectingAccountState = false;
      if (Get.currentRoute != targetRoute) {
        Get.offAllNamed(targetRoute);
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
    String? vehicleModel,
    String? vehicleSubType,
  }) async {
    final res = await _postJson('/app/api/rider/auth/register_profile', {
      'full_name': fullName,
      'dob': dob,
      'emergency_contact': emergencyContact,
      'vehicle_type': vehicleType,
      'vehicle_number': vehicleNumber,
      if (vehicleModel != null && vehicleModel.trim().isNotEmpty)
        'vehicle_model': vehicleModel.trim(),
      if (vehicleSubType != null && vehicleSubType.trim().isNotEmpty)
        'vehicle_subtype': vehicleSubType.trim(),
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

  Future<ApiResult> getNearbyRides() async {
    try {
      const path = '/app/api/rider/rides/nearby';
      final url = '$baseUrl$path';
      final res = await client
          .get(Uri.parse(url), headers: _headers())
          .timeout(const Duration(seconds: 12));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error while checking nearby rides.',
      );
    }
  }

  Future<ApiResult> acceptRide(int rideId) {
    return _postJson('/app/api/rider/rides/accept', {'ride_id': rideId});
  }

  Future<ApiResult> updateRideStatus(
    int rideId,
    String status, {
    String? otp,
    String? reason,
  }) {
    return _postJson('/app/api/rider/rides/update_status', {
      'ride_id': rideId,
      'status': status,
      if (otp != null && otp.isNotEmpty) 'otp': otp,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  Future<ApiResult> ratePassenger({
    required int rideId,
    required int rating,
    String? review,
    List<String> tags = const [],
  }) {
    return _postJson('/app/api/rider/rides/rate', {
      'ride_id': rideId,
      'rating': rating,
      if (review != null && review.trim().isNotEmpty) 'review': review.trim(),
      if (tags.isNotEmpty) 'tags': tags,
    });
  }

  Future<ApiResult> getSubscriptionPlans({String? vehicleType}) async {
    try {
      final query = (vehicleType != null && vehicleType.isNotEmpty)
          ? '?vehicle_type=$vehicleType'
          : '';
      final path = '/app/api/rider/subscriptions/plans$query';
      final url = '$baseUrl$path';
      _log('GET $url');
      final res = await client
          .get(Uri.parse(url), headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      _log('GET ERROR /app/api/rider/subscriptions/plans -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to load subscription plans.',
      );
    }
  }

  Future<ApiResult> getMySubscription() async {
    try {
      const path = '/app/api/rider/subscriptions/my_subscription';
      final url = '$baseUrl$path';
      _log('GET $url');
      final res = await client
          .get(Uri.parse(url), headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      _log('GET ERROR /app/api/rider/subscriptions/my_subscription -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to check subscription.',
      );
    }
  }

  Future<ApiResult> createCashfreeOrder({
    required int planId,
    String? fromDate,
    String? toDate,
  }) {
    return _postJson('/app/api/rider/subscriptions/create_order', {
      'plan_id': planId,
      if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
    });
  }

  Future<ApiResult> verifyCashfreePayment({required String orderId}) {
    return _postJson('/app/api/rider/subscriptions/verify_payment', {
      'order_id': orderId,
    });
  }

  Future<ApiResult> subscribePlan({
    required int planId,
    String paymentMode = 'wallet',
  }) {
    return _postJson('/app/api/rider/subscriptions/subscribe', {
      'plan_id': planId,
      'payment_mode': paymentMode,
    });
  }

  Future<ApiResult> getEarningsSummary({
    String period = 'today',
    int weekOffset = 0,
  }) async {
    try {
      final path =
          '/app/api/rider/earnings/summary?period=$period&week_offset=$weekOffset';
      final url = '$baseUrl$path';
      _log('GET $url');
      final res = await client
          .get(Uri.parse(url), headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      _log('GET ERROR /app/api/rider/earnings/summary -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to load earnings summary.',
      );
    }
  }

  Future<ApiResult> getPayoutMethods() async {
    try {
      const path = '/app/api/rider/earnings/payout_methods';
      final url = '$baseUrl$path';
      _log('GET $url');
      final res = await client
          .get(Uri.parse(url), headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: path);
    } catch (e) {
      _log('GET ERROR /app/api/rider/earnings/payout_methods -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to load payout details.',
      );
    }
  }

  Future<ApiResult> savePayoutMethod({
    String? accountHolderName,
    String? bankName,
    String? accountNumber,
    String? ifscCode,
    String? upiId,
    String? preferredMode,
  }) {
    return _postJson('/app/api/rider/earnings/payout_methods', {
      'account_holder_name': ?accountHolderName,
      'bank_name': ?bankName,
      'account_number': ?accountNumber,
      'ifsc_code': ?ifscCode,
      'upi_id': ?upiId,
      'preferred_mode': ?preferredMode,
    });
  }

  Future<ApiResult> requestWithdrawal({
    required double amount,
    required String payoutMode,
  }) {
    return _postJson('/app/api/rider/earnings/withdraw', {
      'amount': amount,
      'payout_mode': payoutMode,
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

  Future<ApiResult> getRiderOffers({double? amount, String? vehicleType}) async {
    try {
      final params = <String, String>{
        if (amount != null) 'amount': amount.toString(),
        if (vehicleType != null && vehicleType.isNotEmpty)
          'vehicle_type': vehicleType,
      };
      final uri = Uri.parse('$baseUrl/app/api/rider/offers/list')
          .replace(queryParameters: params.isEmpty ? null : params);
      _log('GET $uri');
      final res = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res, endpoint: '/app/api/rider/offers/list');
    } catch (e) {
      _log('GET ERROR /app/api/rider/offers/list -> $e');
      return const ApiResult(
        success: false,
        statusCode: 0,
        message: 'Network error: Unable to fetch rider offers.',
      );
    }
  }

  Future<ApiResult> applyRiderOffer({
    required String code,
    required double amount,
    String? vehicleType,
    String? referenceId,
    bool previewOnly = false,
  }) {
    return _postJson('/app/api/rider/offers/apply', {
      'code': code,
      'amount': amount,
      if (vehicleType != null && vehicleType.isNotEmpty)
        'vehicle_type': vehicleType,
      if (referenceId != null && referenceId.isNotEmpty)
        'reference_id': referenceId,
      'preview_only': previewOnly,
    });
  }

  void clearSession() {
    authToken = null;
    latestProgress = null;
    SessionStore.clearSession();
  }
}
