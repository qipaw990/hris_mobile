import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import '../models/contract_model.dart';

class ContractService {
  final AuthService _authService = AuthService();

  // Get Contracts List
  Future<Map<String, dynamic>> getContracts({String? status}) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      String url = '${ApiConfig.baseUrl}${ApiConfig.contractsList}';
      if (status != null) {
        url += '?status=$status';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final contracts = (data['data']['contracts'] as List)
            .map((contract) => ContractModel.fromJson(contract))
            .toList();
        return {
          'success': true,
          'data': {
            'contracts': contracts,
            'count': data['data']['count'],
          },
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get contracts',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Contract Detail
  Future<Map<String, dynamic>> getContractDetail(int id) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.contractDetail}?id=$id'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final detail = ContractDetailModel.fromJson(data['data']);
        return {
          'success': true,
          'data': detail,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get contract detail',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get Active Contract
  Future<Map<String, dynamic>> getActiveContract() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.activeContract}'),
        headers: ApiConfig.authHeaders(token),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get active contract',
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
