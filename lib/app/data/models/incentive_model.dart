class IncentiveTarget {
  final String id;
  final String title;
  final String description;
  final int completedRides;
  final int targetRides;
  final double bonusAmount;
  final DateTime expiresAt;
  final bool isClaimed;

  const IncentiveTarget({
    required this.id,
    required this.title,
    required this.description,
    required this.completedRides,
    required this.targetRides,
    required this.bonusAmount,
    required this.expiresAt,
    this.isClaimed = false,
  });

  double get progressPercent =>
      targetRides <= 0 ? 0.0 : (completedRides / targetRides).clamp(0.0, 1.0);
  bool get isAchieved => targetRides > 0 && completedRides >= targetRides;

  factory IncentiveTarget.fromJson(Map<String, dynamic> json) {
    return IncentiveTarget(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      completedRides: int.tryParse('${json['completed_rides'] ?? 0}') ?? 0,
      targetRides: int.tryParse('${json['target_rides'] ?? 1}') ?? 1,
      bonusAmount: double.tryParse('${json['bonus_amount'] ?? 0}') ?? 0.0,
      expiresAt: DateTime.tryParse('${json['expires_at'] ?? ''}') ??
          DateTime.now().add(const Duration(hours: 12)),
      isClaimed: json['is_claimed'] == true,
    );
  }
}
