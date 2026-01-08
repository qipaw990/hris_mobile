class CorrectionRequestModel {
  final int id;
  final String requestDate;
  final String? checkInTime;
  final String? checkOutTime;
  final String reason;
  final String status; // Pending, Approved, Rejected
  final String? reviewedBy;
  final String? reviewedAt;
  final String? rejectionReason;
  final String createdAt;

  CorrectionRequestModel({
    required this.id,
    required this.requestDate,
    this.checkInTime,
    this.checkOutTime,
    required this.reason,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.rejectionReason,
    required this.createdAt,
  });

  factory CorrectionRequestModel.fromJson(Map<String, dynamic> json) {
    return CorrectionRequestModel(
      id: json['id'] ?? 0,
      requestDate: (json['request_date'] ?? '').toString(),
      checkInTime: json['check_in_time']?.toString(),
      checkOutTime: json['check_out_time']?.toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      reviewedBy: json['reviewed_by']?.toString(),
      reviewedAt: json['reviewed_at']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request_date': requestDate,
      'check_in_time': checkInTime,
      'check_out_time': checkOutTime,
      'reason': reason,
      'status': status,
      'reviewed_by': reviewedBy,
      'reviewed_at': reviewedAt,
      'rejection_reason': rejectionReason,
      'created_at': createdAt,
    };
  }

  // Helper getters
  bool get isPending => status == 'Pending';
  bool get isApproved => status == 'Approved';
  bool get isRejected => status == 'Rejected';

  // Status color helper
  String get statusColor {
    switch (status) {
      case 'Approved':
        return 'green';
      case 'Rejected':
        return 'red';
      default:
        return 'orange';
    }
  }
}

// Response model for submission
class CorrectionRequestResponse {
  final int requestId;
  final String requestDate;
  final String status;
  final String message;

  CorrectionRequestResponse({
    required this.requestId,
    required this.requestDate,
    required this.status,
    required this.message,
  });

  factory CorrectionRequestResponse.fromJson(Map<String, dynamic> json) {
    return CorrectionRequestResponse(
      requestId: json['request_id'] ?? 0,
      requestDate: (json['request_date'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
    );
  }
}
