class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;
  final String status;
  final EmployeeModel? employee;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.status,
    this.employee,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      role: json['role'],
      status: json['status'] ?? 'Active',
      employee: json['employee'] != null
          ? EmployeeModel.fromJson(json['employee'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'status': status,
      'employee': employee?.toJson(),
    };
  }
}

class EmployeeModel {
  final int id;
  final String employeeCode;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? photo;
  final String? dateOfBirth;
  final String? gender;
  final String? phone;
  final String? address;
  final String? hireDate;
  final DepartmentModel? department;
  final PositionModel? position;

  EmployeeModel({
    required this.id,
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.photo,
    this.dateOfBirth,
    this.gender,
    this.phone,
    this.address,
    this.hireDate,
    this.department,
    this.position,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      employeeCode: json['employee_code'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      fullName: json['full_name'],
      photo: json['photo'],
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
      phone: json['phone'],
      address: json['address'],
      hireDate: json['hire_date'],
      department: json['department'] != null
          ? DepartmentModel.fromJson(json['department'])
          : null,
      position: json['position'] != null
          ? PositionModel.fromJson(json['position'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_code': employeeCode,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'photo': photo,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'phone': phone,
      'address': address,
      'hire_date': hireDate,
      'department': department?.toJson(),
      'position': position?.toJson(),
    };
  }
}

class DepartmentModel {
  final int id;
  final String name;

  DepartmentModel({
    required this.id,
    required this.name,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class PositionModel {
  final int id;
  final String name;
  final String? description;

  PositionModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory PositionModel.fromJson(Map<String, dynamic> json) {
    return PositionModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

class LoginResponse {
  final String token;
  final UserModel user;

  LoginResponse({
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'],
      user: UserModel.fromJson(json['user']),
    );
  }
}
