import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city_suggestion.dart';

class GeocodingService {
  Future<void> _reverseRequestQueue = Future<void>.value();
  DateTime? _lastReverseRequestAt;
  final Map<String, CitySuggestion> _reverseGeocodeCache = {};

  Future<List<CitySuggestion>> searchCities(String query) async {
    final Uri url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=$query'
      '&count=5'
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
    final String cacheKey =
        '${latitude.toStringAsFixed(3)},${longitude.toStringAsFixed(3)}';
    final CitySuggestion? cached = _reverseGeocodeCache[cacheKey];
    if (cached != null) return cached;

    final Future<void> previousRequest = _reverseRequestQueue;
    final Completer<void> requestFinished = Completer<void>();
    _reverseRequestQueue = requestFinished.future;

    await previousRequest;

    try {
      final CitySuggestion? queuedCached = _reverseGeocodeCache[cacheKey];
      if (queuedCached != null) return queuedCached;

      final DateTime? lastRequestAt = _lastReverseRequestAt;
      if (lastRequestAt != null) {
        final Duration wait =
            const Duration(seconds: 1) - DateTime.now().difference(lastRequestAt);
        if (wait > Duration.zero) {
          await Future<void>.delayed(wait);
        }
      }

      _lastReverseRequestAt = DateTime.now();
      final Uri url = Uri.https(
        'nominatim.openstreetmap.org',
        '/reverse',
        {
          'lat': latitude.toString(),
          'lon': longitude.toString(),
          'format': 'jsonv2',
          'addressdetails': '1',
          'zoom': '10',
          'accept-language': 'es',
        },
      );

      final http.Response response = await http
          .get(
            url,
            headers: const {
              'User-Agent':
                  'AdvancedWeatherApp02/1.0 (educational weather application)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return null;
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final Map<String, dynamic> address = Map<String, dynamic>.from(
        data['address'] as Map? ?? const {},
      );

      final String name = (address['city'] ??
              address['town'] ??
              address['village'] ??
              address['municipality'] ??
              address['hamlet'] ??
              address['suburb'] ??
              address['county'] ??
              data['name'] ??
              '')
          .toString();
      if (name.isEmpty) {
        return null;
      }

      final String region = (address['state'] ??
              address['region'] ??
              address['province'] ??
              address['state_district'] ??
              address['county'] ??
              '')
          .toString();
      final CitySuggestion result = CitySuggestion(
        name: name,
        region: region,
        country: (address['country'] ?? '').toString(),
        latitude: latitude,
        longitude: longitude,
      );
      _reverseGeocodeCache[cacheKey] = result;
      return result;
    } catch (_) {
      return null;
    } finally {
      requestFinished.complete();
    }
  }
}
