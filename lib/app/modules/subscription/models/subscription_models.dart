class SubscriptionPlanItem {
  final int id;
  final String planCode;
  final String vehicleType;
  final String vehicleName;
  final double amount;
  final int durationValue;
  final String durationUnit;
  final int durationHours;
  final int durationDays;
  final String? fromDate;
  final String? toDate;
  final String? startsAt;
  final String? expiresAt;
  final int? remainingDays;
  final String status;

  const SubscriptionPlanItem({
    required this.id,
    required this.planCode,
    required this.vehicleType,
    required this.vehicleName,
    required this.amount,
    required this.durationValue,
    required this.durationUnit,
    required this.durationHours,
    required this.durationDays,
    this.fromDate,
    this.toDate,
    this.startsAt,
    this.expiresAt,
    this.remainingDays,
    required this.status,
  });

  String get durationLabel {
    if (durationUnit == 'months') {
      return durationValue == 1 ? '1 Month' : '$durationValue Months';
    }
    if (durationUnit == 'hours') {
      return durationValue == 1 ? '1 Hour' : '$durationValue Hours';
    }
    return durationValue == 1 ? '1 Day' : '$durationValue Days';
  }

  double get dailyCost => durationDays > 0 ? amount / durationDays : amount;

  String get rateLabel {
    if (durationUnit == 'hours' && durationValue < 24) {
      return '₹${amount.toStringAsFixed(0)} / $durationLabel';
    }
    return '₹${dailyCost.toStringAsFixed(0)}/day';
  }

  factory SubscriptionPlanItem.fromJson(Map<String, dynamic> json) {
    final durVal = int.tryParse('${json['duration_value'] ?? 1}') ?? 1;
    final durUnit = (json['duration_unit'] ?? 'hours').toString();
    final durDays = int.tryParse('${json['duration_days'] ?? 1}') ?? 1;
    final durHours = int.tryParse('${json['duration_hours'] ?? ''}') ??
        (durUnit == 'hours'
            ? durVal
            : (durUnit == 'months' ? durVal * 30 * 24 : durVal * 24));

    return SubscriptionPlanItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      planCode: (json['plan_code'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] ?? '').toString(),
      vehicleName: (json['vehicle_name'] ?? 'Captain').toString(),
      amount: double.tryParse('${json['amount'] ?? 0}') ?? 0.0,
      durationValue: durVal,
      durationUnit: durUnit,
      durationHours: durHours,
      durationDays: durDays,
      fromDate: json['from_date']?.toString(),
      toDate: json['to_date']?.toString(),
      startsAt: json['starts_at']?.toString(),
      expiresAt: json['expires_at']?.toString(),
      remainingDays: json['remaining_days'] != null
          ? int.tryParse('${json['remaining_days']}')
          : null,
      status: (json['status'] ?? 'active').toString(),
    );
  }
}

class RiderSubscriptionRecord {
  final int id;
  final String subscriptionCode;
  final int planId;
  final String planCode;
  final String vehicleType;
  final String vehicleName;
  final double amountPaid;
  final String paymentMode;
  final String txnReference;
  final int durationDays;
  final String startsAt;
  final String expiresAt;
  final int remainingSeconds;
  final int remainingDays;
  final bool isQueued;
  final String status;

  const RiderSubscriptionRecord({
    required this.id,
    required this.subscriptionCode,
    required this.planId,
    required this.planCode,
    required this.vehicleType,
    required this.vehicleName,
    required this.amountPaid,
    required this.paymentMode,
    required this.txnReference,
    required this.durationDays,
    required this.startsAt,
    required this.expiresAt,
    required this.remainingSeconds,
    required this.remainingDays,
    required this.isQueued,
    required this.status,
  });

  bool get isActive => status == 'active' && remainingSeconds > 0;

  double get progressFraction {
    if (!isActive) return 0.0;
    final startDt = DateTime.tryParse(startsAt.replaceFirst(' ', 'T'));
    final endDt = DateTime.tryParse(expiresAt.replaceFirst(' ', 'T'));
    if (startDt != null && endDt != null) {
      final totalSecs = endDt.difference(startDt).inSeconds;
      if (totalSecs > 0) {
        return (remainingSeconds / totalSecs).clamp(0.0, 1.0);
      }
    }
    if (durationDays <= 0) return 0.0;
    final totalSecs = durationDays * 86400;
    return (remainingSeconds / totalSecs).clamp(0.0, 1.0);
  }

  static String formatDurationSeconds(int seconds) {
    if (seconds <= 0) return '0m';
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    if (days > 0) {
      return hours > 0 ? '${days}d ${hours}h' : '${days}d';
    }
    if (hours > 0) {
      return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    }
    return '${mins > 0 ? mins : 1}m';
  }

  String get formattedRemaining => formatDurationSeconds(remainingSeconds);

  factory RiderSubscriptionRecord.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? 'expired').toString();
    return RiderSubscriptionRecord(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      subscriptionCode: (json['subscription_code'] ?? '').toString(),
      planId: int.tryParse('${json['plan_id'] ?? 0}') ?? 0,
      planCode: (json['plan_code'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] ?? '').toString(),
      vehicleName: (json['vehicle_name'] ?? 'Captain').toString(),
      amountPaid: double.tryParse('${json['amount_paid'] ?? 0}') ?? 0.0,
      paymentMode: (json['payment_mode'] ?? 'upi').toString(),
      txnReference: (json['txn_reference'] ?? '').toString(),
      durationDays: int.tryParse('${json['duration_days'] ?? 1}') ?? 1,
      startsAt: (json['starts_at'] ?? '').toString(),
      expiresAt: (json['expires_at'] ?? '').toString(),
      remainingSeconds:
          int.tryParse('${json['remaining_seconds'] ?? 0}') ?? 0,
      remainingDays: int.tryParse('${json['remaining_days'] ?? 0}') ?? 0,
      isQueued: json['is_queued'] == true || status == 'queued',
      status: status,
    );
  }
}
