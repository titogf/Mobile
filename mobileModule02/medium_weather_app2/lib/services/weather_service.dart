import 'package:http/http.dart' as http;

class WeatherService {
  Future<void> fetchWeather(double latitude, double longitude) async {
    final Uri url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&current=temperature_2m,weather_code'
      '&timezone=auto',
    );

    try {
      final http.Response response = await http.get(url);

      if (response.statusCode != 200) {
        return;
      }

    } catch (_) {
      return;
    }
  }
}