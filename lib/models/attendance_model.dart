import 'shift_info_model.dart';

class AttendanceModel {
  final int id;
  final String date;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;
  final double? workHours;
  final OfficeModel? office;
  final ShiftModel? shift;
  final double? distance;

  AttendanceModel({
    required this.id,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.workHours,
    this.office,
    this.shift,
    this.distance,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      date: json['date'] ?? '',
      checkInTime: json['check_in_time'],
      checkOutTime: json['check_out_time'],
      status: json['status'] ?? '',
      workHours: json['work_hours'] != null
          ? (json['work_hours'] is num
              ? json['work_hours'].toDouble()
              : double.tryParse(json['work_hours'].toString()))
          : null,
      office:
          json['office'] != null ? OfficeModel.fromJson(json['office']) : null,
      shift: json['shift'] != null ? ShiftModel.fromJson(json['shift']) : null,
      distance: json['distance'] != null
          ? (json['distance'] is num
              ? json['distance'].toDouble()
              : double.tryParse(json['distance'].toString()))
          : null,
    );
  }
}

class OfficeModel {
  final int id;
  final String locationName;
  final String address;
  final double latitude;
  final double longitude;
  final int radiusMeters;

  OfficeModel({
    required this.id,
    required this.locationName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  factory OfficeModel.fromJson(Map<String, dynamic> json) {
    return OfficeModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      locationName: json['location_name'] ?? json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude'] != null
          ? double.parse(json['latitude'].toString())
          : 0.0,
      longitude: json['longitude'] != null
          ? double.parse(json['longitude'].toString())
          : 0.0,
      radiusMeters: json['radius_meters'] is int
          ? json['radius_meters']
          : int.tryParse(json['radius_meters'].toString()) ?? 0,
    );
  }
}

class CheckInResponse {
  final int attendanceId;
  final String checkInTime;
  final String status;
  final OfficeModel office;
  final ShiftModel? shift;
  final double distance;
  final String message;

  CheckInResponse({
    required this.attendanceId,
    required this.checkInTime,
    required this.status,
    required this.office,
    this.shift,
    required this.distance,
    required this.message,
  });

  factory CheckInResponse.fromJson(Map<String, dynamic> json) {
    return CheckInResponse(
      attendanceId: json['attendance_id'] is int
          ? json['attendance_id']
          : int.tryParse(json['attendance_id'].toString()) ?? 0,
      checkInTime: json['check_in_time'] ?? '',
      status: json['status'] ?? '',
      office: OfficeModel.fromJson(json['office'] ?? {}),
      shift: json['shift'] != null ? ShiftModel.fromJson(json['shift']) : null,
      distance: json['distance'] != null
          ? (json['distance'] is num
              ? json['distance'].toDouble()
              : double.tryParse(json['distance'].toString()) ?? 0.0)
          : 0.0,
      message: json['message'] ?? '',
    );
  }
}

class CheckOutResponse {
  final int attendanceId;
  final String checkInTime;
  final String checkOutTime;
  final double workHours;
  final OfficeModel office;
  final ShiftModel? shift;
  final double distance;
  final String message;

  CheckOutResponse({
    required this.attendanceId,
    required this.checkInTime,
    required this.checkOutTime,
    required this.workHours,
    required this.office,
    this.shift,
    required this.distance,
    required this.message,
  });

  factory CheckOutResponse.fromJson(Map<String, dynamic> json) {
    return CheckOutResponse(
      attendanceId: json['attendance_id'] is int
          ? json['attendance_id']
          : int.tryParse(json['attendance_id'].toString()) ?? 0,
      checkInTime: json['check_in_time'] ?? '',
      checkOutTime: json['check_out_time'] ?? '',
      workHours: json['work_hours'] != null
          ? (json['work_hours'] is num
              ? json['work_hours'].toDouble()
              : double.tryParse(json['work_hours'].toString()) ?? 0.0)
          : 0.0,
      office: OfficeModel.fromJson(json['office'] ?? {}),
      shift: json['shift'] != null ? ShiftModel.fromJson(json['shift']) : null,
      distance: json['distance'] != null
          ? (json['distance'] is num
              ? json['distance'].toDouble()
              : double.tryParse(json['distance'].toString()) ?? 0.0)
          : 0.0,
      message: json['message'] ?? '',
    );
  }
}

class TodayAttendanceResponse {
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final AttendanceModel? attendance;

  TodayAttendanceResponse({
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    this.attendance,
  });

  factory TodayAttendanceResponse.fromJson(Map<String, dynamic> json) {
    return TodayAttendanceResponse(
      hasCheckedIn: json['has_checked_in'] ?? false,
      hasCheckedOut: json['has_checked_out'] ?? false,
      attendance: json['attendance'] != null
          ? AttendanceModel.fromJson(json['attendance'])
          : null,
    );
  }
}
