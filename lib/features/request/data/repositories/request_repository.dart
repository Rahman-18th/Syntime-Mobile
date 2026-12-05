import '../models/request_history_model.dart';
import '../models/request_summary_model.dart';

import '../sources/request_remote_source.dart';

class RequestRepository {
  final RequestRemoteSource source;

  const RequestRepository({
    this.source =
    const RequestRemoteSource(),
  });

  Future<RequestSummaryModel> getRequestSummary({
    List<RequestHistoryModel>? cachedHistory,
  }) {
    return source.getRequestSummary(
      cachedHistory: cachedHistory,
    );
  }

  List<String> getRequestTypes() {
    return const [
      'Annual Leave',
      'Permission',
      'Attendance Correction',
    ];
  }

  Future<List<RequestHistoryModel>>
  getRequestHistory() {
    return source.getRequestHistory();
  }

  Future<RequestHistoryModel>
  submitRequest({
    required String requestType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) {
    return source.submitRequest(
      type:
      _mapRequestType(
        requestType,
      ),
      startDate: startDate,
      endDate: endDate,
      reason: reason,
    );
  }

  Future<void> uploadAttachment({
    required String requestId,
    required String filePath,
  }) {
    return source.uploadAttachment(
      requestId: requestId,
      filePath: filePath,
    );
  }

  String _mapRequestType(
      String requestType,
      ) {
    switch (requestType) {
      case 'Annual Leave':
        return 'leave';

      case 'Permission':
        return 'permission';

      case 'Attendance Correction':
        return 'attendance_correction';

      default:
        throw Exception(
          'Invalid request type',
        );
    }
  }
}