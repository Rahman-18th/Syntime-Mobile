import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/clock_status_model.dart';
import '../../data/repositories/clock_repository.dart';
import '../widgets/clock_page_widgets.dart';

class ClockPage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onAttendanceChanged;

  const ClockPage({
    super.key,
    this.isActive = true,
    this.onAttendanceChanged,
  });

  @override
  State<ClockPage> createState() => _ClockPageState();
}

class _ClockPageState extends State<ClockPage> {
  final ClockRepository _repository =
      const ClockRepository();

  final ImagePicker _imagePicker =
      ImagePicker();

  ClockStatusModel? _status;

  Position? currentPosition;
  Uint8List? selfieBytes;
  String? selfiePath;

  bool isLoadingLocation = false;
  bool isLoadingStatus = true;
  bool isSubmitting = false;
  bool _hasLoadedInitial = false;

  String? locationError;
  String? statusError;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _hasLoadedInitial = true;
      _loadClockData();
    }
  }

  @override
  void didUpdateWidget(covariant ClockPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !_hasLoadedInitial) {
      _hasLoadedInitial = true;
      _loadClockData();
    }
  }

  Future<void> _loadClockData() async {
    setState(() {
      isLoadingStatus = true;
      statusError = null;
    });

    try {
      final status =
          await _repository.getClockStatus();

      if (!mounted) return;

      setState(() {
        _status = status;
        isLoadingStatus = false;
      });

      await _loadCurrentLocation();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        statusError = error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            );

        isLoadingStatus = false;
      });
    }
  }

  Future<void> _loadCurrentLocation() async {
    setState(() {
      isLoadingLocation = true;
      locationError = null;
    });

    try {
      final position =
          await _repository
              .getCurrentPosition();

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        locationError = position.isMocked
            ? 'Mock location / Fake GPS detected. Please disable it.'
            : null;
        isLoadingLocation = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        locationError = error
            .toString()
            .replaceAll(
              'Exception: ',
              '',
            );

        isLoadingLocation = false;
      });
    }
  }

  Future<void> _takeSelfie() async {
    final image =
        await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      preferredCameraDevice:
          CameraDevice.front,
    );

    if (image == null) return;

    final bytes =
        await image.readAsBytes();

    if (!mounted) return;

    setState(() {
      selfieBytes = bytes;
      selfiePath = image.path;
    });
  }

  Future<void> _submitClock({
    required ClockStatusModel status,
    required bool isInsideRadius,
  }) async {
    if (isSubmitting) return;

    if (status.hasCheckedOut) {
      _showMessage(
        'Attendance already completed.',
      );
      return;
    }

    final position =
        currentPosition;

    if (position == null) {
      _showMessage(
        'Please enable and verify your location first.',
      );
      return;
    }

    if (position.isMocked) {
      _showMessage(
        'Mock location / Fake GPS detected. Please disable it before submitting attendance.',
      );
      return;
    }

    if (!isInsideRadius) {
      _showMessage(
        'You are outside the allowed office radius.',
      );
      return;
    }

    if (selfieBytes == null || selfiePath == null) {
      _showMessage(
        'Please take a selfie before submitting attendance.',
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final deviceId = await _repository.getDeviceId();

      if (!status.hasCheckedIn) {
        await _repository.clockIn(
          latitude:
              position.latitude,
          longitude:
              position.longitude,
          selfiePath: selfiePath!,
          isMocked: position.isMocked,
          deviceId: deviceId,
        );

        if (!mounted) return;

        _showMessage(
          'Clock in successful.',
        );
      } else {
        await _repository.clockOut(
          latitude:
              position.latitude,
          longitude:
              position.longitude,
          selfiePath: selfiePath!,
          isMocked: position.isMocked,
          deviceId: deviceId,
        );

        if (!mounted) return;

        _showMessage(
          'Clock out successful.',
        );
      }

      setState(() {
        selfieBytes = null;
        selfiePath = null;
      });

      widget.onAttendanceChanged?.call();

      await _loadClockData();
    } catch (error) {
      if (!mounted) return;

      final message =
          error
              .toString()
              .replaceFirst(
                'Exception: ',
                '',
              );

      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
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

  double _distanceFromOffice(
    ClockStatusModel status,
  ) {
    final position =
        currentPosition;

    if (position == null || !status.hasOfficeLocation) {
      return 0;
    }

    return _repository
        .calculateDistanceMeters(
      startLatitude:
          position.latitude,
      startLongitude:
          position.longitude,
      endLatitude:
          status.officeLatitude!,
      endLongitude:
          status.officeLongitude!,
    );
  }

  String _attendanceRequirementText({
    required ClockStatusModel status,
    required bool isInsideRadius,
    required bool canSubmitAttendance,
  }) {
    if (status.hasCheckedOut) {
      return '';
    }

    if (canSubmitAttendance) {
      return '';
    }

    if (!status.hasOfficeLocation) {
      return 'Office GPS coordinates are not configured. Contact HR.';
    }

    if (currentPosition == null) {
      return 'Verify your location first.';
    }

    if (currentPosition!.isMocked) {
      return 'Disable Mock Location / Fake GPS to submit attendance.';
    }

    if (!isInsideRadius) {
      return 'You must be inside office radius.';
    }

    if (selfieBytes == null) {
      return 'Take a selfie to enable '
          '${!status.hasCheckedIn ? 'Clock In' : 'Clock Out'}.';
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingStatus) {
      return const AppPageLoadingView();
    }

    if (statusError != null) {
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
                    AppColors.danger,
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                statusError!,
                textAlign:
                    TextAlign.center,
              ),
              const SizedBox(
                height: 16,
              ),
              FilledButton(
                onPressed:
                    _loadClockData,
                child:
                    const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final status = _status!;

    final officePoint = LatLng(
      status.officeLatitude ?? 0,
      status.officeLongitude ?? 0,
    );

    final userPoint =
        currentPosition == null
            ? null
            : LatLng(
                currentPosition!
                    .latitude,
                currentPosition!
                    .longitude,
              );

    final distanceMeters =
        _distanceFromOffice(status);

    final isInsideRadius =
        status.hasOfficeLocation &&
            currentPosition != null &&
            !currentPosition!.isMocked &&
            _repository
                .isInsideOfficeRadius(
              distanceMeters:
                  distanceMeters,
              allowedRadiusMeters:
                  status
                      .allowedRadiusMeters,
            );

    final canSubmitAttendance =
        !status.hasCheckedOut &&
            status.hasOfficeLocation &&
            currentPosition != null &&
            !currentPosition!.isMocked &&
            isInsideRadius &&
            selfieBytes != null &&
            !isSubmitting;

    final requirementText =
        _attendanceRequirementText(
      status: status,
      isInsideRadius:
          isInsideRadius,
      canSubmitAttendance:
          canSubmitAttendance,
    );

    final buttonText =
        status.hasCheckedOut
            ? 'Attendance Completed'
            : !status.hasCheckedIn
                ? 'Clock In'
                : 'Clock Out';

    return RefreshIndicator(
      onRefresh: _loadClockData,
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
            const ClockPageTitle(),

            const SizedBox(
              height: 22,
            ),

            ClockStatusCard(
              status: status,
              attendanceStatus:
                  status.attendanceStatus,
              hasCheckedIn:
                  status.hasCheckedIn,
              hasCheckedOut:
                  status.hasCheckedOut,
              checkInTime:
                  status.checkInTime,
              checkOutTime:
                  status.checkOutTime,
              totalHoursText:
                  status.totalHours,
            ),

            const SizedBox(
              height: 12,
            ),

            ClockLocationMapCard(
              status: status,
              officePoint:
                  officePoint,
              userPoint: userPoint,
              isLoadingLocation:
                  isLoadingLocation,
              locationError:
                  locationError,
              distanceMeters:
                  distanceMeters,
              isInsideRadius:
                  isInsideRadius,
              onRefreshLocation:
                  _loadCurrentLocation,
            ),

            const SizedBox(
              height: 8,
            ),

            ClockSelfieCard(
              selfieBytes:
                  selfieBytes,
              onTakeSelfie:
                  _takeSelfie,
            ),

            const SizedBox(
              height: 22,
            ),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.border,
                  disabledForegroundColor: AppColors.textSoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: canSubmitAttendance
                    ? () {
                        _submitClock(
                          status: status,
                          isInsideRadius: isInsideRadius,
                        );
                      }
                    : null,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        !status.hasCheckedIn
                            ? Icons.login_rounded
                            : Icons.logout_rounded,
                      ),
                label: Text(
                  isSubmitting ? 'Submitting...' : buttonText,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            if (requirementText
                .isNotEmpty) ...[
              const SizedBox(
                height: 10,
              ),
              Center(
                child: Text(
                  requirementText,
                  textAlign:
                      TextAlign.center,
                  style:
                      const TextStyle(
                    color:
                        AppColors.textSoft,
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

