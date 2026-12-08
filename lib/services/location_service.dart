import 'package:geolocator/geolocator.dart';

/// Device location, used only for the Qibla direction.
/// If the user refuses permission, the app falls back to Dhaka's
/// verified Qibla direction (277.57 degrees) and says so on screen.
class LocationService {
  /// Dhaka's Qibla direction, verified live on 2026-12-08 via
  /// GET https://api.aladhan.com/v1/qibla/23.8103/90.4125
  /// -> direction 277.567 degrees clockwise from true north.
  static const double dhakaQiblaDegrees = 277.57;

  /// Returns the device position, or null when location is unavailable
  /// or the user refuses permission. Never throws.
  static Future<Position?> currentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
