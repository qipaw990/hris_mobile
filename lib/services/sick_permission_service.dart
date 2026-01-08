import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/sick_permission_model.dart';
import 'api_config.dart';

class SickPermissionService {
  final _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';

  /// Submit sick leave request
  /// [startDate] and [endDate] in YYYY-MM-DD format
  /// [attachment] is required if duration > 3 days
  Future<Map<String, dynamic>> submitSickLeave({
    required String startDate,
    required String endDate,
    required String reason,
    File? attachment,
  }) async {
    try {
      print('=== SUBMIT SICK LEAVE ===');
      print('📅 Start Date: $startDate');
      print('📅 End Date: $endDate');
      print('📄 Reason: $reason');
      print('📎 Has attachment: ${attachment != null}');
      if (attachment != null) {
        print('📎 Attachment path: ${attachment.path}');
      }

      final token = await _storage.read(key: _tokenKey);

      if (token == null) {
        print('❌ No token found - user not authenticated');
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      print('🔑 Token found: ${token.substring(0, 20)}...');

      final url = '${ApiConfig.baseUrl}/leave/sick-permission/request.php';
      print('📡 Full URL: $url');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['leave_type'] = 'Sakit';
      request.fields['start_date'] = startDate;
      request.fields['end_date'] = endDate;
      request.fields['reason'] = reason;

      print('📋 Request fields:');
      print('   - leave_type: Sakit');
      print('   - start_date: $startDate');
      print('   - end_date: $endDate');
      print(
          '   - reason: ${reason.substring(0, reason.length > 30 ? 30 : reason.length)}...');

      if (attachment != null) {
        print('📤 Uploading attachment: ${attachment.path}');
        final fileSize = await attachment.length();
        print('📦 File size: ${(fileSize / 1024).toStringAsFixed(2)} KB');
        request.files.add(
          await http.MultipartFile.fromPath('attachment', attachment.path),
        );
        print('✅ File added to request');
      }

      print('📡 Sending request to API...');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response headers: ${response.headers}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode >= 400) {
        print('⚠️ HTTP Error ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data['success']) {
        print('✅ Sick leave submitted successfully');
        print('📋 Request ID: ${data['data']?['request_id']}');
      } else {
        print('❌ Failed: ${data['message']}');
        print('❌ Error code: ${data['error_code']}');
      }

      print('=== SUBMIT SICK LEAVE COMPLETE ===\n');
      return data;
    } catch (e, stackTrace) {
      print('❌ Error submitting sick leave: $e');
      print('❌ Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Failed to submit sick leave: $e',
      };
    }
  }

  /// Submit permission (izin) request
  /// [date] in YYYY-MM-DD format (max 1 day)
  Future<Map<String, dynamic>> submitPermission({
    required String date,
    required String reason,
  }) async {
    try {
      print('=== SUBMIT PERMISSION ===');
      print('📅 Date: $date');
      print('📄 Reason: $reason');

      final token = await _storage.read(key: _tokenKey);

      if (token == null) {
        print('❌ No token found - user not authenticated');
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      print('🔑 Token found: ${token.substring(0, 20)}...');

      final url = '${ApiConfig.baseUrl}/leave/sick-permission/request.php';
      print('📡 Full URL: $url');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['leave_type'] = 'Izin';
      request.fields['start_date'] = date;
      request.fields['end_date'] = date;
      request.fields['reason'] = reason;

      print('📋 Request fields:');
      print('   - leave_type: Izin');
      print('   - start_date: $date');
      print('   - end_date: $date');
      print(
          '   - reason: ${reason.substring(0, reason.length > 30 ? 30 : reason.length)}...');

      print('📡 Sending request to API...');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response headers: ${response.headers}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode >= 400) {
        print('⚠️ HTTP Error ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data['success']) {
        print('✅ Permission submitted successfully');
        print('📋 Request ID: ${data['data']?['request_id']}');
      } else {
        print('❌ Failed: ${data['message']}');
        print('❌ Error code: ${data['error_code']}');
      }

      print('=== SUBMIT PERMISSION COMPLETE ===\n');
      return data;
    } catch (e, stackTrace) {
      print('❌ Error submitting permission: $e');
      print('❌ Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Failed to submit permission: $e',
      };
    }
  }

  /// Get sick leave and permission requests history
  Future<SickPermissionListResponse> getRequests({
    String? leaveType, // "Sakit" or "Izin"
    String? status, // "Pending", "Approved", "Rejected"
    int page = 1,
    int limit = 50,
  }) async {
    try {
      print('=== GET SICK/PERMISSION REQUESTS ===');
      print('🔍 Filters - Type: $leaveType, Status: $status');

      final token = await _storage.read(key: _tokenKey);

      if (token == null) {
        return SickPermissionListResponse(
          success: false,
          message: 'Not authenticated',
          requests: [],
        );
      }

      final queryParams = {
        if (leaveType != null) 'leave_type': leaveType,
        if (status != null) 'status': status,
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final uri =
          Uri.parse('${ApiConfig.baseUrl}/leave/sick-permission/requests.php')
              .replace(queryParameters: queryParams);

      print('📡 URL: $uri');

      final response = await http.get(
        uri,
        headers: ApiConfig.authHeaders(token),
      );

      print('📥 Response status: ${response.statusCode}');

      final data = jsonDecode(response.body);
      final result = SickPermissionListResponse.fromJson(data);

      print('✅ Retrieved ${result.requests.length} requests');
      print('=== GET REQUESTS COMPLETE ===\n');

      return result;
    } catch (e) {
      print('❌ Error getting requests: $e');
      return SickPermissionListResponse(
        success: false,
        message: 'Failed to get requests: $e',
        requests: [],
      );
    }
  }

  /// Calculate number of days between two dates
  int calculateDays(String startDate, String endDate) {
    try {
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      return end.difference(start).inDays + 1;
    } catch (e) {
      return 0;
    }
  }

  /// Validate if dates are within allowed range (today, yesterday, or 2 days ago)
  bool isDateRangeValid(String startDate) {
    try {
      final start = DateTime.parse(startDate);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final twoDaysAgo = today.subtract(Duration(days: 2));

      return start.isAfter(twoDaysAgo.subtract(Duration(days: 1))) &&
          start.isBefore(today.add(Duration(days: 1)));
    } catch (e) {
      return false;
    }
  }
}
