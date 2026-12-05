import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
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
  final ClockRepository _repository = const ClockRepository();
  final ImagePicker _imagePicker = ImagePicker();

  ClockStatusModel? _status;
  Position? currentPosition;
  Uint8List? selfieBytes;
  String? selfiePath;

  bool isLoadingLocation = false;
  bool isLoadingStatus = true;
  bool isSubmitting = false;
  bool _hasLoadedInitial = false;
  int _selectedVerifyTab = 0;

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
      final status = await _repository.getClockStatus();

      if (!mounted) return;

      setState(() {
        _status = status;
        isLoadingStatus = false;
      });

      await _loadCurrentLocation();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        statusError = error.toString().replaceFirst('Exception: ', '');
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
      final position = await _repository.getCurrentPosition();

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
        locationError = error.toString().replaceAll('Exception: ', '');
        isLoadingLocation = false;
      });
    }
  }

  Future<void> _takeSelfie() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      preferredCameraDevice: CameraDevice.front,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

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
      _showMessage('Attendance already completed.');
      return;
    }

    final position = currentPosition;

    if (position == null) {
      _showMessage('Please enable and verify your location first.');
      return;
    }

    if (position.isMocked) {
      _showMessage(
        'Mock location / Fake GPS detected. Please disable it before submitting attendance.',
      );
      return;
    }

    if (!isInsideRadius) {
      _showMessage('You are outside the allowed office radius.');
      return;
    }

    if (selfieBytes == null || selfiePath == null) {
      _showMessage('Please take a selfie before submitting attendance.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final deviceId = await _repository.getDeviceId();

      if (!status.hasCheckedIn) {
        await _repository.clockIn(
          latitude: position.latitude,
          longitude: position.longitude,
          selfiePath: selfiePath!,
          isMocked: position.isMocked,
          deviceId: deviceId,
        );

        if (!mounted) return;
        _showMessage('Clock in successful.');
      } else {
        await _repository.clockOut(
          latitude: position.latitude,
          longitude: position.longitude,
          selfiePath: selfiePath!,
          isMocked: position.isMocked,
          deviceId: deviceId,
        );

        if (!mounted) return;
        _showMessage('Clock out successful.');
      }

      setState(() {
        selfieBytes = null;
        selfiePath = null;
      });

      widget.onAttendanceChanged?.call();
      await _loadClockData();
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  double _distanceFromOffice(ClockStatusModel status) {
    final position = currentPosition;

    if (position == null || !status.hasOfficeLocation) {
      return 0;
    }

    return _repository.calculateDistanceMeters(
      startLatitude: position.latitude,
      startLongitude: position.longitude,
      endLatitude: status.officeLatitude!,
      endLongitude: status.officeLongitude!,
    );
  }

  String _heroGuidanceText({
    required ClockStatusModel status,
    required bool isInsideRadius,
    required bool canSubmitAttendance,
  }) {
    if (status.hasCheckedOut) {
      return 'Today attendance has been recorded';
    }

    if (canSubmitAttendance) {
      return 'All checks verified • Tap circle to ${!status.hasCheckedIn ? 'Clock In' : 'Clock Out'}';
    }

    if (currentPosition != null && currentPosition!.isMocked) {
      return 'Disable Fake GPS to enable attendance';
    }

    if (isInsideRadius && selfieBytes == null) {
      return 'Step 2: Capture a selfie to continue';
    }

    return 'Complete both verification steps below';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingStatus) {
      return const AppPageLoadingView();
    }

    if (statusError != null) {
      return ErrorState(
        message: statusError!,
        retryLabel: AppL10n.t(context, 'retry'),
        onRetry: _loadClockData,
      );
    }

    final status = _status!;

    final officePoint = LatLng(
      status.officeLatitude ?? 0,
      status.officeLongitude ?? 0,
    );

    final userPoint = currentPosition == null
        ? null
        : LatLng(
            currentPosition!.latitude,
            currentPosition!.longitude,
          );

    final distanceMeters = _distanceFromOffice(status);

    final isInsideRadius = status.hasOfficeLocation &&
        currentPosition != null &&
        !currentPosition!.isMocked &&
        _repository.isInsideOfficeRadius(
          distanceMeters: distanceMeters,
          allowedRadiusMeters: status.allowedRadiusMeters,
        );

    final canSubmitAttendance = !status.hasCheckedOut &&
        status.hasOfficeLocation &&
        currentPosition != null &&
        !currentPosition!.isMocked &&
        isInsideRadius &&
        selfieBytes != null &&
        !isSubmitting;

    final heroSubtitle = _heroGuidanceText(
      status: status,
      isInsideRadius: isInsideRadius,
      canSubmitAttendance: canSubmitAttendance,
    );

    final buttonText = status.hasCheckedOut
        ? 'Completed'
        : !status.hasCheckedIn
            ? 'Clock In'
            : 'Clock Out';

    final String locationChipLabel;
    if (!status.hasOfficeLocation) {
      locationChipLabel = 'No office GPS';
    } else if (isLoadingLocation) {
      locationChipLabel = 'Locating GPS...';
    } else if (currentPosition == null) {
      locationChipLabel = '1. GPS needed';
    } else if (currentPosition!.isMocked) {
      locationChipLabel = '1. Fake GPS';
    } else if (isInsideRadius) {
      locationChipLabel = '1. Inside (${formatClockDistance(distanceMeters)})';
    } else {
      locationChipLabel = '1. Outside (${formatClockDistance(distanceMeters)})';
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadClockData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          AppSpacing.navClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClockPageHeader(status: status),
            const SizedBox(height: 18),
            ClockCircularHeroAction(
              status: status,
              canSubmit: canSubmitAttendance,
              isSubmitting: isSubmitting,
              buttonText: buttonText,
              statusSubtitle: heroSubtitle,
              isSubtitleWarning: !status.hasCheckedOut && !canSubmitAttendance,
              onTap: () {
                if (status.hasCheckedOut) {
                  _showMessage('Attendance already completed.');
                  return;
                }
                if (canSubmitAttendance) {
                  _submitClock(
                    status: status,
                    isInsideRadius: isInsideRadius,
                  );
                  return;
                }
                if (isInsideRadius && selfieBytes == null) {
                  setState(() => _selectedVerifyTab = 1);
                  _takeSelfie();
                  return;
                }
                setState(() => _selectedVerifyTab = 0);
                _submitClock(
                  status: status,
                  isInsideRadius: isInsideRadius,
                );
              },
            ),
            const SizedBox(height: 16),
            ClockReadinessChips(
              isLocationReady: isInsideRadius,
              isLoadingLocation: isLoadingLocation,
              locationLabel: locationChipLabel,
              isSelfieReady: selfieBytes != null,
              onLocationTap: () => setState(() => _selectedVerifyTab = 0),
              onSelfieTap: () {
                setState(() => _selectedVerifyTab = 1);
                if (selfieBytes == null) {
                  _takeSelfie();
                }
              },
            ),
            const SizedBox(height: 14),
            ClockSummaryStrip(
              checkInTime: status.checkInTime,
              checkOutTime: status.checkOutTime,
              totalHours: status.totalHours,
            ),
            const SizedBox(height: 18),
            ClockVerificationTabBar(
              selectedIndex: _selectedVerifyTab,
              isLocationReady: isInsideRadius,
              isSelfieReady: selfieBytes != null,
              onChanged: (index) => setState(() => _selectedVerifyTab = index),
            ),
            const SizedBox(height: 14),
            if (_selectedVerifyTab == 0)
              ClockLocationMapCard(
                status: status,
                officePoint: officePoint,
                userPoint: userPoint,
                isLoadingLocation: isLoadingLocation,
                locationError: locationError,
                distanceMeters: distanceMeters,
                onRefreshLocation: _loadCurrentLocation,
              )
            else
              ClockSelfieCard(
                selfieBytes: selfieBytes,
                onTakeSelfie: _takeSelfie,
              ),
          ],
        ),
      ),
    );
  }
}
