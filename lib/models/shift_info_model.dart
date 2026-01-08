class CheckInWindowModel {
  final String earliest;
  final String latest;
  final String earliestFormatted;
  final String latestFormatted;
  final bool canCheckInNow;
  final String description;

  CheckInWindowModel({
    required this.earliest,
    required this.latest,
    required this.earliestFormatted,
    required this.latestFormatted,
    required this.canCheckInNow,
    required this.description,
  });

  factory CheckInWindowModel.fromJson(Map<String, dynamic> json) {
    return CheckInWindowModel(
      earliest: json['earliest'] ?? '',
      latest: json['latest'] ?? '',
      earliestFormatted: json['earliest_formatted'] ?? '',
      latestFormatted: json['latest_formatted'] ?? '',
      canCheckInNow: json['can_check_in_now'] ?? false,
      description: json['description'] ?? '',
    );
  }
}

class CheckOutWindowModel {
  final String earliest;
  final String earliestFormatted;
  final bool canCheckOutNow;
  final String description;

  CheckOutWindowModel({
    required this.earliest,
    required this.earliestFormatted,
    required this.canCheckOutNow,
    required this.description,
  });

  factory CheckOutWindowModel.fromJson(Map<String, dynamic> json) {
    return CheckOutWindowModel(
      earliest: json['earliest'] ?? '',
      earliestFormatted: json['earliest_formatted'] ?? '',
      canCheckOutNow: json['can_check_out_now'] ?? false,
      description: json['description'] ?? '',
    );
  }
}

class CurrentStatusModel {
  final String status;
  final String message;
  final String currentTime;
  final String currentTimeFormatted;
  final bool canCheckIn;
  final bool canCheckOut;
  final bool isLate;

  CurrentStatusModel({
    required this.status,
    required this.message,
    required this.currentTime,
    required this.currentTimeFormatted,
    required this.canCheckIn,
    required this.canCheckOut,
    required this.isLate,
  });

  factory CurrentStatusModel.fromJson(Map<String, dynamic> json) {
    return CurrentStatusModel(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      currentTime: json['current_time'] ?? '',
      currentTimeFormatted: json['current_time_formatted'] ?? '',
      canCheckIn: json['can_check_in'] ?? false,
      canCheckOut: json['can_check_out'] ?? false,
      isLate: json['is_late'] ?? false,
    );
  }
}

class ShiftRulesModel {
  final String checkInAllowed;
  final String checkOutAllowed;
  final int minimumWorkHours;
  final String lateIfAfter;

  ShiftRulesModel({
    required this.checkInAllowed,
    required this.checkOutAllowed,
    required this.minimumWorkHours,
    required this.lateIfAfter,
  });

  factory ShiftRulesModel.fromJson(Map<String, dynamic> json) {
    return ShiftRulesModel(
      checkInAllowed: json['check_in_allowed'] ?? '',
      checkOutAllowed: json['check_out_allowed'] ?? '',
      minimumWorkHours: json['minimum_work_hours'] ?? 0,
      lateIfAfter: json['late_if_after'] ?? '',
    );
  }
}

class ShiftDisplayModel {
  final String shiftBadge;
  final String shiftBadgeColor;
  final String workHours;
  final String summary;

  ShiftDisplayModel({
    required this.shiftBadge,
    required this.shiftBadgeColor,
    required this.workHours,
    required this.summary,
  });

  factory ShiftDisplayModel.fromJson(Map<String, dynamic> json) {
    return ShiftDisplayModel(
      shiftBadge: json['shift_badge'] ?? '',
      shiftBadgeColor: json['shift_badge_color'] ?? '#0d6efd',
      workHours: json['work_hours'] ?? '',
      summary: json['summary'] ?? '',
    );
  }
}

class ShiftInfoModel {
  final bool hasShift;
  final Map<String, dynamic>? employee;
  final ShiftModel? shift;
  final CheckInWindowModel checkInWindow;
  final CheckOutWindowModel checkOutWindow;
  final CurrentStatusModel currentStatus;
  final ShiftRulesModel rules;
  final ShiftDisplayModel display;

  ShiftInfoModel({
    required this.hasShift,
    this.employee,
    this.shift,
    required this.checkInWindow,
    required this.checkOutWindow,
    required this.currentStatus,
    required this.rules,
    required this.display,
  });

  factory ShiftInfoModel.fromJson(Map<String, dynamic> json) {
    return ShiftInfoModel(
      hasShift: json['has_shift'] ?? false,
      employee: json['employee'],
      shift: json['shift'] != null ? ShiftModel.fromJson(json['shift']) : null,
      checkInWindow: CheckInWindowModel.fromJson(json['check_in_window'] ?? {}),
      checkOutWindow:
          CheckOutWindowModel.fromJson(json['check_out_window'] ?? {}),
      currentStatus: CurrentStatusModel.fromJson(json['current_status'] ?? {}),
      rules: ShiftRulesModel.fromJson(json['rules'] ?? {}),
      display: ShiftDisplayModel.fromJson(json['display'] ?? {}),
    );
  }
}

class ShiftModel {
  final int id;
  final String name;
  final String code;
  final String startTime;
  final String endTime;
  final String startTimeFormatted;
  final String endTimeFormatted;
  final int gracePeriodMinutes;
  final int shiftAllowance;
  final String shiftAllowanceFormatted;
  final bool isNightShift;

  ShiftModel({
    required this.id,
    required this.name,
    required this.code,
    required this.startTime,
    required this.endTime,
    required this.startTimeFormatted,
    required this.endTimeFormatted,
    required this.gracePeriodMinutes,
    required this.shiftAllowance,
    required this.shiftAllowanceFormatted,
    required this.isNightShift,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      startTimeFormatted:
          json['start_time_formatted'] ?? json['start_time'] ?? '',
      endTimeFormatted: json['end_time_formatted'] ?? json['end_time'] ?? '',
      gracePeriodMinutes: json['grace_period_minutes'] is int
          ? json['grace_period_minutes']
          : json['grace_period'] is int
              ? json['grace_period']
              : int.tryParse((json['grace_period_minutes'] ??
                          json['grace_period'] ??
                          0)
                      .toString()) ??
                  0,
      shiftAllowance: json['shift_allowance'] is int
          ? json['shift_allowance']
          : int.tryParse(json['shift_allowance'].toString()) ?? 0,
      shiftAllowanceFormatted: json['shift_allowance_formatted'] ?? 'Rp 0',
      isNightShift: json['is_night_shift'] ?? false,
    );
  }

  // Backward compatibility getter
  int get gracePeriod => gracePeriodMinutes;
}
