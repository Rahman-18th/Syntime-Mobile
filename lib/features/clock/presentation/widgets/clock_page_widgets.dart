import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/clock_status_model.dart';

class ClockPageTitle extends StatelessWidget {
  const ClockPageTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Text(
            'Clock Attendance',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Verify your attendance with GPS location and selfie',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class ClockStatusCard extends StatelessWidget {
  final ClockStatusModel status;
  final String attendanceStatus;
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkInTime;
  final String? checkOutTime;
  final String totalHoursText;

  const ClockStatusCard({
    super.key,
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0E885E),
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.emeraldGlow,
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
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: hasCheckedIn
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFFFDE68A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      attendanceStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${status.shiftName} • ${status.shiftTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _AttendanceTimeItem(
                    label: 'Check In',
                    value: checkIn,
                    icon: Icons.login_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                Expanded(
                  child: _AttendanceTimeItem(
                    label: 'Check Out',
                    value: checkOut,
                    icon: Icons.logout_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withValues(alpha: 0.18),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 13),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class ClockLocationMapCard extends StatefulWidget {
  final ClockStatusModel status;
  final LatLng officePoint;
  final LatLng? userPoint;
  final bool isLoadingLocation;
  final String? locationError;
  final double distanceMeters;
  final bool isInsideRadius;
  final VoidCallback onRefreshLocation;

  const ClockLocationMapCard({
    super.key,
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
  State<ClockLocationMapCard> createState() => _ClockLocationMapCardState();
}

class _ClockLocationMapCardState extends State<ClockLocationMapCard> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(covariant ClockLocationMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final nextCenter = widget.userPoint ?? widget.officePoint;
    final prevCenter = oldWidget.userPoint ?? oldWidget.officePoint;

    if (nextCenter != prevCenter &&
        (widget.userPoint != null || widget.status.hasOfficeLocation)) {
      try {
        _mapController.move(nextCenter, 16);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationStatusText = !widget.status.hasOfficeLocation
        ? 'Office GPS location is not configured'
        : widget.userPoint == null
            ? 'Waiting for location'
            : widget.isInsideRadius
                ? 'Inside office radius'
                : 'Outside office radius';

    final locationColor = !widget.status.hasOfficeLocation
        ? AppColors.statusRejected
        : widget.userPoint == null
            ? AppColors.textSoft
            : widget.isInsideRadius
                ? AppColors.statusApproved
                : AppColors.statusRejected;

    return AppSurfaceCard(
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
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: widget.onRefreshLocation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primaryDark,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Refresh',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 205,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: widget.userPoint ?? widget.officePoint,
                      initialZoom: 16,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'id.syntime.attendance',
                      ),
                      if (widget.status.hasOfficeLocation)
                        CircleLayer(
                          circles: [
                            CircleMarker(
                              point: widget.officePoint,
                              radius: widget.status.allowedRadiusMeters,
                              useRadiusInMeter: true,
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderColor:
                                  AppColors.primaryDark.withValues(alpha: 0.55),
                              borderStrokeWidth: 2,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          if (widget.status.hasOfficeLocation)
                            Marker(
                              point: widget.officePoint,
                              width: 46,
                              height: 46,
                              child: const _MapMarker(
                                icon: Icons.apartment_rounded,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          if (widget.userPoint != null)
                            Marker(
                              point: widget.userPoint!,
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
                        ],
                      ),
                    ],
                  ),
                  if (widget.isLoadingLocation)
                    Container(
                      color: Colors.white.withValues(alpha: 0.72),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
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
                      widget.status.officeName,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.userPoint == null
                          ? widget.status.officeAddress
                          : '${widget.distanceMeters.toStringAsFixed(0)}m from office • ${widget.status.officeAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: locationColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  widget.userPoint == null
                      ? Icons.location_searching_rounded
                      : widget.isInsideRadius
                          ? Icons.verified_rounded
                          : Icons.warning_rounded,
                  color: locationColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.locationError ?? locationStatusText,
                    style: TextStyle(
                      color: widget.locationError == null
                          ? locationColor
                          : AppColors.statusRejected,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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
          color: Colors.black.withValues(alpha: 0.22),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

class ClockSelfieCard extends StatelessWidget {
  final Uint8List? selfieBytes;
  final VoidCallback onTakeSelfie;

  const ClockSelfieCard({
    super.key,
    required this.selfieBytes,
    required this.onTakeSelfie,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelfie = selfieBytes != null;

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Selfie Verification',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (hasSelfie)
                const AppStatusBadge(
                  label: 'Captured',
                  color: AppColors.primaryDark,
                  backgroundColor: AppColors.primaryLight,
                ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onTakeSelfie,
              child: Container(
                width: double.infinity,
                height: 205,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: hasSelfie
                        ? AppColors.primary.withValues(alpha: 0.45)
                        : AppColors.border,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!hasSelfie)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.face_retouching_natural_rounded,
                              color: AppColors.primaryDark,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tap to capture selfie',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Front camera required for attendance',
                            style: TextStyle(
                              color: AppColors.textSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    else
                      Image.memory(
                        selfieBytes!,
                        fit: BoxFit.cover,
                      ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: CustomPaint(
                          painter: _CornerReticlePainter(
                            color: hasSelfie
                                ? Colors.white.withValues(alpha: 0.9)
                                : AppColors.primary.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onTakeSelfie,
              icon: const Icon(Icons.camera_alt_rounded, size: 19),
              label: Text(
                hasSelfie ? 'Retake Selfie' : 'Take Selfie',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerReticlePainter extends CustomPainter {
  final Color color;

  const _CornerReticlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const leg = 20.0;
    const radius = 8.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, leg)
        ..lineTo(0, radius)
        ..quadraticBezierTo(0, 0, radius, 0)
        ..lineTo(leg, 0),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - leg, 0)
        ..lineTo(size.width - radius, 0)
        ..quadraticBezierTo(size.width, 0, size.width, radius)
        ..lineTo(size.width, leg),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - leg)
        ..lineTo(0, size.height - radius)
        ..quadraticBezierTo(0, size.height, radius, size.height)
        ..lineTo(leg, size.height),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - leg, size.height)
        ..lineTo(size.width - radius, size.height)
        ..quadraticBezierTo(
            size.width, size.height, size.width, size.height - radius)
        ..lineTo(size.width, size.height - leg),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerReticlePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
