import 'package:flutter/material.dart';

class WeatherConditionIcon extends StatelessWidget {
  final int weatherCode;
  final double size;

  const WeatherConditionIcon({
    super.key,
    required this.weatherCode,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (_isRain(weatherCode)) {
      return _RainCloudIcon(size: size);
    }

    final IconData icon;
    final Color color;
    if (weatherCode == 0) {
      icon = Icons.sunny;
      color = const Color(0xFFFFD166);
    } else if (weatherCode == 1 || weatherCode == 2) {
      icon = Icons.wb_cloudy;
      color = const Color(0xFFFFD166);
    } else if (_isSnow(weatherCode)) {
      icon = Icons.cloudy_snowing;
      color = Colors.lightBlueAccent;
    } else if (weatherCode >= 95) {
      icon = Icons.thunderstorm;
      color = const Color(0xFFFFD166);
    } else {
      icon = Icons.cloud;
      color = Colors.white70;
    }

    return Icon(icon, size: size, color: color);
  }

  bool _isRain(int code) =>
      (code >= 51 && code <= 67) || (code >= 80 && code <= 82);

  bool _isSnow(int code) =>
      (code >= 71 && code <= 77) || code == 85 || code == 86;
}

class _RainCloudIcon extends StatelessWidget {
  final double size;

  const _RainCloudIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: size * 0.18,
            top: size * 0.63,
            child: Icon(
              Icons.water_drop,
              size: size * 0.22,
              color: Colors.lightBlueAccent,
            ),
          ),
          Positioned(
            left: size * 0.42,
            top: size * 0.68,
            child: Icon(
              Icons.water_drop,
              size: size * 0.22,
              color: Colors.lightBlueAccent,
            ),
          ),
          Positioned(
            right: size * 0.16,
            top: size * 0.63,
            child: Icon(
              Icons.water_drop,
              size: size * 0.22,
              color: Colors.lightBlueAccent,
            ),
          ),
          Icon(Icons.cloud, size: size * 0.86, color: Colors.white),
        ],
      ),
    );
  }
}
