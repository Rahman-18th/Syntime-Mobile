import 'dart:convert';

import 'package:http/http.dart'
as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';

import '../models/payslip_model.dart';

class PayslipRemoteSource {
  final AuthLocalSource authLocalSource;

  const PayslipRemoteSource({
    this.authLocalSource =
    const AuthLocalSource(),
  });

  Future<String> _getToken() async {
    final token =
    await authLocalSource.getToken();

    if (token == null ||
        token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    return token;
  }

  Future<List<PayslipModel>>
  getPayslips() async {
    final token =
    await _getToken();

    final response =
    await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/payslips/my',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
    );

    final body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Failed to load payslips',
      );
    }

    final List<dynamic> data =
        body['data'] ?? [];

    if (data.isEmpty) {
      return [];
    }

    final histories =
    data.skip(1).map((item) {
      return PayslipHistoryModel.fromJson(
        item as Map<String, dynamic>,
      );
    }).toList();

    return data
        .asMap()
        .entries
        .map((entry) {
      final item =
      entry.value
      as Map<String, dynamic>;

      return PayslipModel.fromJson(
        item,
        histories:
        entry.key == 0
            ? histories
            : const [],
      );
    }).toList();
  }

  Future<PayslipModel?>
  getCurrentPayslip() async {
    final payslips =
    await getPayslips();

    if (payslips.isEmpty) {
      return null;
    }

    return payslips.first;
  }
}