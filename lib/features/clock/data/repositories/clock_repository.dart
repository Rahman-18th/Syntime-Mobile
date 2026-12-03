import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';

import '../models/clock_status_model.dart';
import '../sources/clock_remote_source.dart';

class ClockRepository {
  static const _deviceIdKey = 'attendance_device_id';

  final ClockRemoteSource source;
  final FlutterSecureStorage storage;

  const ClockRepository({
    this.source = const ClockRemoteSource(),
    this.storage = const FlutterSecureStorage(),
  });

  Future<ClockStatusModel>
  getClockStatus() {
    return source.getClockStatus();
  }

  Future<void> clockIn({
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) {
    return source.clockIn(
      latitude: latitude,
      longitude: longitude,
      selfiePath: selfiePath,
      isMocked: isMocked,
      deviceId: deviceId,
    );
  }

  Future<void> clockOut({
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) {
    return source.clockOut(
      latitude: latitude,
      longitude: longitude,
      selfiePath: selfiePath,
      isMocked: isMocked,
      deviceId: deviceId,
    );
  }

  Future<String> getDeviceId() async {
    final existing = await storage.read(key: _deviceIdKey);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing;
    }

    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    final generated = '${Platform.operatingSystem}-$hex';

    await storage.write(key: _deviceIdKey, value: generated);
    return generated;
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