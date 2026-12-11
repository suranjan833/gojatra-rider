enum TripStatus { completed, cancelledByCaptain, cancelledByPassenger }

enum PaymentMode { cash, upi, onlineWallet }

extension PaymentModeExt on PaymentMode {
  String get label {
    switch (this) {
      case PaymentMode.cash:
        return 'Cash on Drop';
      case PaymentMode.upi:
        return 'UPI Transfer';
      case PaymentMode.onlineWallet:
        return 'Go Jatra Wallet';
    }
  }
}

class TripRecord {
  final String id;
  final String passengerName;
  final String serviceType;
  final String pickupAddress;
  final String dropAddress;
  final double tripDistanceKm;
  final int tripDurationMin;
  final double totalFare;
  final double captainPayout;
  final double platformFee;
  final double incentiveBonus;
  final double tipAmount;
  final PaymentMode paymentMode;
  final TripStatus status;
  final DateTime timestamp;
  final double passengerRating;

  const TripRecord({
    required this.id,
    required this.passengerName,
    required this.serviceType,
    required this.pickupAddress,
    required this.dropAddress,
    required this.tripDistanceKm,
    required this.tripDurationMin,
    required this.totalFare,
    required this.captainPayout,
    required this.platformFee,
    this.incentiveBonus = 0.0,
    this.tipAmount = 0.0,
    required this.paymentMode,
    required this.status,
    required this.timestamp,
    this.passengerRating = 5.0,
  });

  factory TripRecord.fromJson(Map<String, dynamic> json) {
    final modeRaw = (json['payment_mode'] ?? 'cash').toString().toLowerCase();
    final paymentMode = modeRaw.contains('upi')
        ? PaymentMode.upi
        : (modeRaw.contains('wallet') || modeRaw.contains('online'))
            ? PaymentMode.onlineWallet
            : PaymentMode.cash;

    final statusRaw = (json['status'] ?? 'completed').toString().toLowerCase();
    final status = statusRaw.contains('captain')
        ? TripStatus.cancelledByCaptain
        : statusRaw.contains('cancel')
            ? TripStatus.cancelledByPassenger
            : TripStatus.completed;

    return TripRecord(
      id: (json['id'] ?? '').toString(),
      passengerName: (json['passenger_name'] ?? 'Passenger').toString(),
      serviceType: (json['service_type'] ?? 'Go Bike').toString(),
      pickupAddress: (json['pickup_address'] ?? '').toString(),
      dropAddress: (json['drop_address'] ?? '').toString(),
      tripDistanceKm: double.tryParse('${json['trip_distance_km'] ?? 0}') ?? 0.0,
      tripDurationMin: int.tryParse('${json['trip_duration_min'] ?? 0}') ?? 0,
      totalFare: double.tryParse('${json['total_fare'] ?? 0}') ?? 0.0,
      captainPayout: double.tryParse('${json['captain_payout'] ?? 0}') ?? 0.0,
      platformFee: double.tryParse('${json['platform_fee'] ?? 0}') ?? 0.0,
      incentiveBonus: double.tryParse('${json['incentive_bonus'] ?? 0}') ?? 0.0,
      tipAmount: double.tryParse('${json['tip_amount'] ?? 0}') ?? 0.0,
      paymentMode: paymentMode,
      status: status,
      timestamp: DateTime.tryParse('${json['timestamp'] ?? ''}') ??
          DateTime.now(),
      passengerRating:
          double.tryParse('${json['passenger_rating'] ?? 5.0}') ?? 5.0,
    );
  }
}
