import '../../../../core/network/api_client.dart';
import '../models/payslip_model.dart';

class PayslipRemoteSource {
  final ApiClient apiClient;

  const PayslipRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<List<PayslipModel>> getPayslips() async {
    final body = await apiClient.get(
      '/payslips/my',
      defaultErrorMessage: 'Failed to load payslips',
    );

    final List<dynamic> data = body['data'] ?? [];

    if (data.isEmpty) {
      return [];
    }

    final histories = data.skip(1).map((item) {
      return PayslipHistoryModel.fromJson(
        item as Map<String, dynamic>,
      );
    }).toList();

    return data.asMap().entries.map((entry) {
      final item = entry.value as Map<String, dynamic>;

      return PayslipModel.fromJson(
        item,
        histories: entry.key == 0 ? histories : const [],
      );
    }).toList();
  }

  Future<PayslipModel?> getCurrentPayslip() async {
    final payslips = await getPayslips();

    if (payslips.isEmpty) {
      return null;
    }

    return payslips.first;
  }
}