import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_data.dart';

class WeatherService {
  Future<WeatherData?> fetchWeather(double latitude, double longitude) async {
    final Uri url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&current=temperature_2m,weather_code,wind_speed_10m'
      '&hourly=temperature_2m,weather_code,wind_speed_10m'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&forecast_days=7'
      '&timezone=auto',
    );

    try {
      final http.Response response = await http.get(url);

      if (response.statusCode != 200) {
        return null;
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      final Map<String, dynamic> current = data['current'];
      final Map<String, dynamic> hourly = data['hourly'];
      final Map<String, dynamic> daily = data['daily'];

      final CurrentWeather currentWeather = CurrentWeather(
        temperature: current['temperature_2m'].toString(),
        description: getWeatherDescription(current['weather_code']),
        windSpeed: current['wind_speed_10m'].toString(),
        weatherCode: (current['weather_code'] as num).toInt(),
      );

      final List<HourlyWeather> hourlyWeather = [];

      for (int i = 0; i < 24; i++) {
        hourlyWeather.add(
          HourlyWeather(
            time: hourly['time'][i].toString().substring(11, 16),
            temperature: hourly['temperature_2m'][i].toString(),
            description: getWeatherDescription(hourly['weather_code'][i]),
            windSpeed: hourly['wind_speed_10m'][i].toString(),
            weatherCode: (hourly['weather_code'][i] as num).toInt(),
          ),
        );
      }

      final List<DailyWeather> dailyWeather = [];

      for (int i = 0; i < daily['time'].length; i++) {
        dailyWeather.add(
          DailyWeather(
            date: daily['time'][i].toString(),
            minTemperature: daily['temperature_2m_min'][i].toString(),
            maxTemperature: daily['temperature_2m_max'][i].toString(),
            description: getWeatherDescription(daily['weather_code'][i]),
            weatherCode: (daily['weather_code'][i] as num).toInt(),
          ),
        );
      }

      return WeatherData(
        current: currentWeather,
        hourly: hourlyWeather,
        daily: dailyWeather,
      );
    } catch (_) {
      return null;
    }
  }

  String getWeatherDescription(dynamic code) {
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 77:
        return 'Snow grains';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Unknown';
    }
  }
}
