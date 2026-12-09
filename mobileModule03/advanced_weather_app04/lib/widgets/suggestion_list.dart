import 'package:flutter/material.dart';
import '../models/city_suggestion.dart';

class SuggestionList extends StatelessWidget {
  final bool isLoading;
  final List<CitySuggestion> suggestions;
  final Function(CitySuggestion) onCitySelected;

  const SuggestionList({
    super.key,
    required this.isLoading,
    required this.suggestions,
    required this.onCitySelected,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const LinearProgressIndicator();
    }

    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Material(
      color: const Color(0xFF050609),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 250),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final CitySuggestion city = suggestions[index];

            return ListTile(
              title: Text(
                city.name,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${city.region}, ${city.country}',
                style: const TextStyle(color: Colors.white70),
              ),
              onTap: () {
                onCitySelected(city);
              },
            );
          },
        ),
      ),
    );
  }
}
