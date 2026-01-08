class ContractInfoModel {
  final String contractType;
  final String startDate;
  final String endDate;
  final int daysRemaining;
  final String status;
  final bool isExpiringSoon;
  final bool isExpired;
  final String? warningMessage;

  ContractInfoModel({
    required this.contractType,
    required this.startDate,
    required this.endDate,
    required this.daysRemaining,
    required this.status,
    required this.isExpiringSoon,
    required this.isExpired,
    this.warningMessage,
  });

  factory ContractInfoModel.fromJson(Map<String, dynamic> json) {
    return ContractInfoModel(
      contractType: (json['contract_type'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      daysRemaining: json['days_remaining'] ?? 0,
      status: (json['status'] ?? '').toString(),
      isExpiringSoon: json['is_expiring_soon'] ?? false,
      isExpired: json['is_expired'] ?? false,
      warningMessage: json['warning_message']?.toString(),
    );
  }
}

class QuickStatsModel {
  final int pendingLeaveRequests;
  final int thisMonthPresent;
  final int thisMonthLate;
  final int thisMonthAbsent;

  QuickStatsModel({
    required this.pendingLeaveRequests,
    required this.thisMonthPresent,
    required this.thisMonthLate,
    required this.thisMonthAbsent,
  });

  factory QuickStatsModel.fromJson(Map<String, dynamic> json) {
    return QuickStatsModel(
      pendingLeaveRequests: json['pending_leave_requests'] ?? 0,
      thisMonthPresent: json['this_month_present'] ?? 0,
      thisMonthLate: json['this_month_late'] ?? 0,
      thisMonthAbsent: json['this_month_absent'] ?? 0,
    );
  }
}

class DashboardDataModel {
  final Map<String, dynamic> employee;
  final ContractInfoModel? contract;
  final Map<String, dynamic>? todayAttendance;
  final QuickStatsModel quickStats;

  DashboardDataModel({
    required this.employee,
    this.contract,
    this.todayAttendance,
    required this.quickStats,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    return DashboardDataModel(
      employee: json['employee'] ?? {},
      contract: json['contract'] != null
          ? ContractInfoModel.fromJson(json['contract'])
          : null,
      todayAttendance: json['today_attendance'],
      quickStats: QuickStatsModel.fromJson(json['quick_stats'] ?? {}),
    );
  }
}
