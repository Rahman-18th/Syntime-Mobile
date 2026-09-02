import 'package:geolocator/geolocator.dart';

import '../models/clock_status_model.dart';
import '../sources/clock_remote_source.dart';

class ClockRepository {
  final ClockRemoteSource source;

  const ClockRepository({
    this.source =
    const ClockRemoteSource(),
  });

  Future<ClockStatusModel>
  getClockStatus() {
    return source.getClockStatus();
  }

  Future<void> clockIn({
    required double latitude,
    required double longitude,
  }) {
    return source.clockIn(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> clockOut({
    required double latitude,
    required double longitude,
  }) {
    return source.clockOut(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<Position>
  getCurrentPosition() async {
    final serviceEnabled =
    await Geolocator
        .isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        'Location service is disabled.',
      );
    }

    LocationPermission permission =
    await Geolocator
        .checkPermission();

    if (
    permission ==
        LocationPermission.denied
    ) {
      permission =
      await Geolocator
          .requestPermission();
    }

    if (
    permission ==
        LocationPermission.denied
    ) {
      throw Exception(
        'Location permission denied.',
      );
    }

    if (
    permission ==
        LocationPermission
            .deniedForever
    ) {
      throw Exception(
        'Location permission permanently denied.',
      );
    }

    const locationSettings =
    LocationSettings(
      accuracy:
      LocationAccuracy.high,
      distanceFilter: 0,
    );

    return Geolocator
        .getCurrentPosition(
      locationSettings:
      locationSettings,
    );
  }

  double calculateDistanceMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  bool isInsideOfficeRadius({
    required double distanceMeters,
    required double allowedRadiusMeters,
  }) {
    return distanceMeters <=
        allowedRadiusMeters;
  }
}