import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_config.dart';
import '../models/user_model.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final url = '${ApiConfig.baseUrl}${ApiConfig.login}';
      final requestBody = {
        'username': username,
        'password': password,
      };

      // Log request details
      print('=== LOGIN REQUEST ===');
      print('URL: $url');
      print('Headers: ${ApiConfig.headers}');
      print('Body: ${jsonEncode(requestBody)}');
      print('====================');

      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.headers,
        body: jsonEncode(requestBody),
      );

      // Log response details
      print('=== LOGIN RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Headers: ${response.headers}');
      print('Response Body: ${response.body}');
      print('======================');

      // Check if response is successful
      if (response.statusCode != 200) {
        print('❌ HTTP Error: Status ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }

      // Check if response is JSON
      final contentType = response.headers['content-type'];
      if (contentType == null || !contentType.contains('application/json')) {
        print('❌ Invalid content type: $contentType');
        print(
            'Response is not JSON. First 500 chars: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}');
        return {
          'success': false,
          'message': 'Server returned invalid response (not JSON)',
        };
      }

      // Try to parse JSON
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final loginResponse = LoginResponse.fromJson(data['data']);
        print('🔑 Token received: ${loginResponse.token.substring(0, 20)}...');
        await saveToken(loginResponse.token);

        // Verify token was saved
        final savedToken = await getToken();
        if (savedToken != null) {
          print('✅ Login successful! Token saved and verified.');
        } else {
          print('⚠️ Warning: Token save may have failed!');
        }

        return {
          'success': true,
          'data': loginResponse,
        };
      } else {
        print('❌ Login failed: ${data['message']}');
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed',
        };
      }
    } catch (e, stackTrace) {
      print('❌ Network error: $e');
      print('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Current User
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      print('🔍 Getting token from storage...');
      final token = await getToken();

      if (token == null) {
        print('❌ No token found in storage!');
        return {
          'success': false,
          'message': 'No token found',
        };
      }

      print('✅ Token found: ${token.substring(0, 20)}...');
      print('📡 Calling /auth/me.php with token...');

      final headers = ApiConfig.authHeaders(token);
      print('📋 Headers being sent: $headers');
      print('🔑 Authorization header value: ${headers['Authorization']}');

      final url = '${ApiConfig.baseUrl}${ApiConfig.me}';
      print('🌐 Full URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response headers: ${response.headers}');
      print('📥 Response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final user = UserModel.fromJson(data['data']);
        return {
          'success': true,
          'data': user,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get user info',
        };
      }
    } catch (e) {
      print('❌ getCurrentUser error: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Logout
  Future<Map<String, dynamic>> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.logout}'),
          headers: ApiConfig.authHeaders(token),
        );
      }

      await deleteToken();
      return {
        'success': true,
        'message': 'Logged out successfully',
      };
    } catch (e) {
      await deleteToken();
      return {
        'success': true,
        'message': 'Logged out',
      };
    }
  }

  // Token Management
  Future<void> saveToken(String token) async {
    print('💾 Saving token to secure storage...');
    await _storage.write(key: _tokenKey, value: token);
    print('✅ Token saved successfully');
  }

  Future<String?> getToken() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      print('📖 Token retrieved from storage: ${token.substring(0, 20)}...');
    } else {
      print('⚠️ No token in storage');
    }
    return token;
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
}
