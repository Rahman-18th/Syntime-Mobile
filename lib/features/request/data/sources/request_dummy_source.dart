import '../models/request_history_model.dart';
import '../models/request_summary_model.dart';

class RequestDummySource {
  const RequestDummySource();

  RequestSummaryModel getRequestSummary() {
    return const RequestSummaryModel(
      employeeName: 'Agus Jemabs',
      employeeId: 'EMP-2026001',
      jobPosition: 'Kepala MBG',
      status: 'Full Time',
      pendingRequests: 2,
      approvedThisMonth: 5,
      availableLeave: 12,
    );
  }

  List<String> getRequestTypes() {
    return const [
      'Annual Leave',
      'Permission',
      'Sick Leave',
      'Business Trip',
      'Attendance Correction',
      'Shift Swap',
      'Overtime',
    ];
  }

  List<RequestHistoryModel> getRequestHistory() {
    return const [
      RequestHistoryModel(
        title: 'Annual Leave',
        dateRange: '27/11/2026 - 30/11/2026',
        status: 'Approved',
        description: 'Family vacation request.',
      ),
      RequestHistoryModel(
        title: 'Sick Leave',
        dateRange: '15/11/2026',
        status: 'Pending',
        description: 'Medical rest request.',
      ),
      RequestHistoryModel(
        title: 'Attendance Correction',
        dateRange: '10/11/2026',
        status: 'Approved',
        description: 'Forgot to clock out after work.',
      ),
      RequestHistoryModel(
        title: 'Overtime',
        dateRange: '08/11/2026',
        status: 'Rejected',
        description: 'Overtime request was not approved.',
      ),
    ];
  }
}