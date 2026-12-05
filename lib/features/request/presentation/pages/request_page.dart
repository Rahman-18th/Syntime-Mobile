

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/request_history_model.dart';
import '../../data/models/request_summary_model.dart';
import '../../data/repositories/request_repository.dart';
import '../widgets/request_page_widgets.dart';

class RequestPage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onRequestChanged;

  const RequestPage({
    super.key,
    this.isActive = true,
    this.onRequestChanged,
  });

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  static const int _maxAttachmentBytes = 5 * 1024 * 1024;

  final RequestRepository _repository =
      const RequestRepository();

  final TextEditingController reasonController =
      TextEditingController();

  String selectedTab = 'New Request';
  String selectedRequestType = 'Annual Leave';

  String? selectedAttachmentName;
  String? selectedAttachmentPath;
  String? _pendingRequestId;

  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  RequestSummaryModel? _summary;
  List<RequestHistoryModel> _requestHistory = [];

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _hasLoadedInitial = false;

  String? _error;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _hasLoadedInitial = true;
      _loadRequestData();
    }
  }

  @override
  void didUpdateWidget(covariant RequestPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !_hasLoadedInitial) {
      _hasLoadedInitial = true;
      _loadRequestData();
    }
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadRequestData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final history = await _repository.getRequestHistory();
      final summary = await _repository.getRequestSummary(
        cachedHistory: history,
      );

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _requestHistory = history;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            );

        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    final day =
        date.day.toString().padLeft(2, '0');

    final month =
        date.month.toString().padLeft(2, '0');

    final year =
        date.year.toString();

    return '$day/$month/$year';
  }

  Future<void> _pickAttachment() async {
    final result =
        await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'jpg',
        'jpeg',
        'png',
      ],
      allowMultiple: false,
    );

    if (result == null ||
        result.files.isEmpty) {
      return;
    }

    final file = result.files.first;

    if (file.size > _maxAttachmentBytes) {
      if (mounted) {
        _showMessage(
          'Attachment file must not exceed 5 MB.',
        );
      }
      return;
    }

    if (!mounted) return;

    setState(() {
      selectedAttachmentName =
          file.name;
      selectedAttachmentPath =
          file.path;
    });
  }

  void _removeAttachment() {
    setState(() {
      selectedAttachmentName = null;
      selectedAttachmentPath = null;
    });
  }

  Future<void> _pickStartDate() async {
    final pickedDate =
        await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data:
              Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context)
                    .colorScheme
                    .copyWith(
                      primary:
                          AppColors.primary,
                      onPrimary:
                          Colors.white,
                      surface:
                          AppColors.surface,
                      onSurface:
                          AppColors.textDark,
                    ),
            datePickerTheme:
                DatePickerThemeData(
              backgroundColor:
                  AppColors.surface,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null ||
        !mounted) {
      return;
    }

    setState(() {
      startDate = pickedDate;

      if (endDate.isBefore(
        startDate,
      )) {
        endDate = startDate;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final pickedDate =
        await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data:
              Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context)
                    .colorScheme
                    .copyWith(
                      primary:
                          AppColors.primary,
                      onPrimary:
                          Colors.white,
                      surface:
                          AppColors.surface,
                      onSurface:
                          AppColors.textDark,
                    ),
            datePickerTheme:
                DatePickerThemeData(
              backgroundColor:
                  AppColors.surface,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null ||
        !mounted) {
      return;
    }

    setState(() {
      endDate = pickedDate;
    });
  }

  Future<void> _submitRequest() async {
    if (_isSubmitting) {
      return;
    }

    final reason =
        reasonController.text.trim();

    if (reason.isEmpty) {
      _showMessage(
        'Please enter a reason.',
      );
      return;
    }

    if (endDate.isBefore(startDate)) {
      _showMessage(
        'End date cannot be earlier than start date.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final requestId = _pendingRequestId ??
          (await _repository.submitRequest(
            requestType: selectedRequestType,
            startDate: startDate,
            endDate: endDate,
            reason: reason,
          ))
              .id;

      _pendingRequestId = requestId;

      if (
        selectedAttachmentPath != null &&
        selectedAttachmentPath!.isNotEmpty
      ) {
        await _repository.uploadAttachment(
          requestId: requestId,
          filePath: selectedAttachmentPath!,
        );
      }

      if (!mounted) return;

      _pendingRequestId = null;
      reasonController.clear();

      setState(() {
        selectedAttachmentName = null;
        selectedAttachmentPath = null;
        selectedTab =
            'Request History';
      });

      _showMessage(
        '$selectedRequestType submitted successfully.',
      );

      widget.onRequestChanged?.call();

      await _loadRequestData();
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestTypes =
        _repository.getRequestTypes();

    if (_isLoading) {
      return const AppPageLoadingView();
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Icon(
                Icons
                    .error_outline_rounded,
                size: 48,
                color:
                    AppColors.statusRejected,
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                _error!,
                textAlign:
                    TextAlign.center,
              ),
              const SizedBox(
                height: 16,
              ),
              FilledButton.icon(
                onPressed:
                    _loadRequestData,
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
                label:
                    const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final summary = _summary!;

    return RefreshIndicator(
      onRefresh: _loadRequestData,
      child: SingleChildScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.fromLTRB(
          12,
          18,
          12,
          120,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const RequestPageTitle(),

            const SizedBox(
              height: 22,
            ),

            RequestEmployeeInfoCard(
              employeeName:
                  summary.employeeName,
              employeeId:
                  summary.employeeId,
              jobPosition:
                  summary.jobPosition,
              status:
                  summary.status,
            ),

            const SizedBox(
              height: 12,
            ),

            RequestSummaryCard(
              pendingRequests:
                  summary.pendingRequests,
              approvedThisMonth:
                  summary.approvedThisMonth,
              availableLeave:
                  summary.availableLeave,
            ),

            const SizedBox(
              height: 12,
            ),

            RequestFormCard(
              selectedTab:
                  selectedTab,

              selectedRequestType:
                  selectedRequestType,

              requestTypes:
                  requestTypes,

              startDate:
                  _formatDate(
                startDate,
              ),

              endDate:
                  _formatDate(
                endDate,
              ),

              reasonController:
                  reasonController,

              requestHistory:
                  _requestHistory,

              selectedAttachmentName:
                  selectedAttachmentName,

              isSubmitting:
                  _isSubmitting,

              onTabChanged:
                  (value) {
                setState(() {
                  selectedTab =
                      value;
                });
              },

              onRequestTypeChanged:
                  (value) {
                setState(() {
                  selectedRequestType =
                      value;
                  _pendingRequestId = null;
                });
              },

              onStartDateTap:
                  _pickStartDate,

              onEndDateTap:
                  _pickEndDate,

              onAttachmentTap:
                  _pickAttachment,

              onRemoveAttachment:
                  _removeAttachment,

              onSubmit:
                  _submitRequest,
            ),
          ],
        ),
      ),
    );
  }
}

