enum IncidentType {
  unsafePickupDrop,
  passengerMisconduct,
  accidentCollision,
  vehicleBreakdown,
  paymentDispute,
  other,
}

extension IncidentTypeExt on IncidentType {
  String get title {
    switch (this) {
      case IncidentType.unsafePickupDrop:
        return 'Unsafe Pickup or Drop Area';
      case IncidentType.passengerMisconduct:
        return 'Passenger Misconduct';
      case IncidentType.accidentCollision:
        return 'Accident or Collision';
      case IncidentType.vehicleBreakdown:
        return 'Vehicle Breakdown';
      case IncidentType.paymentDispute:
        return 'Payment / Fare Dispute';
      case IncidentType.other:
        return 'Other Safety Issue';
    }
  }
}

class SafetyIncident {
  final String caseId;
  final IncidentType type;
  final String details;
  final String? tripId;
  final DateTime reportedAt;
  final String status; // 'Under Investigation', 'Resolved', 'Assigned'

  const SafetyIncident({
    required this.caseId,
    required this.type,
    required this.details,
    this.tripId,
    required this.reportedAt,
    this.status = 'Under Investigation',
  });

  factory SafetyIncident.fromJson(Map<String, dynamic> json) {
    final typeRaw = (json['type'] ?? '').toString();
    final type = IncidentType.values.firstWhere(
      (e) => e.name == typeRaw,
      orElse: () => IncidentType.other,
    );
    return SafetyIncident(
      caseId: (json['case_id'] ?? '').toString(),
      type: type,
      details: (json['details'] ?? '').toString(),
      tripId: json['trip_id']?.toString(),
      reportedAt: DateTime.tryParse('${json['reported_at'] ?? ''}') ??
          DateTime.now(),
      status: (json['status'] ?? 'Under Investigation').toString(),
    );
  }
}
