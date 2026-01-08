class PayrollSlipModel {
  final int id;
  final String period;
  final String periodStart;
  final String periodEnd;
  final double basicSalary;
  final double totalEarnings;
  final double totalDeductions;
  final double netSalary;
  final String status;
  final String? paymentDate;

  PayrollSlipModel({
    required this.id,
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.basicSalary,
    required this.totalEarnings,
    required this.totalDeductions,
    required this.netSalary,
    required this.status,
    this.paymentDate,
  });

  factory PayrollSlipModel.fromJson(Map<String, dynamic> json) {
    return PayrollSlipModel(
      id: json['id'] ?? 0,
      period: json['period'] ?? '',
      periodStart: json['period_start'] ?? json['start'] ?? '',
      periodEnd: json['period_end'] ?? json['end'] ?? '',
      basicSalary: json['basic_salary'] != null
          ? (json['basic_salary'] as num).toDouble()
          : 0.0,
      totalEarnings: json['total_earnings'] != null
          ? (json['total_earnings'] as num).toDouble()
          : 0.0,
      totalDeductions: json['total_deductions'] != null
          ? (json['total_deductions'] as num).toDouble()
          : 0.0,
      netSalary: json['net_salary'] != null
          ? (json['net_salary'] as num).toDouble()
          : 0.0,
      status: json['status'] ?? '',
      paymentDate: json['payment_date'],
    );
  }
}

class PayrollDetailModel {
  final int id;
  final EmployeeInfo employee;
  final PeriodInfo period;
  final SalaryInfo salary;
  final List<EarningItem> earnings;
  final List<DeductionItem> deductions;
  final String status;
  final String? paymentDate;

  PayrollDetailModel({
    required this.id,
    required this.employee,
    required this.period,
    required this.salary,
    required this.earnings,
    required this.deductions,
    required this.status,
    this.paymentDate,
  });

  factory PayrollDetailModel.fromJson(Map<String, dynamic> json) {
    return PayrollDetailModel(
      id: json['id'] ?? 0,
      employee: json['employee'] is Map<String, dynamic>
          ? EmployeeInfo.fromJson(json['employee'])
          : EmployeeInfo(
              name: '', employeeCode: '', department: '', position: ''),
      period: json['period'] is Map<String, dynamic>
          ? PeriodInfo.fromJson(json['period'])
          : PeriodInfo(
              period: '',
              paymentDate: '',
              attendanceDays: 0,
              workingDays: 0,
              lateCount: 0),
      salary: json['summary']
              is Map<String, dynamic> // Changed from 'salary' to 'summary'
          ? SalaryInfo.fromJson(json['summary'])
          : SalaryInfo(
              basicSalary: 0,
              totalEarnings: 0,
              totalDeductions: 0,
              netSalary: 0),
      earnings: json['earnings'] is Map && json['earnings']['items'] is List
          ? (json['earnings']['items'] as List)
              .map((e) => EarningItem.fromJson(e))
              .toList()
          : [],
      deductions:
          json['deductions'] is Map && json['deductions']['items'] is List
              ? (json['deductions']['items'] as List)
                  .map((e) => DeductionItem.fromJson(e))
                  .toList()
              : [],
      status: json['status'] ?? '',
      paymentDate: json['payment_date'],
    );
  }
}

class EmployeeInfo {
  final String name;
  final String employeeCode; // Changed from 'code'
  final String department;
  final String position;

  EmployeeInfo({
    required this.name,
    required this.employeeCode,
    required this.department,
    required this.position,
  });

  factory EmployeeInfo.fromJson(Map<String, dynamic> json) {
    return EmployeeInfo(
      name: json['name'] ?? '',
      employeeCode: json['employee_code'] ?? '', // Changed from 'code'
      department: json['department'] ?? '',
      position: json['position'] ?? '',
    );
  }
}

class PeriodInfo {
  final String period; // Changed from 'month'
  final String paymentDate;
  final int attendanceDays;
  final int workingDays;
  final int lateCount;

  PeriodInfo({
    required this.period,
    required this.paymentDate,
    required this.attendanceDays,
    required this.workingDays,
    required this.lateCount,
  });

  factory PeriodInfo.fromJson(Map<String, dynamic> json) {
    return PeriodInfo(
      period: (json['period'] ?? '').toString(),
      paymentDate: (json['payment_date'] ?? '').toString(),
      attendanceDays: json['attendance_days'] ?? 0,
      workingDays: json['working_days'] ?? 0,
      lateCount: json['late_count'] ?? 0,
    );
  }
}

class SalaryInfo {
  final double basicSalary;
  final double totalEarnings;
  final double totalDeductions;
  final double netSalary;

  SalaryInfo({
    required this.basicSalary,
    required this.totalEarnings,
    required this.totalDeductions,
    required this.netSalary,
  });

  factory SalaryInfo.fromJson(Map<String, dynamic> json) {
    return SalaryInfo(
      basicSalary: json['basic_salary'] != null
          ? (json['basic_salary'] as num).toDouble()
          : 0.0,
      totalEarnings: json['total_earnings'] != null
          ? (json['total_earnings'] as num).toDouble()
          : 0.0,
      totalDeductions: json['total_deductions'] != null
          ? (json['total_deductions'] as num).toDouble()
          : 0.0,
      netSalary: json['net_salary'] != null
          ? (json['net_salary'] as num).toDouble()
          : 0.0,
    );
  }
}

class EarningItem {
  final String name;
  final double amount;

  EarningItem({
    required this.name,
    required this.amount,
  });

  factory EarningItem.fromJson(Map<String, dynamic> json) {
    return EarningItem(
      name: json['component'] ?? json['name'] ?? '', // API uses 'component'
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : 0.0,
    );
  }
}

class DeductionItem {
  final String name;
  final double amount;

  DeductionItem({
    required this.name,
    required this.amount,
  });

  factory DeductionItem.fromJson(Map<String, dynamic> json) {
    return DeductionItem(
      name: json['component'] ?? json['name'] ?? '', // API uses 'component'
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : 0.0,
    );
  }
}
