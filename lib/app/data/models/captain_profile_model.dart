enum VehicleServiceType { bike, auto, cab, parcel }

extension VehicleServiceTypeExt on VehicleServiceType {
  String get label {
    switch (this) {
      case VehicleServiceType.bike:
        return 'Go Bike';
      case VehicleServiceType.auto:
        return 'Go Auto';
      case VehicleServiceType.cab:
        return 'Go Cab';
      case VehicleServiceType.parcel:
        return 'Go Parcel';
    }
  }

  String get iconName {
    switch (this) {
      case VehicleServiceType.bike:
        return 'motorbike';
      case VehicleServiceType.auto:
        return 'auto_rickshaw';
      case VehicleServiceType.cab:
        return 'car';
      case VehicleServiceType.parcel:
        return 'box';
    }
  }
}

class VehicleInfo {
  final String modelName;
  final String registrationNumber;
  final String color;
  final VehicleServiceType serviceType;

  const VehicleInfo({
    required this.modelName,
    required this.registrationNumber,
    required this.color,
    required this.serviceType,
  });
}

class EmergencyContact {
  final String name;
  final String relationship;
  final String phone;

  const EmergencyContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });
}

class CaptainProfile {
  final String id;
  final String name;
  final String phone;
  final String email;
  final double rating;
  final int totalTrips;
  final String tier;
  final VehicleInfo vehicle;
  final EmergencyContact emergencyContact;
  final String preferredNavigation; // 'Google Maps', 'Apple Maps', 'Waze'
  final String preferredLanguage; // 'English', 'Bengali', 'Hindi'

  const CaptainProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.rating,
    required this.totalTrips,
    required this.tier,
    required this.vehicle,
    required this.emergencyContact,
    this.preferredNavigation = 'Google Maps',
    this.preferredLanguage = 'English',
  });

  static CaptainProfile empty() {
    return const CaptainProfile(
      id: '',
      name: 'Captain',
      phone: '',
      email: '',
      rating: 5.0,
      totalTrips: 0,
      tier: 'Captain',
      vehicle: VehicleInfo(
        modelName: 'Not Assigned',
        registrationNumber: '-',
        color: '-',
        serviceType: VehicleServiceType.bike,
      ),
      emergencyContact: EmergencyContact(
        name: 'Emergency Contact',
        relationship: 'Contact',
        phone: '',
      ),
      preferredNavigation: 'Google Maps',
      preferredLanguage: 'English',
    );
  }

  factory CaptainProfile.fromJson(Map<String, dynamic> json) {
    final vTypeRaw = (json['vehicle_type'] ?? 'bike').toString().toLowerCase();
    final vType = VehicleServiceType.values.firstWhere(
      (e) => e.name == vTypeRaw,
      orElse: () => VehicleServiceType.bike,
    );
    return CaptainProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['full_name'] ?? json['name'] ?? 'Captain').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      rating: double.tryParse('${json['rating'] ?? 5.0}') ?? 5.0,
      totalTrips: int.tryParse('${json['total_trips'] ?? 0}') ?? 0,
      tier: (json['tier'] ?? 'Captain').toString(),
      vehicle: VehicleInfo(
        modelName: (json['vehicle_model'] ?? vType.label).toString(),
        registrationNumber: (json['vehicle_number'] ?? '-').toString(),
        color: (json['vehicle_color'] ?? '-').toString(),
        serviceType: vType,
      ),
      emergencyContact: EmergencyContact(
        name: (json['emergency_name'] ?? 'Emergency Contact').toString(),
        relationship: (json['emergency_relation'] ?? 'Contact').toString(),
        phone: (json['emergency_contact'] ?? '').toString(),
      ),
      preferredNavigation:
          (json['preferred_navigation'] ?? 'Google Maps').toString(),
      preferredLanguage: (json['preferred_language'] ?? 'English').toString(),
    );
  }
}
