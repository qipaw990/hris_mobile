class ContractModel {
  final int id;
  final String contractNumber;
  final String contractType;
  final String startDate;
  final String? endDate;
  final double salary;
  final String status;
  final bool hasFile;

  ContractModel({
    required this.id,
    required this.contractNumber,
    required this.contractType,
    required this.startDate,
    this.endDate,
    required this.salary,
    required this.status,
    required this.hasFile,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    return ContractModel(
      id: json['id'],
      contractNumber: json['contract_number'],
      contractType: json['contract_type'] ?? json['type'] ?? '',
      startDate: json['start_date'],
      endDate: json['end_date'],
      salary: (json['salary'] ?? 0).toDouble(),
      status: json['status'],
      hasFile: json['has_file'] ?? false,
    );
  }
}

class ContractDetailModel {
  final int id;
  final String contractNumber;
  final EmployeeInfo employee;
  final ContractTypeInfo contractType;
  final ContractPeriod period;
  final double salary;
  final String? terms;
  final String status;
  final ContractFile? file;

  ContractDetailModel({
    required this.id,
    required this.contractNumber,
    required this.employee,
    required this.contractType,
    required this.period,
    required this.salary,
    this.terms,
    required this.status,
    this.file,
  });

  factory ContractDetailModel.fromJson(Map<String, dynamic> json) {
    return ContractDetailModel(
      id: json['id'],
      contractNumber: json['contract_number'],
      employee: EmployeeInfo.fromJson(json['employee']),
      contractType: ContractTypeInfo.fromJson(json['contract_type']),
      period: ContractPeriod.fromJson(json['period']),
      salary: (json['salary'] ?? 0).toDouble(),
      terms: json['terms'],
      status: json['status'],
      file: json['file'] != null ? ContractFile.fromJson(json['file']) : null,
    );
  }
}

class EmployeeInfo {
  final String name;
  final String code;
  final String department;
  final String position;

  EmployeeInfo({
    required this.name,
    required this.code,
    required this.department,
    required this.position,
  });

  factory EmployeeInfo.fromJson(Map<String, dynamic> json) {
    return EmployeeInfo(
      name: json['name'],
      code: json['code'],
      department: json['department'],
      position: json['position'],
    );
  }
}

class ContractTypeInfo {
  final String name;
  final String? description;

  ContractTypeInfo({
    required this.name,
    this.description,
  });

  factory ContractTypeInfo.fromJson(Map<String, dynamic> json) {
    return ContractTypeInfo(
      name: json['name'],
      description: json['description'],
    );
  }
}

class ContractPeriod {
  final String startDate;
  final String? endDate;
  final int? durationMonths;
  final int? remainingDays;

  ContractPeriod({
    required this.startDate,
    this.endDate,
    this.durationMonths,
    this.remainingDays,
  });

  factory ContractPeriod.fromJson(Map<String, dynamic> json) {
    return ContractPeriod(
      startDate: json['start_date'],
      endDate: json['end_date'],
      durationMonths: json['duration_months'],
      remainingDays: json['remaining_days'],
    );
  }
}

class ContractFile {
  final bool hasFile;
  final String? filename;
  final String? url;

  ContractFile({
    required this.hasFile,
    this.filename,
    this.url,
  });

  factory ContractFile.fromJson(Map<String, dynamic> json) {
    return ContractFile(
      hasFile: json['has_file'] ?? false,
      filename: json['filename'],
      url: json['url'],
    );
  }
}
