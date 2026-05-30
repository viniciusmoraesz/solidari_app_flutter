import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  loading,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  ready,
}

class LocationResult {
  const LocationResult({required this.status, this.position});
  final LocationStatus status;
  final Position? position;
}

class LocationService {
  // distanceFilter: só emite nova posição após mover 10 metros → economiza bateria
  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  static Future<LocationResult> requestAndGetPosition() async {
    try {
      if (!kIsWeb) {
        final enabled = await Geolocator.isLocationServiceEnabled();
        if (!enabled) {
          return const LocationResult(status: LocationStatus.serviceDisabled);
        }
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationResult(status: LocationStatus.permissionDenied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.permissionDeniedForever,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return LocationResult(status: LocationStatus.ready, position: position);
    } on LocationServiceDisabledException {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    } catch (_) {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    }
  }

  static Stream<Position> positionStream() =>
      Geolocator.getPositionStream(locationSettings: _settings);

  static Future<void> openSettings() => Geolocator.openAppSettings();
}
