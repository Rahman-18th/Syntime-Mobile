import '../../../../core/network/api_client.dart';
import '../models/request_history_model.dart';
import '../models/request_summary_model.dart';

class RequestRemoteSource {
  final ApiClient apiClient;

  const RequestRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<List<RequestHistoryModel>> getRequestHistory() async {
    final body = await apiClient.get(
      '/requests/my',
      defaultErrorMessage: 'Failed to load requests',
    );

    final List<dynamic> data = body['data'] ?? [];

    return data
        .map(
          (item) => RequestHistoryModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<RequestSummaryModel> getRequestSummary({
    List<RequestHistoryModel>? cachedHistory,
  }) async {
    final profileBodyFuture = apiClient.get(
      '/profile/me',
      defaultErrorMessage: 'Failed to load employee profile',
    );

    final Map<String, dynamic> profileBody;
    final List<RequestHistoryModel> history;

    if (cachedHistory != null) {
      profileBody = await profileBodyFuture;
      history = cachedHistory;
    } else {
      final results = await Future.wait([
        profileBodyFuture,
        getRequestHistory(),
      ]);
      profileBody = results[0] as Map<String, dynamic>;
      history = results[1] as List<RequestHistoryModel>;
    }

    final profile = profileBody['data'] as Map<String, dynamic>? ?? {};

    final pendingRequests = history
        .where((item) => item.status.toLowerCase() == 'pending')
        .length;

    final now = DateTime.now();

    final approvedThisMonth = history.where((item) {
      if (item.status.toLowerCase() != 'approved') {
        return false;
      }

      final submittedAt = item.submittedAt;
      if (submittedAt == null) {
        return false;
      }

      final local = submittedAt.toLocal();
      return local.year == now.year && local.month == now.month;
    }).length;

    return RequestSummaryModel(
      employeeName: profile['name']?.toString() ?? '-',
      employeeId: profile['employeeId']?.toString() ?? '-',
      jobPosition: profile['position']?.toString() ?? '-',
      status: _formatWorkType(profile['workType']?.toString() ?? ''),
      pendingRequests: pendingRequests,
      approvedThisMonth: approvedThisMonth,
      availableLeave: null,
    );
  }

  Future<RequestHistoryModel> submitRequest({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final body = await apiClient.post(
      '/requests',
      expectedStatusCodes: const [201],
      defaultErrorMessage: 'Failed to submit request',
      body: {
        'type': type,
        'startDate': _dateOnly(startDate),
        'endDate': _dateOnly(endDate),
        'reason': reason,
      },
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid request response from server.');
    }

    return RequestHistoryModel.fromJson(data);
  }

  Future<void> uploadAttachment({
    required String requestId,
    required String filePath,
  }) async {
    await apiClient.multipartPost(
      '/requests/$requestId/attachments',
      fileField: 'file',
      filePath: filePath,
      expectedStatusCodes: const [201],
      defaultErrorMessage: 'Failed to upload attachment',
    );
  }

  String _dateOnly(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatWorkType(String value) {
    switch (value.toLowerCase()) {
      case 'full_time':
        return 'Full Time';
      case 'part_time':
        return 'Part Time';
      case 'contract':
        return 'Contract';
      case 'intern':
      case 'internship':
        return 'Internship';
      default:
        return value.isEmpty ? '-' : value;
    }
  }
}