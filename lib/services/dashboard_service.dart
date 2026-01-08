import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('=== FETCHING DASHBOARD DATA ===');
      print('📡 URL: ${ApiConfig.baseUrl}${ApiConfig.dashboard}');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.dashboard}'),
        headers: ApiConfig.authHeaders(token),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final dashboardData = DashboardDataModel.fromJson(data['data']);
        print('✅ Dashboard data loaded');
        print('   Employee: ${dashboardData.employee['name']}');
        print('   Contract: ${dashboardData.contract?.contractType ?? 'None'}');
        print(
            '   Attendance: ${dashboardData.todayAttendance?['status'] ?? 'None'}');
        print(
            '   Pending Leaves: ${dashboardData.quickStats.pendingLeaveRequests}');

        return {
          'success': true,
          'data': dashboardData,
        };
      } else {
        print('❌ Dashboard load failed: ${data['message']}');
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load dashboard data',
        };
      }
    } catch (e, stackTrace) {
      print('❌ ERROR in getDashboardData:');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}
