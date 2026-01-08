import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/correction_request_model.dart';

class AttendanceCorrectionService {
  final AuthService _authService = AuthService();

  // Submit Correction Request
  Future<Map<String, dynamic>> submitCorrectionRequest({
    required String requestDate,
    String? checkInTime,
    String? checkOutTime,
    required String reason,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('=== SUBMITTING CORRECTION REQUEST ===');
      print('📅 Request Date: $requestDate');
      print('🕐 Check-in: $checkInTime');
      print('🕐 Check-out: $checkOutTime');
      print('📝 Reason: $reason');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.correctionRequest}'),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'request_date': requestDate,
          if (checkInTime != null) 'check_in_time': checkInTime,
          if (checkOutTime != null) 'check_out_time': checkOutTime,
          'reason': reason,
        }),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final responseData = CorrectionRequestResponse.fromJson(data['data']);
        print('✅ Request submitted: ID ${responseData.requestId}');
        return {
          'success': true,
          'data': responseData,
          'message': data['message'],
        };
      } else {
        print('❌ Request failed: ${data['message']}');
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit request',
          'error_code': data['error_code'],
        };
      }
    } catch (e, stackTrace) {
      print('❌ ERROR in submitCorrectionRequest:');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Correction Requests
  Future<Map<String, dynamic>> getCorrectionRequests({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('=== FETCHING CORRECTION REQUESTS ===');
      print('📊 Status filter: ${status ?? "All"}');
      print('📄 Page: $page, Limit: $limit');

      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null) 'status': status,
      };

      final uri =
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.correctionRequests}')
              .replace(queryParameters: queryParams);

      print('📡 URL: $uri');

      final response = await http.get(
        uri,
        headers: ApiConfig.authHeaders(token),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final requests = (data['data']['requests'] as List)
            .map((json) => CorrectionRequestModel.fromJson(json))
            .toList();

        print('✅ Requests loaded: ${requests.length} items');

        return {
          'success': true,
          'data': {
            'requests': requests,
            'pagination': data['data']['pagination'],
          },
        };
      } else {
        print('❌ Failed to load requests: ${data['message']}');
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get correction requests',
        };
      }
    } catch (e, stackTrace) {
      print('❌ ERROR in getCorrectionRequests:');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Validation helper
  static String? validateCorrectionRequest({
    required String requestDate,
    required String reason,
    String? checkInTime,
    String? checkOutTime,
  }) {
    try {
      // Parse date
      final date = DateTime.parse(requestDate);
      final today = DateTime.now();
      final diff = today.difference(date).inDays;

      // Check if date is in the future
      if (diff <= 0) {
        return 'Hanya bisa request untuk tanggal yang sudah lewat';
      }

      // Check if date is too old (max 7 days)
      if (diff > 7) {
        return 'Hanya bisa request koreksi untuk 7 hari terakhir';
      }

      // Check if weekend (Saturday = 6, Sunday = 7)
      if (date.weekday >= 6) {
        return 'Tidak bisa request koreksi untuk weekend';
      }

      // Check reason length
      if (reason.trim().length < 20) {
        return 'Alasan minimal 20 karakter';
      }

      // Check time order if both provided
      if (checkInTime != null && checkOutTime != null) {
        final checkIn = DateTime.parse('2000-01-01 $checkInTime');
        final checkOut = DateTime.parse('2000-01-01 $checkOutTime');

        if (!checkOut.isAfter(checkIn)) {
          return 'Check-out harus setelah check-in';
        }
      }

      return null; // Valid
    } catch (e) {
      return 'Format tanggal atau waktu tidak valid';
    }
  }
}
