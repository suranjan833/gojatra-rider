enum DocumentStatus {
  verified,
  underReview,
  expiringSoon,
  actionRequired,
}

extension DocumentStatusExt on DocumentStatus {
  String get label {
    switch (this) {
      case DocumentStatus.verified:
        return 'Verified';
      case DocumentStatus.underReview:
        return 'Under Review';
      case DocumentStatus.expiringSoon:
        return 'Expiring Soon';
      case DocumentStatus.actionRequired:
        return 'Action Required';
    }
  }
}

class DocumentComplianceItem {
  final String id;
  final String title;
  final String description;
  final String documentNumber;
  final DateTime? expiryDate;
  final DocumentStatus status;
  final String requiredActionNotice;
  final bool isUploaded;
  final String frontPath;
  final String backPath;
  final String filePath;

  const DocumentComplianceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.documentNumber,
    this.expiryDate,
    required this.status,
    this.requiredActionNotice = '',
    this.isUploaded = false,
    this.frontPath = '',
    this.backPath = '',
    this.filePath = '',
  });

  int get daysUntilExpiry {
    if (expiryDate == null) return 999;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  static String _defaultTitle(String key) {
    switch (key) {
      case 'dl':
        return 'Driving Licence';
      case 'rc':
        return 'Vehicle Registration (RC)';
      case 'id_proof':
        return 'Aadhaar / PAN Card';
      case 'insurance':
        return 'Vehicle Insurance';
      default:
        return key.toUpperCase();
    }
  }

  factory DocumentComplianceItem.fromJson(
    String key,
    Map<String, dynamic> json,
  ) {
    final statusRaw = (json['status'] ?? 'pending').toString().toLowerCase();
    final uploaded = json['uploaded'] == true;
    final status = statusRaw == 'approved' || statusRaw == 'verified'
        ? DocumentStatus.verified
        : statusRaw == 'rejected' || statusRaw == 'action_required' || !uploaded
            ? DocumentStatus.actionRequired
            : DocumentStatus.underReview;

    return DocumentComplianceItem(
      id: key,
      title: (json['title'] ?? json['doc_label'] ?? _defaultTitle(key)).toString(),
      description: (json['description'] ?? 'KYC verification document').toString(),
      documentNumber: (json['doc_number'] ?? '-').toString(),
      expiryDate: DateTime.tryParse('${json['expiry_date'] ?? ''}'),
      status: status,
      requiredActionNotice: (json['rejection_reason'] ??
              (!uploaded ? 'Document missing. Please upload to complete KYC.' : ''))
          .toString(),
      isUploaded: uploaded,
      frontPath: (json['front_path'] ?? '').toString(),
      backPath: (json['back_path'] ?? '').toString(),
      filePath: (json['file_path'] ?? '').toString(),
    );
  }
}

class LearningModuleItem {
  final String id;
  final String title;
  final String summary;
  final int durationMinutes;
  final bool isCompleted;
  final int quizScorePercent;

  const LearningModuleItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.durationMinutes,
    required this.isCompleted,
    this.quizScorePercent = 0,
  });

  factory LearningModuleItem.fromJson(Map<String, dynamic> json) {
    return LearningModuleItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      durationMinutes: int.tryParse('${json['duration_minutes'] ?? 0}') ?? 0,
      isCompleted: json['is_completed'] == true,
      quizScorePercent:
          int.tryParse('${json['quiz_score_percent'] ?? 0}') ?? 0,
    );
  }
}
