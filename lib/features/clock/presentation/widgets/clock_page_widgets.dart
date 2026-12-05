import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/clock_status_model.dart';

/// Formats geofence distance cleanly (`34 m`, `1.5 km`, `157 km`).
String formatClockDistance(double meters) {
  if (meters < 1000) {
    return '${meters.round()} m';
  }
  final km = meters / 1000;
  if (km < 10) {
    return '${km.toStringAsFixed(1)} km';
  }
  return '${km.round()} km';
}

class ClockPageHeader extends StatelessWidget {
  final ClockStatusModel status;

  const ClockPageHeader({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Attendance',
          style: AppTypography.titleLarge().copyWith(fontSize: 22),
        ),
        const SizedBox(height: 8),
        StatusChip(
          label: '${status.shiftName} • ${status.shiftTime}',
          icon: PhosphorIconsDuotone.calendarDots,
          color: AppColors.primaryDark,
          backgroundColor: AppColors.primaryLight,
        ),
      ],
    );
  }
}

class ClockCircularHeroAction extends StatefulWidget {
  final ClockStatusModel status;
  final bool canSubmit;
  final bool isSubmitting;
  final String buttonText;
  final String statusSubtitle;
  final bool isSubtitleWarning;
  final VoidCallback onTap;

  const ClockCircularHeroAction({
    super.key,
    required this.status,
    required this.canSubmit,
    required this.isSubmitting,
    required this.buttonText,
    required this.statusSubtitle,
    required this.isSubtitleWarning,
    required this.onTap,
  });

  @override
  State<ClockCircularHeroAction> createState() =>
      _ClockCircularHeroActionState();
}

