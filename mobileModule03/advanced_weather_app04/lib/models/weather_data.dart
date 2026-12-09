class CurrentWeather {
  final String temperature;
  final String description;
  final String windSpeed;
  final int weatherCode;

  CurrentWeather({
    required this.temperature,
    required this.description,
    required this.windSpeed,
    required this.weatherCode,
  });
}

class HourlyWeather {
  final String time;
  final String temperature;
  final String description;
  final String windSpeed;
  final int weatherCode;

  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.description,
    required this.windSpeed,
    required this.weatherCode,
  });
}

class DailyWeather {
  final String date;
  final String minTemperature;
  final String maxTemperature;
  final String description;
  final int weatherCode;

  DailyWeather({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.weatherCode,
  });
}

class WeatherData {
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  WeatherData({
    required this.current,
    required this.hourly,
    required this.daily,
  });
}
