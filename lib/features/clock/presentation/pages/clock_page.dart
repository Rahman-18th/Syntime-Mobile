import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/clock_status_model.dart';
import '../../data/repositories/clock_repository.dart';

class ClockPage extends StatefulWidget {
  const ClockPage({super.key});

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

  String? locationError;
  String? statusError;

  @override
  void initState() {
    super.initState();

    _loadClockData();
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

    if (position == null) {
      return 0;
    }

    return _repository
        .calculateDistanceMeters(
      startLatitude:
          position.latitude,
      startLongitude:
          position.longitude,
      endLatitude:
          status.officeLatitude,
      endLongitude:
          status.officeLongitude,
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

    if (currentPosition == null) {
      return 'Verify your location first.';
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
      return const Center(
        child:
            CircularProgressIndicator(),
      );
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

    final officePoint =
        LatLng(
      status.officeLatitude,
      status.officeLongitude,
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
        currentPosition != null &&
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
            currentPosition != null &&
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
            const _PageTitle(),

            const SizedBox(
              height: 22,
            ),

            _ClockStatusCard(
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

            _LocationMapCard(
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

            _SelfieCard(
              selfieBytes:
                  selfieBytes,
              onTakeSelfie:
                  _takeSelfie,
            ),

            const SizedBox(
              height: 22,
            ),

            SizedBox(
              width:
                  double.infinity,
              height: 56,
              child:
                  FilledButton.icon(
                onPressed:
                    canSubmitAttendance
                        ? () {
                            _submitClock(
                              status:
                                  status,
                              isInsideRadius:
                                  isInsideRadius,
                            );
                          }
                        : null,
                icon:
                    isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : Icon(
                            !status.hasCheckedIn
                                ? Icons
                                    .login_rounded
                                : Icons
                                    .logout_rounded,
                          ),
                label: Text(
                  isSubmitting
                      ? 'Submitting...'
                      : buttonText,
                  style:
                      const TextStyle(
                    fontSize: 15,
                    fontWeight:
                        FontWeight.w900,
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

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Text(
            'Clock',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Verify your attendance with selfie and location',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClockStatusCard extends StatelessWidget {
  final ClockStatusModel status;
  final String attendanceStatus;
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkInTime;
  final String? checkOutTime;
  final String totalHoursText;

  const _ClockStatusCard({
    required this.status,
    required this.attendanceStatus,
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    required this.checkInTime,
    required this.checkOutTime,
    required this.totalHoursText,
  });

  @override
  Widget build(BuildContext context) {
    final checkIn = checkInTime ?? status.checkInTime;
    final checkOut = checkOutTime ?? status.checkOutTime;
    final total = totalHoursText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Today Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  attendanceStatus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${status.shiftName} • ${status.shiftTime}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _AttendanceTimeItem(
                  label: 'Check In',
                  value: checkIn,
                  icon: Icons.login_rounded,
                ),
              ),
              Expanded(
                child: _AttendanceTimeItem(
                  label: 'Check Out',
                  value: checkOut,
                  icon: Icons.logout_rounded,
                ),
              ),
              Expanded(
                child: _AttendanceTimeItem(
                  label: 'Total',
                  value: total,
                  icon: Icons.timer_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimeItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _AttendanceTimeItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LocationMapCard extends StatelessWidget {
  final ClockStatusModel status;
  final LatLng officePoint;
  final LatLng? userPoint;
  final bool isLoadingLocation;
  final String? locationError;
  final double distanceMeters;
  final bool isInsideRadius;
  final VoidCallback onRefreshLocation;

  const _LocationMapCard({
    required this.status,
    required this.officePoint,
    required this.userPoint,
    required this.isLoadingLocation,
    required this.locationError,
    required this.distanceMeters,
    required this.isInsideRadius,
    required this.onRefreshLocation,
  });

  @override
  Widget build(BuildContext context) {
    final locationStatusText = userPoint == null
        ? 'Waiting for location'
        : isInsideRadius
            ? 'Inside office radius'
            : 'Outside office radius';

    final locationColor = userPoint == null
        ? AppColors.textSoft
        : isInsideRadius
            ? AppColors.statusApproved
            : AppColors.statusRejected;

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Location Verification',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onRefreshLocation,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: AppColors.primaryDark,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 210,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: userPoint ?? officePoint,
                      initialZoom: 16,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.example.syntime_app',
                      ),
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: officePoint,
                            radius: status.allowedRadiusMeters,
                            useRadiusInMeter: true,
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderColor:
                                AppColors.primaryDark.withValues(alpha: 0.45),
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: officePoint,
                            width: 46,
                            height: 46,
                            child: const _MapMarker(
                              icon: Icons.apartment_rounded,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          if (userPoint != null)
                            Marker(
                              point: userPoint!,
                              width: 46,
                              height: 46,
                              child: const _MapMarker(
                                icon: Icons.person_pin_circle_rounded,
                                color: AppColors.statusLeave,
                              ),
                            ),
                        ],
                      ),
                      const RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution('© OpenStreetMap contributors'),
                          TextSourceAttribution('© CARTO'),
                        ],
                      ),
                    ],
                  ),

                  if (isLoadingLocation)
                    Container(
                      color: Colors.white.withValues(alpha: 0.72),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.officeAddress,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userPoint == null
                          ? 'Location not detected yet'
                          : '${distanceMeters.toStringAsFixed(0)}m from office',
                      style: const TextStyle(
                        color: AppColors.textSoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: locationColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  userPoint == null
                      ? Icons.location_searching_rounded
                      : isInsideRadius
                          ? Icons.verified_rounded
                          : Icons.warning_rounded,
                  color: locationColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    locationError ?? locationStatusText,
                    style: TextStyle(
                      color: locationError == null
                          ? locationColor
                          : AppColors.statusRejected,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _MapMarker({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: color,
      size: 42,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.20),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

class _SelfieCard extends StatelessWidget {
  final Uint8List? selfieBytes;
  final VoidCallback onTakeSelfie;

  const _SelfieCard({
    required this.selfieBytes,
    required this.onTakeSelfie,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selfie Attendance',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            height: 170,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: selfieBytes == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_rounded,
                        color: AppColors.textMuted,
                        size: 34,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No selfie captured',
                        style: TextStyle(
                          color: AppColors.textSoft,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.memory(
                      selfieBytes!,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onTakeSelfie,
              icon: const Icon(Icons.camera_alt_rounded),
              label: Text(
                selfieBytes == null ? 'Take Selfie' : 'Retake Selfie',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  final Widget child;

  const _WhiteCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}