class _ClockCircularHeroActionState extends State<ClockCircularHeroAction> {
  late DateTime _now;
  Timer? _timer;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      if (current.minute != _now.minute || current.hour != _now.hour) {
        setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clockString {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.status.hasCheckedOut;
    final activeColors = completed
        ? const [AppColors.primaryLight, AppColors.primaryMint]
        : widget.canSubmit
            ? const [AppColors.primaryBright, AppColors.primaryDark]
            : const [Color(0xFF5D8474), Color(0xFF3E6354)];

    final PhosphorDuotoneIconData centerIcon;
    if (completed) {
      centerIcon = PhosphorIconsDuotone.sealCheck;
    } else if (!widget.status.hasCheckedIn) {
      centerIcon = PhosphorIconsDuotone.fingerprint;
    } else {
      centerIcon = PhosphorIconsDuotone.signOut;
    }

    return GlassCard(
      variant: GlassCardVariant.light,
      borderRadius: AppRadius.hero,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        children: [
          AnimatedScale(
            scale: _isPressed && !widget.isSubmitting ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapCancel: () => setState(() => _isPressed = false),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTap: widget.isSubmitting ? null : widget.onTap,
              child: Container(
                width: 174,
                height: 174,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (widget.canSubmit
                          ? AppColors.primaryBright
                          : AppColors.primary)
                      .withValues(alpha: 0.14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1.4,
                  ),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: activeColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: widget.canSubmit && !completed
                        ? AppShadows.emeraldGlow
                        : AppShadows.card,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isSubmitting)
                        const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      else
                        PhosphorIcon(
                          centerIcon,
                          size: 44,
                          color:
                              completed ? AppColors.primaryDark : Colors.white,
                          duotoneSecondaryOpacity: 0.34,
                        ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          widget.isSubmitting
                              ? 'Submitting...'
                              : widget.buttonText,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: AppTypography.titleMedium(
                            color: completed
                                ? AppColors.primaryDark
                                : Colors.white,
                          ).copyWith(fontSize: completed ? 13 : 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _clockString,
            style: AppTypography.display().copyWith(fontSize: 34),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                widget.isSubtitleWarning
                    ? PhosphorIconsDuotone.info
                    : PhosphorIconsDuotone.shieldCheck,
                size: 15,
                color: widget.isSubtitleWarning
                    ? AppColors.textSoft
                    : AppColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.statusSubtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption(
                    color: widget.isSubtitleWarning
                        ? AppColors.textSoft
                        : AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ClockReadinessChips extends StatelessWidget {
  final bool isLocationReady;
  final bool isLoadingLocation;
  final String locationLabel;
  final bool isSelfieReady;
  final VoidCallback onLocationTap;
  final VoidCallback onSelfieTap;

  const ClockReadinessChips({
    super.key,
    required this.isLocationReady,
    required this.isLoadingLocation,
    required this.locationLabel,
    required this.isSelfieReady,
    required this.onLocationTap,
    required this.onSelfieTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ReadinessChip(
            icon: isLoadingLocation
                ? PhosphorIconsDuotone.gpsFix
                : isLocationReady
                    ? PhosphorIconsDuotone.checkCircle
                    : PhosphorIconsDuotone.mapPin,
            label: locationLabel,
            isReady: isLocationReady,
            isNeutral: isLoadingLocation,
            onTap: onLocationTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ReadinessChip(
            icon: isSelfieReady
                ? PhosphorIconsDuotone.checkCircle
                : PhosphorIconsDuotone.camera,
            label: isSelfieReady ? '2. Selfie ready' : '2. Take selfie',
            isReady: isSelfieReady,
            isNeutral: false,
            onTap: onSelfieTap,
          ),
        ),
      ],
    );
  }
}

class _ReadinessChip extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String label;
  final bool isReady;
  final bool isNeutral;
  final VoidCallback onTap;

  const _ReadinessChip({
    required this.icon,
    required this.label,
    required this.isReady,
    required this.isNeutral,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = isReady
        ? AppColors.primaryDark
        : isNeutral
            ? AppColors.textSoft
            : AppColors.statusLate;
    final Color bg = isReady
        ? AppColors.primaryLight
        : isNeutral
            ? AppColors.surface
            : AppColors.warningSoft;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: fg.withValues(alpha: 0.22)),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(color: fg).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClockSummaryStrip extends StatelessWidget {
  final String checkInTime;
  final String checkOutTime;
  final String totalHours;

  const ClockSummaryStrip({
    super.key,
    required this.checkInTime,
    required this.checkOutTime,
    required this.totalHours,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      borderRadius: 18,
      child: Row(
        children: [
          Expanded(
            child: _StripMetric(
              icon: PhosphorIconsDuotone.arrowDownLeft,
              iconColor: AppColors.statusPresent,
              label: 'Clock In',
              value: checkInTime,
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.border),
          Expanded(
            child: _StripMetric(
              icon: PhosphorIconsDuotone.arrowUpRight,
              iconColor: AppColors.statusLate,
              label: 'Clock Out',
              value: checkOutTime,
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.border),
          Expanded(
            child: _StripMetric(
              icon: PhosphorIconsDuotone.timer,
              iconColor: AppColors.statusLeave,
              label: 'Work Hours',
              value: totalHours,
            ),
          ),
        ],
      ),
    );
  }
}

class _StripMetric extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StripMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 12, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption().copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.tabular(size: 15, weight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class ClockVerificationTabBar extends StatelessWidget {
  final int selectedIndex;
  final bool isLocationReady;
  final bool isSelfieReady;
  final ValueChanged<int> onChanged;

  const ClockVerificationTabBar({
    super.key,
    required this.selectedIndex,
    required this.isLocationReady,
    required this.isSelfieReady,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _tabItem(
            index: 0,
            icon: PhosphorIconsDuotone.mapTrifold,
            label: 'GPS Location',
            isDone: isLocationReady,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _tabItem(
            index: 1,
            icon: PhosphorIconsDuotone.camera,
            label: 'Selfie Photo',
            isDone: isSelfieReady,
          ),
        ),
      ],
    );
  }

  Widget _tabItem({
    required int index,
    required PhosphorDuotoneIconData icon,
    required String label,
    required bool isDone,
  }) {
    final isActive = selectedIndex == index;
    final content = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PhosphorIcon(
            icon,
            size: 17,
            color: isActive ? AppColors.primaryDark : AppColors.textSoft,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(
                color: isActive ? AppColors.primaryDark : AppColors.textSoft,
              ).copyWith(
                fontSize: 12.5,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          if (isDone) ...[
            const SizedBox(width: 5),
            const PhosphorIcon(
              PhosphorIconsDuotone.checkCircle,
              size: 15,
              color: AppColors.primary,
            ),
          ],
        ],
      ),
    );

    if (isActive) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onChanged(index),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: AppShadows.card,
            ),
            child: content,
          ),
        ),
      );
    }

    return GlassCard(
      variant: GlassCardVariant.light,
      borderRadius: 16,
      padding: EdgeInsets.zero,
      onTap: () => onChanged(index),
      child: content,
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
  final VoidCallback onRefreshLocation;

  const ClockLocationMapCard({
    super.key,
    required this.status,
    required this.officePoint,
    required this.userPoint,
    required this.isLoadingLocation,
    required this.locationError,
    required this.distanceMeters,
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
    final String? alertMessage = !widget.status.hasOfficeLocation
        ? 'Office GPS location is not configured.'
        : widget.locationError;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.crosshair,
                size: 34,
                iconSize: 18,
                borderRadius: 11,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Location Verification',
                  style: AppTypography.titleMedium().copyWith(fontSize: 15),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: widget.onRefreshLocation,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PhosphorIcon(
                        PhosphorIconsDuotone.arrowsClockwise,
                        color: AppColors.primaryDark,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Refresh',
                        style: AppTypography.caption(
                          color: AppColors.primaryDark,
                        ).copyWith(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 196,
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
                                icon: PhosphorIconsDuotone.buildings,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          if (widget.userPoint != null)
                            Marker(
                              point: widget.userPoint!,
                              width: 46,
                              height: 46,
                              child: const _MapMarker(
                                icon: PhosphorIconsDuotone.mapPin,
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
          const SizedBox(height: 12),
          Row(
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.buildings,
                size: 38,
                iconSize: 19,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.status.officeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyBold(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.userPoint == null
                          ? widget.status.officeAddress
                          : '${formatClockDistance(widget.distanceMeters)} from office • ${widget.status.officeAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption().copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (alertMessage != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  const PhosphorIcon(
                    PhosphorIconsDuotone.warningCircle,
                    color: AppColors.danger,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alertMessage,
                      style: AppTypography.caption(color: AppColors.danger)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color color;

  const _MapMarker({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        shape: BoxShape.circle,
        boxShadow: AppShadows.card,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      alignment: Alignment.center,
      child: PhosphorIcon(
        icon,
        color: color,
        size: 24,
      ),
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

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.userFocus,
                size: 34,
                iconSize: 18,
                borderRadius: 11,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Selfie Verification',
                  style: AppTypography.titleMedium().copyWith(fontSize: 15),
                ),
              ),
              if (hasSelfie)
                const StatusChip(
                  label: 'Captured',
                  icon: PhosphorIconsDuotone.checkCircle,
                  color: AppColors.primaryDark,
                  backgroundColor: AppColors.primaryLight,
                ),
            ],
          ),
          const SizedBox(height: 12),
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
                          const IconChip(
                            icon: PhosphorIconsDuotone.camera,
                            size: 56,
                            iconSize: 26,
                            borderRadius: 20,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tap to capture selfie',
                            style: AppTypography.bodyBold().copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Front camera required for attendance',
                            style: AppTypography.caption().copyWith(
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onTakeSelfie,
              icon: const PhosphorIcon(
                PhosphorIconsDuotone.cameraRotate,
                size: 19,
                color: AppColors.primaryDark,
              ),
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

    canvas.drawPath(
      Path()
        ..moveTo(0, leg)
        ..lineTo(0, radius)
        ..quadraticBezierTo(0, 0, radius, 0)
        ..lineTo(leg, 0),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - leg, 0)
        ..lineTo(size.width - radius, 0)
        ..quadraticBezierTo(size.width, 0, size.width, radius)
        ..lineTo(size.width, leg),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - leg)
        ..lineTo(0, size.height - radius)
        ..quadraticBezierTo(0, size.height, radius, size.height)
        ..lineTo(leg, size.height),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - leg, size.height)
        ..lineTo(size.width - radius, size.height)
        ..quadraticBezierTo(
          size.width,
          size.height,
          size.width,
          size.height - radius,
        )
        ..lineTo(size.width, size.height - leg),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerReticlePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
