class LeaveBalanceModel {
  final int leaveTypeId;
  final String leaveType;
  final int totalDays;
  final int usedDays;
  final int remainingDays;

  LeaveBalanceModel({
    required this.leaveTypeId,
    required this.leaveType,
    required this.totalDays,
    required this.usedDays,
    required this.remainingDays,
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceModel(
      leaveTypeId: json['leave_type_id'] ?? json['id'] ?? 0,
      leaveType: json['leave_type'] ?? json['type'] ?? '',
      totalDays: json['total_days'] ?? json['total'] ?? 0,
      usedDays: json['used_days'] ?? json['used'] ?? 0,
      remainingDays: json['remaining_days'] ?? json['remaining'] ?? 0,
    );
  }
}

class LeaveRequestModel {
  final int id;
  final String leaveType;
  final String startDate;
  final String endDate;
  final int daysRequested;
  final String reason;
  final String status;
  final String createdAt;

  LeaveRequestModel({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.daysRequested,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'],
      leaveType: json['leave_type'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      daysRequested: json['days_requested'],
      reason: json['reason'],
      status: json['status'],
      createdAt: json['created_at'],
    );
  }
}
