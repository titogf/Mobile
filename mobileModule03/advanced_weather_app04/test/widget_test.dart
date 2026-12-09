import 'package:advanced_weather_app/models/city_suggestion.dart';
import 'package:advanced_weather_app/widgets/suggestion_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows a loading indicator while searching', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SuggestionList(
            isLoading: true,
            suggestions: [],
            onCitySelected: _ignoreCity,
          ),
        ),
      ),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('shows city suggestions and returns the selected city', (
    tester,
  ) async {
    final city = CitySuggestion(
      name: 'Madrid',
      region: 'Community of Madrid',
      country: 'Spain',
      latitude: 40.4168,
      longitude: -3.7038,
    );
    CitySuggestion? selectedCity;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuggestionList(
            isLoading: false,
            suggestions: [city],
            onCitySelected: (suggestion) => selectedCity = suggestion,
          ),
        ),
      ),
    );

    expect(find.text('Madrid'), findsOneWidget);
    expect(find.text('Community of Madrid, Spain'), findsOneWidget);

    await tester.tap(find.text('Madrid'));

    expect(selectedCity, same(city));
  });
}

void _ignoreCity(CitySuggestion city) {}
