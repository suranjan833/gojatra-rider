class RideRequestModel {
  final String id;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  final int passengerTripsCount;
  final String? passengerAvatar;
  final String serviceType;
  final double fare;
  final double tripDistanceKm;
  final int tripDurationMinutes;
  final String pickupAddress;
  final String pickupLandmark;
  final double? pickupLat;
  final double? pickupLng;
  final double pickupDistanceKm;
  final int pickupEtaMinutes;
  final String dropoffAddress;
  final String dropoffLandmark;
  final double? dropLat;
  final double? dropLng;
  final String paymentMethod;
  final String otp;
  final bool isSurge;
  final double surgeMultiplier;
  final int timeoutSeconds;

  String get pickupOtp => otp;
  String get dropAddress => dropoffAddress;
  double get fareAmount => fare;

  const RideRequestModel({
    required this.id,
    required this.passengerName,
    required this.passengerPhone,
    required this.passengerRating,
    required this.passengerTripsCount,
    this.passengerAvatar,
    required this.serviceType,
    required this.fare,
    required this.tripDistanceKm,
    required this.tripDurationMinutes,
    required this.pickupAddress,
    required this.pickupLandmark,
    this.pickupLat,
    this.pickupLng,
    required this.pickupDistanceKm,
    required this.pickupEtaMinutes,
    required this.dropoffAddress,
    required this.dropoffLandmark,
    this.dropLat,
    this.dropLng,
    required this.paymentMethod,
    required this.otp,
    this.isSurge = false,
    this.surgeMultiplier = 1.0,
    this.timeoutSeconds = 59,
  });

  factory RideRequestModel.fromJson(Map<String, dynamic> json) {
    return RideRequestModel(
      id: (json['id'] ?? '').toString(),
      passengerName: (json['passenger_name'] ?? 'Passenger').toString(),
      passengerPhone: (json['passenger_phone'] ?? '').toString(),
      passengerRating:
          double.tryParse('${json['passenger_rating'] ?? 5.0}') ?? 5.0,
      passengerTripsCount:
          int.tryParse('${json['passenger_trips_count'] ?? 0}') ?? 0,
      passengerAvatar: json['passenger_avatar']?.toString(),
      serviceType: (json['service_type'] ?? 'Go Bike').toString(),
      fare: double.tryParse('${json['fare'] ?? 0}') ?? 0.0,
      tripDistanceKm:
          double.tryParse('${json['trip_distance_km'] ?? 0}') ?? 0.0,
      tripDurationMinutes:
          int.tryParse('${json['trip_duration_minutes'] ?? 0}') ?? 0,
      pickupAddress: (json['pickup_address'] ?? '').toString(),
      pickupLandmark: (json['pickup_landmark'] ?? '').toString(),
      pickupLat: double.tryParse('${json['pickup_lat'] ?? ''}'),
      pickupLng: double.tryParse('${json['pickup_lng'] ?? ''}'),
      pickupDistanceKm:
          double.tryParse('${json['pickup_distance_km'] ?? 0}') ?? 0.0,
      pickupEtaMinutes:
          int.tryParse('${json['pickup_eta_minutes'] ?? 0}') ?? 0,
      dropoffAddress: (json['dropoff_address'] ?? json['drop_address'] ?? '').toString(),
      dropoffLandmark: (json['dropoff_landmark'] ?? '').toString(),
      dropLat: double.tryParse('${json['drop_lat'] ?? ''}'),
      dropLng: double.tryParse('${json['drop_lng'] ?? ''}'),
      paymentMethod: (json['payment_method'] ?? 'Cash on Drop').toString(),
      otp: (json['otp'] ?? '').toString(),
      isSurge: json['is_surge'] == true,
      surgeMultiplier:
          double.tryParse('${json['surge_multiplier'] ?? 1.0}') ?? 1.0,
      timeoutSeconds:
          (int.tryParse('${json['timeout_seconds'] ?? 59}') ?? 59).clamp(15, 59),
    );
  }
}
