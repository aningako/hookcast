import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// The device's current position, or a short message saying why not.
class LocationResult {
  final double? lat, lon;
  final String? error;
  const LocationResult.ok(double this.lat, double this.lon) : error = null;
  const LocationResult.fail(String this.error)
      : lat = null,
        lon = null;
  bool get ok => error == null;
}

class LocationService {
  /// Linux desktops usually have no location service.
  static bool get supported =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.linux;

  static Future<LocationResult> current() async {
    if (!supported) {
      return const LocationResult.fail(
          'Location is not available on this computer. Pick a spot from the list instead.');
    }
    try {
      if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.fail(
            'Location is turned off. Turn on Location / GPS and try again.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        return const LocationResult.fail(
            'HookCast needs location permission to find where you are.');
      }
      if (perm == LocationPermission.deniedForever) {
        return const LocationResult.fail(
            'Location permission is blocked. Allow it for HookCast in your settings.');
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 25)),
      );
      return LocationResult.ok(p.latitude, p.longitude);
    } catch (_) {
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null)
          return LocationResult.ok(last.latitude, last.longitude);
      } catch (_) {}
      return const LocationResult.fail(
          'Could not get your location. Go outside or near a window and try again.');
    }
  }
}
