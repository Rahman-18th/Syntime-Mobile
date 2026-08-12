import '../models/request_history_model.dart';
import '../models/request_summary_model.dart';
import '../sources/request_dummy_source.dart';

class RequestRepository {
  final RequestDummySource source;

  const RequestRepository({
    this.source = const RequestDummySource(),
  });

  RequestSummaryModel getRequestSummary() {
    return source.getRequestSummary();
  }

  List<String> getRequestTypes() {
    return source.getRequestTypes();
  }

  List<RequestHistoryModel> getRequestHistory() {
    return source.getRequestHistory();
  }
}