import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_suggestion.dart';

class GeocodingService {
  Future<List<CitySuggestion>> searchCities(String query) async {
    final Uri url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=$query'
      '&count=10'
      '&language=en'
      '&format=json',
    );

    try {
      final http.Response response = await http.get(url);

      if (response.statusCode != 200) {
        return [];
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final List results = data['results'] ?? [];

      return results
          .map((item) => CitySuggestion.fromJson(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<CitySuggestion?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    final Uri url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/reverse'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&language=en'
      '&format=json',
    );

    try {
      final http.Response response = await http.get(url);

      if (response.statusCode != 200) {
        return null;
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final List results = data['results'] ?? [];

      if (results.isEmpty) {
        return null;
      }

      return CitySuggestion.fromJson(results.first);
    } catch (_) {
      return null;
    }
  }
}