class PayoutAccountInfo {
  final bool hasBank;
  final bool hasUpi;
  final String accountHolderName;
  final String bankName;
  final String accountNumberMasked;
  final String ifscCode;
  final String upiId;
  final String preferredMode;

  const PayoutAccountInfo({
    this.hasBank = false,
    this.hasUpi = false,
    this.accountHolderName = '',
    this.bankName = '',
    this.accountNumberMasked = 'Not Linked',
    this.ifscCode = '',
    this.upiId = '',
    this.preferredMode = 'upi',
  });

  factory PayoutAccountInfo.fromJson(Map<String, dynamic> json) {
    return PayoutAccountInfo(
      hasBank: json['has_bank'] == true,
      hasUpi: json['has_upi'] == true,
      accountHolderName: (json['account_holder_name'] ?? '').toString(),
      bankName: (json['bank_name'] ?? '').toString(),
      accountNumberMasked:
          (json['account_number_masked'] ?? 'Not Linked').toString(),
      ifscCode: (json['ifsc_code'] ?? '').toString(),
      upiId: (json['upi_id'] ?? '').toString(),
      preferredMode: (json['preferred_mode'] ?? 'upi').toString(),
    );
  }
}

class WithdrawalRecord {
  final int id;
  final String withdrawalCode;
  final double amount;
  final String payoutMode;
  final String accountSnapshot;
  final String status;
  final String? txnReference;
  final String createdAt;

  const WithdrawalRecord({
    required this.id,
    required this.withdrawalCode,
    required this.amount,
    required this.payoutMode,
    required this.accountSnapshot,
    required this.status,
    this.txnReference,
    required this.createdAt,
  });

  factory WithdrawalRecord.fromJson(Map<String, dynamic> json) {
    return WithdrawalRecord(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      withdrawalCode: (json['withdrawal_code'] ?? '').toString(),
      amount: double.tryParse('${json['amount'] ?? 0}') ?? 0.0,
      payoutMode: (json['payout_mode'] ?? 'upi').toString(),
      accountSnapshot: (json['account_snapshot'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      txnReference: json['txn_reference']?.toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}
