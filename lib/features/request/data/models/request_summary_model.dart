class RequestSummaryModel {
  final String employeeName;
  final String employeeId;
  final String jobPosition;
  final String status;
  final int pendingRequests;
  final int approvedThisMonth;
  final int availableLeave;

  const RequestSummaryModel({
    required this.employeeName,
    required this.employeeId,
    required this.jobPosition,
    required this.status,
    required this.pendingRequests,
    required this.approvedThisMonth,
    required this.availableLeave,
  });
}