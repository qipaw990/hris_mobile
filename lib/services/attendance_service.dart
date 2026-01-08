import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/attendance_model.dart';
import '../models/shift_info_model.dart';

class AttendanceService {
  final AuthService _authService = AuthService();

  // Get Shift Info
  Future<Map<String, dynamic>> getShiftInfo() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.shiftInfo}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final shiftInfo = ShiftInfoModel.fromJson(data['data']);
        return {
          'success': true,
          'data': shiftInfo,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get shift info',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Office Locations
  Future<Map<String, dynamic>> getOfficeLocations() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.offices}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final offices = (data['data']['offices'] as List)
            .map((office) => OfficeModel.fromJson(office))
            .toList();
        return {
          'success': true,
          'data': offices,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get offices',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Check In
  Future<Map<String, dynamic>> checkIn(
      double latitude, double longitude) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.checkIn}'),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final checkInResponse = CheckInResponse.fromJson(data['data']);
        return {
          'success': true,
          'message': data['message'] ?? 'Check-in berhasil',
          'data': checkInResponse,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Check-in failed',
          'error_code': data['error_code'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Check Out
  Future<Map<String, dynamic>> checkOut(
      double latitude, double longitude) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.checkOut}'),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final checkOutResponse = CheckOutResponse.fromJson(data['data']);
        return {
          'success': true,
          'message': data['message'] ?? 'Check-out berhasil',
          'data': checkOutResponse,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Check-out failed',
          'error_code': data['error_code'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Today's Attendance
  Future<Map<String, dynamic>> getTodayAttendance() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.todayAttendance}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final todayAttendance = TodayAttendanceResponse.fromJson(data['data']);
        return {
          'success': true,
          'data': todayAttendance,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get today\'s attendance',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Attendance History
  Future<Map<String, dynamic>> getAttendanceHistory({
    required String month,
    int page = 1,
    int limit = 30,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}${ApiConfig.attendanceHistory}?month=$month&page=$page&limit=$limit',
        ),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final records = (data['data']['records'] as List)
            .map((record) => AttendanceModel.fromJson(record))
            .toList();
        return {
          'success': true,
          'data': {
            'records': records,
            'pagination': data['data']['pagination'],
            'month': data['data']['month'],
          },
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get attendance history',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}
