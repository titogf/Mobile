import 'package:geolocator/geolocator.dart';

class GeolocationResult {
  final bool success;
  final String message;
  final double? latitude;
  final double? longitude;

  GeolocationResult({
    required this.success,
    required this.message,
    this.latitude,
    this.longitude,
  });
}

class GeolocationService {
  static const String errorMessage =
      'Geolocation is not available, please enable it in your App settings';

  Future<GeolocationResult> getCurrentCoordinates() async {
    final bool serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return GeolocationResult(
        success: false,
        message: errorMessage,
      );
    }

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return GeolocationResult(
        success: false,
        message: errorMessage,
      );
    }

    final Position position =
        await Geolocator.getCurrentPosition();

    return GeolocationResult(
      success: true,
      message: 'Location found',
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}