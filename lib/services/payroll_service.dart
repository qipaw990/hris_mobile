import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/payroll_model.dart';

class PayrollService {
  final AuthService _authService = AuthService();

  // Get Payroll Slips
  Future<Map<String, dynamic>> getPayrollSlips({
    required int year,
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}${ApiConfig.payrollSlips}?year=$year&page=$page&limit=$limit',
        ),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final slips = (data['data']['slips'] as List)
            .map((slip) => PayrollSlipModel.fromJson(slip))
            .toList();
        return {
          'success': true,
          'data': {
            'slips': slips,
            'pagination': data['data']['pagination'],
            'year': data['data']['year'],
          },
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get payroll slips',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Payroll Slip Detail
  Future<Map<String, dynamic>> getPayrollSlipDetail(int id) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('🔍 Fetching payroll detail for ID: $id');
      print('📡 URL: ${ApiConfig.baseUrl}${ApiConfig.payrollSlip}?id=$id');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.payrollSlip}?id=$id'),
        headers: ApiConfig.authHeaders(token),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Headers: ${response.headers}');
      print('📥 Response Body (RAW JSON):');
      print(response.body);
      print('---');

      final data = jsonDecode(response.body);

      print('📦 Parsed Data:');
      print('  success: ${data['success']}');
      print('  message: ${data['message']}');
      if (data['data'] != null) {
        print('  data keys: ${data['data'].keys.toList()}');
        print('  Full data object:');
        print('  ${data['data']}');
      }

      if (data['success'] == true) {
        final detail = PayrollDetailModel.fromJson(data['data']);
        return {
          'success': true,
          'data': detail,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get payroll detail',
        };
      }
    } catch (e, stackTrace) {
      print('❌ ERROR in getPayrollSlipDetail:');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Latest Payroll
  Future<Map<String, dynamic>> getLatestPayroll() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.latestPayroll}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['data']?['has_payroll'] == true) {
        // Parse the simplified slip object from latest.php
        final slipData = data['data']['slip'];
        final slip = PayrollSlipModel(
          id: slipData['id'] ?? 0,
          period: slipData['period'] ?? '',
          periodStart: '', // Not provided in latest.php
          periodEnd: '', // Not provided in latest.php
          basicSalary: 0, // Not provided in latest.php
          totalEarnings: 0, // Not provided in latest.php
          totalDeductions: 0, // Not provided in latest.php
          netSalary: slipData['net_salary'] != null
              ? (slipData['net_salary'] as num).toDouble()
              : 0.0,
          status: slipData['status'] ?? '',
          paymentDate: slipData['payment_date'],
        );

        return {
          'success': true,
          'data': {
            'has_payroll': true,
            'slip': slip,
          },
        };
      } else {
        return {
          'success': true,
          'data': {
            'has_payroll': false,
            'slip': null,
          },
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
