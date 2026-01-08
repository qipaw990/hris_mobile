import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/leave_model.dart';

class LeaveService {
  final AuthService _authService = AuthService();

  // Get Leave Balance
  Future<Map<String, dynamic>> getLeaveBalance() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.leaveBalance}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final balances = (data['data']['balances'] as List)
            .map((balance) => LeaveBalanceModel.fromJson(balance))
            .toList();
        return {
          'success': true,
          'data': {
            'balances': balances,
            'year': data['data']['year'],
          },
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get leave balance',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Leave Requests
  Future<Map<String, dynamic>> getLeaveRequests({String? status}) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      String url = '${ApiConfig.baseUrl}${ApiConfig.leaveRequests}';
      if (status != null) {
        url += '?status=$status';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final requests = (data['data']['requests'] as List)
            .map((request) => LeaveRequestModel.fromJson(request))
            .toList();
        return {
          'success': true,
          'data': {
            'requests': requests,
            'count': data['data']['count'],
          },
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get leave requests',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Submit Leave Request
  Future<Map<String, dynamic>> submitLeaveRequest({
    required int leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.submitLeave}'),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'leave_type_id': leaveTypeId,
          'start_date': startDate,
          'end_date': endDate,
          'reason': reason,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit leave request',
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
