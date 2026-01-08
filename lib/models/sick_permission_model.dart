class SickPermissionRequest {
  final int? id;
  final String leaveType; // "Sakit" or "Izin"
  final String startDate;
  final String endDate;
  final int totalDays;
  final String reason;
  final String status; // "Pending", "Approved", "Rejected"
  final bool hasAttachment;
  final String? attachmentUrl;
  final String createdAt;
  final String? approvedAt;
  final String? approvedBy;
  final String? rejectionReason;

  SickPermissionRequest({
    this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    this.status = 'Pending',
    this.hasAttachment = false,
    this.attachmentUrl,
    required this.createdAt,
    this.approvedAt,
    this.approvedBy,
    this.rejectionReason,
  });

  factory SickPermissionRequest.fromJson(Map<String, dynamic> json) {
    return SickPermissionRequest(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      leaveType: json['leave_type']?.toString() ?? '',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      totalDays: json['total_days'] != null
          ? int.tryParse(json['total_days'].toString()) ?? 0
          : 0,
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      hasAttachment: json['has_attachment'] == true ||
          json['has_attachment']?.toString() == '1' ||
          json['has_attachment']?.toString() == 'true',
      attachmentUrl: json['attachment_url']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      approvedAt: json['approved_at']?.toString(),
      approvedBy: json['approved_by']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'leave_type': leaveType,
      'start_date': startDate,
      'end_date': endDate,
      'total_days': totalDays,
      'reason': reason,
      'status': status,
      'has_attachment': hasAttachment,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      'created_at': createdAt,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
    };
  }

  String get statusColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'green';
      case 'rejected':
        return 'red';
      default:
        return 'orange';
    }
  }

  String get formattedDateRange {
    if (startDate == endDate) {
      return startDate;
    }
    return '$startDate to $endDate';
  }
}

class SickPermissionResponse {
  final bool success;
  final String message;
  final SickPermissionRequest? data;
  final String? errorCode;

  SickPermissionResponse({
    required this.success,
    required this.message,
    this.data,
    this.errorCode,
  });

  factory SickPermissionResponse.fromJson(Map<String, dynamic> json) {
    return SickPermissionResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? SickPermissionRequest.fromJson(json['data'])
          : null,
      errorCode: json['error_code']?.toString(),
    );
  }
}

class SickPermissionListResponse {
  final bool success;
  final String message;
  final List<SickPermissionRequest> requests;
  final Map<String, dynamic>? pagination;

  SickPermissionListResponse({
    required this.success,
    required this.message,
    required this.requests,
    this.pagination,
  });

  factory SickPermissionListResponse.fromJson(Map<String, dynamic> json) {
    List<SickPermissionRequest> requestsList = [];

    if (json['data'] != null && json['data']['requests'] != null) {
      requestsList = (json['data']['requests'] as List)
          .map((item) => SickPermissionRequest.fromJson(item))
          .toList();
    }

    return SickPermissionListResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      requests: requestsList,
      pagination: json['data']?['pagination'],
    );
  }
}
